#!/usr/bin/env python3
"""nvfbigpu=2 (auto): the integrated-GPU panel proxy hands the desktop to a display on the NVIDIA GPU and takes it back.

A desktop with a motherboard HDMI or DP port (wired to the Intel integrated GPU) and an NVIDIA card: with the monitor on the
motherboard port at boot, the NVIDIA GPU has no display and the proxy starts (as nvfbigpu=1 does); with the monitor on the
card, nothing changes. Before this, a monitor plugged into the card while the proxy ran stayed dark until a restart: the
first display found after boot took display index 0, whose nub the proxy already held, so hot-plug matched no idle nub.

This test compiles the production proxyEvent / proxyFire / rtxLitCount against a mock framebuffer and drives them through a
cable move, a monitor nap, a cable move back and an Intel framebuffer driver showing up; and it checks the wiring in
nvrm-fb.cpp. The decision and the state machine themselves are in tools/test_igpu_proxy.c.
   python3 tools/test_igpu_proxy_auto.py [tree-root]"""
import pathlib, subprocess, sys, tempfile

root = pathlib.Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else pathlib.Path(__file__).resolve().parents[1]
src = (root / 'kexts/NVRMFB/fb/nvrm-fb.cpp').read_text(encoding='utf-8')
fails = []


def arm(name, ok):
    print(('ok   ' if ok else 'FAIL ') + name)
    if not ok: fails.append(name)


def extract(text, marker):
    start = text.index(marker); opening = text.index('{', start); depth = 0
    for pos in range(opening, len(text)):
        if text[pos] == '{': depth += 1
        elif text[pos] == '}':
            depth -= 1
            if not depth: return text[start:pos + 1]
    raise AssertionError('unclosed: ' + marker)


# --- wiring -----------------------------------------------------------------------------------------------------------
find = extract(src, 'bool NVRMNVDAFramebuffer::proxyFind()')
arm('the boot-arg is read as a mode (2 = auto)', 'nvrm_proxy_mode_of(PE_parse_boot_argn("nvfbigpu", &arg, sizeof arg), arg)' in find)
arm('the decision gets the Intel-driver answer', 'nvrm_proxy_decide_mode(mode, &c, intel, driven, bars, nb)' in find)
arm('an IOFramebuffer or AppleIntel* child of the Intel device counts as driven',
    'OSDynamicCast(IOFramebuffer, co)' in find and 'strncmp(cn, "AppleIntel", 10)' in find)
kapi = extract(src, 'bool NVRMNVDAFramebuffer::kapiInit()')
px = kapi[kapi.index('if (fIndex == 0 && (gNDpy <= 0 || gProxySlot))'):]
px = px[:px.index('if (gNDpy <= 0 || fIndex >= (unsigned)gNDpy)')]
arm('the proxy keeps display index 0 as its slot', 'gNDpy = nvrm_proxy_first_index(1); gNDpyBoot = gNDpy; gProxySlot = true;' in px)
arm('a restarted index 0 without the proxy does not drive the slot', 'if (gProxySlot) {' in px and 'return false;' in px)
hp = extract(src, 'void NVRMNVDAFramebuffer::hotplugFire(')
arm('idle nubs are matched by index below the table size (where the first display after a proxy start lands)',
    'if (!ix || nub->getClient() || ix->unsigned32BitValue() >= (unsigned)gNDpy) continue;' in hp)
omitted = hp[hp.index('for (int k = 0; k < gNDpy; k++) {'):]
arm('the slot is never queried as a display', omitted.index('if (!gDpy[k].handle) continue;') < omitted.index('getDynamicDisplayInfo'))
unlock = hp.index('if (sl) IORecursiveLockUnlock(sl);')
arm('hot-plug tells the proxy only after it leaves the display gate',
    unlock < hp.index('proxyEvent(NVRM_PXE_RTX_LIT)') and unlock < hp.index('proxyEvent(NVRM_PXE_RTX_GONE)'))
arm('boot retries count real displays, not the slot', 'nvrmDisplaysFound() == 0 && gBootRetry < kNvrmBootRetries' in hp)
en = extract(src, 'IOReturn NVRMNVDAFramebuffer::enableController()')
arm('a display found after boot hands over once it has a mode', 'if (ok && fHotplugBorn && !fDpyLost) proxyEvent(NVRM_PXE_RTX_LIT);' in en)
sdm = extract(src, 'IOReturn NVRMNVDAFramebuffer::setDisplayMode(')
arm("WindowServer's mode set on a display of this GPU hands over", 'if (result == kIOReturnSuccess && !fProxy && !fDpyLost) proxyEvent(NVRM_PXE_RTX_LIT);' in sdm)
cpf = extract(src, 'IOReturn NVRMNVDAFramebuffer::callPlatformFunction(')
sc = cpf[cpf.index('if (fProxy) {   // CPU-only scanout'):]
arm('a hidden or retired proxy hands out no panel memory', sc.index('if (fDpyLost) return kIOReturnNotReady;') < sc.index('proxyMap()'))
st = extract(src, 'bool NVRMNVDAFramebuffer::start(IOService *provider)')
arm('auto watches IOFramebuffer first-publish', 'addMatchingNotification(gIOFirstPublishNotification, m, proxyIntelFbSeen' in st)
stop = extract(src, 'void NVRMNVDAFramebuffer::stop(IOService *provider)')
arm('stop removes the notifier and drains the call', 'gProxyNotifier->remove()' in stop and 'thread_call_free(c)' in stop)
seen = extract(src, 'bool NVRMNVDAFramebuffer::proxyIntelFbSeen(')
arm('the notifier only flags it (no lock on the publisher thread)', 'startLock' not in seen and 'proxyEvent' not in seen)
arm('mode 1 (laptop) wiring unchanged: the decision without the driver check is still there', 'nvrm_proxy_decide(' in (root / 'kexts/NVRMFB/nvrm_igpu_proxy.h').read_text())

# --- production proxyEvent / proxyFire / rtxLitCount on a mock -----------------------------------------------------------
lit = extract(src, 'unsigned NVRMNVDAFramebuffer::rtxLitCount()')
ev = extract(src, 'void NVRMNVDAFramebuffer::proxyEvent(enum nvrm_proxy_event e)')
fire = extract(src, 'void NVRMNVDAFramebuffer::proxyFire(')
fixture = r'''
#include <cassert>
#include <cstdint>
#include <cstdio>
#include <cstring>
typedef int SInt32; typedef void *thread_call_t; typedef void *thread_call_param_t;
static int OSAddAtomic(int d, volatile SInt32 *p) { int o = *p; *p += d; return o; }
static bool OSCompareAndSwap(int o, int n, volatile SInt32 *p) { if (*p != o) return false; *p = n; return true; }
struct IORecursiveLock { int depth; };
static IORecursiveLock gLock;
static IORecursiveLock *startLock() { return &gLock; }
static void IORecursiveLockLock(IORecursiveLock *l) { l->depth++; }
static void IORecursiveLockUnlock(IORecursiveLock *l) { assert(l->depth > 0); l->depth--; }
enum { kMillisecondScale = 1000000 };
static void clock_interval_to_deadline(unsigned v, unsigned, uint64_t *d) { *d = v; }
static int gArmed; static uint64_t gArmedMs;
static void thread_call_enter_delayed(thread_call_t, uint64_t d) { gArmed++; gArmedMs = d; }
#define FBLOG(...) do { printf("  log: "); printf(__VA_ARGS__); printf("\n"); } while (0)
#include "nvrm_igpu_proxy.h"
struct NVRMNVDAFramebuffer {
    bool fProxy = false, fDpyLost = false, fModeSet = false; volatile SInt32 fStopping = 0; int notified = 0, refs = 1;
    void notifyConnectionChanged(unsigned) { notified++; }
    void retain() { refs++; } void release() { refs--; }
    static void proxyEvent(enum nvrm_proxy_event e);
    static void proxyFire(thread_call_param_t, thread_call_param_t);
    static unsigned rtxLitCount();
};
static NVRMNVDAFramebuffer *gFBs[16];
static enum nvrm_proxy_mode gProxyMode = NVRM_PROXY_MODE_AUTO;
static enum nvrm_proxy_state gProxyState = NVRM_PXS_SHOWN;
static NVRMNVDAFramebuffer *gProxyFB;
static int gCallSlot; static thread_call_t gProxyCall = &gCallSlot;
static volatile SInt32 gProxyIntelFb = 0;
static unsigned gProxySettleMs = 10000;
''' + lit + '\n' + ev + '\n' + fire + r'''
int main() {
    NVRMNVDAFramebuffer proxy, rtx; proxy.fProxy = true; gProxyFB = &proxy; gFBs[0] = &proxy;
    // boot: monitor on the motherboard HDMI, the proxy is shown
    assert(!proxy.fDpyLost && gProxyState == NVRM_PXS_SHOWN);
    // the cable moves to the RTX: hot-plug starts fb1 on index 1, its mode set lands
    gFBs[1] = &rtx; rtx.fModeSet = true;
    NVRMNVDAFramebuffer::proxyEvent(NVRM_PXE_RTX_LIT);
    assert(proxy.fDpyLost && gProxyState == NVRM_PXS_STANDBY && proxy.notified == 1);
    assert(gLock.depth == 0 && proxy.refs == 1);
    // the monitor naps: the link drops, comes back inside the delay -- the desktop does not move
    rtx.fDpyLost = true;
    NVRMNVDAFramebuffer::proxyEvent(NVRM_PXE_RTX_GONE);
    assert(gArmed == 1 && gArmedMs == 10000 && proxy.fDpyLost && proxy.notified == 1);
    rtx.fDpyLost = false;
    NVRMNVDAFramebuffer::proxyEvent(NVRM_PXE_RTX_LIT);
    NVRMNVDAFramebuffer::proxyFire(nullptr, nullptr);
    assert(proxy.fDpyLost && gProxyState == NVRM_PXS_STANDBY && proxy.notified == 1);
    // the cable goes back to the motherboard: after the delay the proxy is a display again
    rtx.fDpyLost = true;
    NVRMNVDAFramebuffer::proxyEvent(NVRM_PXE_RTX_GONE);
    assert(gArmed == 2);
    NVRMNVDAFramebuffer::proxyFire(nullptr, nullptr);
    assert(!proxy.fDpyLost && gProxyState == NVRM_PXS_SHOWN && proxy.notified == 2);
    // a framebuffer that is stopping or has no mode does not count as lit
    rtx.fDpyLost = false; rtx.fModeSet = false;
    NVRMNVDAFramebuffer::proxyEvent(NVRM_PXE_RTX_LIT);
    assert(!proxy.fDpyLost && gProxyState == NVRM_PXS_SHOWN);
    rtx.fModeSet = true; rtx.fStopping = 1;
    NVRMNVDAFramebuffer::proxyEvent(NVRM_PXE_RTX_LIT);
    assert(!proxy.fDpyLost);
    rtx.fStopping = 0;
    // an Intel framebuffer publishes: flagged by the notifier, acted on by the call -- retired for good
    gProxyIntelFb = 1;
    NVRMNVDAFramebuffer::proxyFire(nullptr, nullptr);
    assert(proxy.fDpyLost && gProxyState == NVRM_PXS_RETIRED && gProxyIntelFb == 0 && proxy.notified == 3);
    rtx.fDpyLost = true;
    NVRMNVDAFramebuffer::proxyEvent(NVRM_PXE_RTX_GONE);
    NVRMNVDAFramebuffer::proxyFire(nullptr, nullptr);
    assert(proxy.fDpyLost && gProxyState == NVRM_PXS_RETIRED);
    // mode 1 (laptop panel): the same events move nothing
    gProxyMode = NVRM_PROXY_MODE_ALWAYS; gProxyState = NVRM_PXS_SHOWN; proxy.fDpyLost = false; rtx.fDpyLost = false;
    NVRMNVDAFramebuffer::proxyEvent(NVRM_PXE_RTX_LIT);
    assert(!proxy.fDpyLost && gProxyState == NVRM_PXS_SHOWN);
    // a stopping proxy is left alone
    gProxyMode = NVRM_PROXY_MODE_AUTO; proxy.fStopping = 1;
    NVRMNVDAFramebuffer::proxyEvent(NVRM_PXE_RTX_LIT);
    assert(!proxy.fDpyLost && gLock.depth == 0);
    puts("PASS: production proxyEvent/proxyFire: cable to the RTX hides the proxy, a nap does not move the desktop, "
         "cable back shows it after the delay, an Intel framebuffer retires it, mode 1 never moves");
    return 0;
}
'''
with tempfile.TemporaryDirectory() as d:
    d = pathlib.Path(d); (d / 't.cpp').write_text(fixture)
    r = subprocess.run(['clang++', '-std=c++17', '-Wall', '-Wno-unused-function', f'-I{root}/kexts/NVRMFB', str(d / 't.cpp'), '-o', str(d / 't')],
                       capture_output=True, text=True)
    if r.returncode: print(r.stderr); arm('the production handover compiles on the host', False)
    else:
        r = subprocess.run([str(d / 't')], capture_output=True, text=True)
        print(r.stdout.strip().splitlines()[-1] if r.stdout.strip() else r.stderr)
        arm('the production handover runs the scenario', r.returncode == 0)

# --- the slot, on a model of hot-plug's table and nub matching ---------------------------------------------------------------
model = r'''
#include <cassert>
#include <cstdio>
#include "nvrm_igpu_proxy.h"
// nubs 0..3 (nvfbheads=4); client[i]: a framebuffer runs on nub i. Matching rule copied from hotplugFire.
static int run(int slot) {
    int gNDpy = 0, client[4] = {0};
    client[0] = 1;                                 // the proxy holds nub 0
    gNDpy = nvrm_proxy_first_index(slot);          // what kapiInit leaves behind
    int idx = gNDpy++;                             // a display plugged into the NVIDIA GPU is appended
    int matched = -1;
    for (int ix = 0; ix < 4; ix++) { if (client[ix] || ix >= gNDpy) continue; matched = ix; break; }
    return matched == idx ? idx : -1;
}
int main() {
    assert(run(1) == 1);   // with the slot: index 1, its idle nub starts the framebuffer
    assert(run(0) == -1);  // negative control: without it, index 0, whose nub the proxy holds -- nothing starts (the 3.2 bug)
    puts("PASS: with the slot the first NVIDIA display after a proxy start gets nub 1; without it nothing starts");
}
'''
with tempfile.TemporaryDirectory() as d:
    d = pathlib.Path(d); (d / 'm.cpp').write_text(model)
    r = subprocess.run(['clang++', '-std=c++17', '-Wall', f'-I{root}/kexts/NVRMFB', str(d / 'm.cpp'), '-o', str(d / 'm')], capture_output=True, text=True)
    ok = r.returncode == 0 and subprocess.run([str(d / 'm')]).returncode == 0
    arm('the slot makes a hot-plugged display reach an idle nub (and its absence does not)', ok)

print(f'{len(fails)} failed')
sys.exit(1 if fails else 0)

#!/usr/bin/env python3
"""GPU hang detection (boot-arg nvrmhang): the verdicts and the actions each level allows.
Compiles kexts/NVRM/nvrm_hang_policy.h on the host and drives it with event sequences taken from the cases the design
names: an idle desktop, one late composite, an app's channel reset by the RM, a GSP that stops answering, a GPU off the
bus, a stall that clears on its own, and a restart that works or that the GPU does not survive. The arms then check the
kernel sources route nv_log_error, the RM's once-a-second callbacks and NVAccel's give-up waits into it, and that all of
it stays off without the boot-arg. Negative controls: the 2.x stub rc timer (nothing would ever run) and a policy that
fails safe on one channel Xid are both caught."""
import os, re, shutil, subprocess, sys, tempfile
from pathlib import Path

root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]
failures = []

def arm(name, ok):
    print(("ok   " if ok else "FAIL ") + name)
    if not ok:
        failures.append(name)

header = root / "kexts/NVRM/nvrm_hang_policy.h"
arm("the policy header exists", header.exists())

HARNESS = r'''
#include <cstdio>
#include "nvrm_hang_policy.h"
// cond is evaluated once: most of them feed an event, and a second evaluation would feed it twice.
#define CHECK(name, cond) do { const bool _ok = (cond); std::printf("%s %s\n", _ok ? "ok  " : "FAIL", name); if (!_ok) bad++; } while (0)
static NvrmHangLimits L = nvrmHangDefaultLimits();
// Run n seconds of ticks from t; returns the first action that is not none/probe (or the last probe), and the time.
static int run(NvrmHangState *s, uint64_t &t, unsigned seconds, unsigned timeoutsPerSec, bool progress) {
    int got = kHangActNone;
    for (unsigned i = 0; i < seconds; i++) {
        t += 1000;
        for (unsigned k = 0; k < timeoutsPerSec; k++) nvrmHangEvent(s, &L, kHangEvSurfTimeout, 0);
        if (progress) nvrmHangEvent(s, &L, kHangEvSurfDone, 0);
        int a = nvrmHangTick(s, &L, t);
        if (a == kHangActFailSafe || a == kHangActRestart) return a;
        if (a == kHangActProbeBus) got = a;
    }
    return got;
}
int main() {
    int bad = 0; uint64_t t = 100000; NvrmHangState s;
    nvrmHangInit(&s, kHangOff, t);
    CHECK("off: a fatal Xid does nothing", nvrmHangEvent(&s, &L, kHangEvXid, 120) == kHangActNone && s.verdict == kHangOk);
    CHECK("off: ticks do nothing", run(&s, t, 30, 10, false) == kHangActNone && s.verdict == kHangOk);

    nvrmHangInit(&s, kHangRestart, t);
    CHECK("an idle desktop (no composites, no timeouts) is never stalled", run(&s, t, 600, 0, false) == kHangActNone && s.verdict == kHangOk);
    CHECK("one late composite is not a verdict", run(&s, t, 1, 1, false) == kHangActNone && s.verdict <= kHangSuspect);
    nvrmHangEvent(&s, &L, kHangEvSurfDone, 0);
    CHECK("a finished composite clears it", s.verdict <= kHangSuspect && s.timeoutsSinceProgress == 0);
    CHECK("a busy GPU with late composites but progress every second is not stalled", run(&s, t, 120, 5, true) == kHangActNone && s.verdict < kHangStalled);

    nvrmHangInit(&s, kHangRestart, t);
    for (int i = 0; i < 7; i++) nvrmHangEvent(&s, &L, kHangEvXid, 43);
    CHECK("an app's channels reset by the RM (7 x Xid 43) change nothing", s.verdict == kHangOk);
    int a = nvrmHangEvent(&s, &L, kHangEvXid, 13);
    CHECK("a burst of 8 channel Xids is a suspect, never an action", a == kHangActNone && s.verdict == kHangSuspect);
    t += L.windowMs; nvrmHangTick(&s, &L, t);
    CHECK("the suspect clears when the window rolls over", s.verdict == kHangOk && s.channelXids == 0);

    for (unsigned lvl = kHangWatch; lvl <= kHangRestart; lvl++) {
        nvrmHangInit(&s, lvl, t);
        int act = run(&s, t, 12, 10, false);
        if (lvl == kHangWatch) CHECK("watch: a 10 s stall is logged (stalled, probe only)", s.verdict == kHangStalled && act == kHangActProbeBus);
        if (lvl == kHangFailSafe) CHECK("fail safe: a stall alone does not take the display away", s.verdict == kHangStalled && act == kHangActProbeBus);
        if (lvl == kHangRestart) CHECK("restart: a 10 s stall asks for the one restart", act == kHangActRestart && s.restarts == 1 && s.restarting);
    }
    nvrmHangInit(&s, kHangRestart, t);
    CHECK("9 s without progress is not yet a stall", run(&s, t, 9, 10, false) != kHangActRestart && s.verdict < kHangStalled);
    nvrmHangInit(&s, kHangRestart, t);
    CHECK("15 s with only 15 timeouts (one a second) is not a stall: the count is short", run(&s, t, 15, 1, false) != kHangActRestart);
    nvrmHangInit(&s, kHangWatch, t);
    run(&s, t, 12, 10, false); nvrmHangEvent(&s, &L, kHangEvSurfDone, 0);
    CHECK("a stall that moves again on its own goes back to ok", s.verdict == kHangOk);

    nvrmHangInit(&s, kHangWatch, t);
    CHECK("watch: Xid 120 (GSP error) is fatal but no action", nvrmHangEvent(&s, &L, kHangEvXid, 120) == kHangActNone && s.verdict == kHangFatal);
    nvrmHangInit(&s, kHangFailSafe, t);
    CHECK("fail safe: Xid 120 fails safe at once", nvrmHangEvent(&s, &L, kHangEvXid, 120) == kHangActFailSafe);
    nvrmHangGaveUp(&s);
    CHECK("after the fail-safe nothing further happens", nvrmHangEvent(&s, &L, kHangEvXid, 79) == kHangActNone && run(&s, t, 20, 10, false) == kHangActNone && s.verdict == kHangGaveUp);
    nvrmHangInit(&s, kHangFailSafe, t);
    CHECK("fail safe: Xid 154 (recovery action: reset) fails safe", nvrmHangEvent(&s, &L, kHangEvXid, 154) == kHangActFailSafe);

    nvrmHangInit(&s, kHangFailSafe, t);
    CHECK("one GSP_RPC_TIMEOUT (119) only asks for a bus probe", nvrmHangEvent(&s, &L, kHangEvXid, 119) == kHangActProbeBus && s.verdict == kHangSuspect);
    nvrmHangEvent(&s, &L, kHangEvXid, 119);
    CHECK("the third 119 in the window is fatal", nvrmHangEvent(&s, &L, kHangEvXid, 119) == kHangActFailSafe && s.verdict == kHangFatal);
    nvrmHangInit(&s, kHangFailSafe, t);
    nvrmHangEvent(&s, &L, kHangEvXid, 119); nvrmHangEvent(&s, &L, kHangEvXid, 119);
    t += L.windowMs; nvrmHangTick(&s, &L, t);
    CHECK("two 119s, then a quiet minute: the count starts again", nvrmHangEvent(&s, &L, kHangEvXid, 119) == kHangActProbeBus);

    nvrmHangInit(&s, kHangRestart, t);
    CHECK("one dead bus read asks to look again", nvrmHangEvent(&s, &L, kHangEvBusDead, 0) == kHangActProbeBus && s.verdict < kHangLost);
    CHECK("the tick keeps probing while a dead read is pending", nvrmHangTick(&s, &L, t += 1000) == kHangActProbeBus);
    CHECK("a second dead read: lost, and even level 3 only fails safe (nothing on the bus to restart)", nvrmHangEvent(&s, &L, kHangEvBusDead, 0) == kHangActFailSafe && s.verdict == kHangLost && s.restarts == 0);
    nvrmHangInit(&s, kHangRestart, t);
    nvrmHangEvent(&s, &L, kHangEvBusDead, 0); nvrmHangEvent(&s, &L, kHangEvBusAlive, 0);
    CHECK("a dead read followed by a sane one is forgotten", nvrmHangEvent(&s, &L, kHangEvBusDead, 0) == kHangActProbeBus);
    nvrmHangInit(&s, kHangRestart, t);
    CHECK("Xid 79 (the RM saw it fall off the bus) fails safe, no restart", nvrmHangEvent(&s, &L, kHangEvXid, 79) == kHangActFailSafe);

    nvrmHangInit(&s, kHangRestart, t);
    CHECK("restart: Xid 120 asks for the restart", nvrmHangEvent(&s, &L, kHangEvXid, 120) == kHangActRestart);
    CHECK("Xids the restart itself causes are absorbed (no second action while one is out)", nvrmHangEvent(&s, &L, kHangEvXid, 119) == kHangActNone && nvrmHangEvent(&s, &L, kHangEvXid, 120) == kHangActNone);
    nvrmHangEvent(&s, &L, kHangEvRecovered, 0);
    CHECK("a restart that worked: ok again", s.verdict == kHangOk && !s.restarting);
    t += 30000; nvrmHangTick(&s, &L, t);
    CHECK("a new fatal inside the grace minute fails safe (no restart loop)", nvrmHangEvent(&s, &L, kHangEvXid, 120) == kHangActFailSafe);
    nvrmHangInit(&s, kHangRestart, t);
    nvrmHangEvent(&s, &L, kHangEvXid, 120); nvrmHangEvent(&s, &L, kHangEvRecovered, 0);
    t += 10 * 60000; nvrmHangTick(&s, &L, t);
    CHECK("a fatal long after the one restart fails safe: one restart per boot", nvrmHangEvent(&s, &L, kHangEvXid, 120) == kHangActFailSafe && s.restarts == 1);
    nvrmHangInit(&s, kHangRestart, t);
    nvrmHangEvent(&s, &L, kHangEvXid, 120); nvrmHangEvent(&s, &L, kHangEvRecovered, 0);
    t += 5 * 60000; nvrmHangTick(&s, &L, t);
    CHECK("a stall long after the one restart is logged only", run(&s, t, 12, 10, false) == kHangActProbeBus && s.verdict == kHangStalled);
    nvrmHangInit(&s, kHangRestart, t);
    nvrmHangEvent(&s, &L, kHangEvXid, 120); nvrmHangEvent(&s, &L, kHangEvRecovered, 0);
    CHECK("a stall right after a restart fails safe", run(&s, t, 12, 10, false) == kHangActFailSafe);
    nvrmHangInit(&s, kHangRestart, t);
    nvrmHangEvent(&s, &L, kHangEvXid, 120);
    CHECK("a restart that failed (or was refused by its preflight) fails safe", nvrmHangEvent(&s, &L, kHangEvRestartFailed, 0) == kHangActFailSafe);

    CHECK("classes: 43/13/31/109 channel, 119 slow, 120/154/158 fatal, 79 off the bus, 999 info",
          nvrmXidClass(43) == kXidChannel && nvrmXidClass(13) == kXidChannel && nvrmXidClass(31) == kXidChannel && nvrmXidClass(109) == kXidChannel &&
          nvrmXidClass(119) == kXidGspSlow && nvrmXidClass(120) == kXidFatal && nvrmXidClass(154) == kXidFatal && nvrmXidClass(158) == kXidFatal &&
          nvrmXidClass(79) == kXidOffBus && nvrmXidClass(999) == kXidInfo);
    nvrmHangInit(&s, 7, t);
    CHECK("a level above 3 is clamped to 3", s.mode == kHangRestart);
    std::printf("%d failure(s)\n", bad);
    return bad ? 1 : 0;
}
'''

cxx = shutil.which("c++") or shutil.which("clang++") or shutil.which("g++")
if header.exists() and cxx:
    with tempfile.TemporaryDirectory() as d:
        src = Path(d) / "t.cpp"; exe = Path(d) / "t"
        src.write_text(HARNESS)
        c = subprocess.run([cxx, "-std=c++17", "-Wall", "-Wextra", "-Werror", "-I", str(header.parent), str(src), "-o", str(exe)], capture_output=True, text=True)
        arm("the policy compiles with -Wall -Wextra -Werror", c.returncode == 0)
        if c.returncode: print(c.stderr[-3000:])
        else:
            r = subprocess.run([str(exe)], capture_output=True, text=True)
            print(r.stdout, end="")
            arm("every policy case passes", r.returncode == 0)
        # Negative control: a policy that fails safe on any channel Xid must be caught by the cases above.
        broken = header.read_text().replace("case 13: case 31: case 32: case 43:", "case 13: case 31: case 32:").replace(
            "case 79: return kXidOffBus;", "case 79: return kXidOffBus;\n    case 43: return kXidFatal;")
        bd = Path(d) / "broken"; bd.mkdir(); (bd / "nvrm_hang_policy.h").write_text(broken)
        c = subprocess.run([cxx, "-std=c++17", "-I", str(bd), str(src), "-o", str(exe)], capture_output=True, text=True)
        r = subprocess.run([str(exe)], capture_output=True, text=True) if c.returncode == 0 else None
        arm("control: a policy that treats Xid 43 (an app's channel reset) as fatal is caught", r is not None and r.returncode != 0)
elif not cxx:
    arm("a C++ compiler is available", False)

# The kernel side.
nvrm = (root / "kexts/NVRM/NVRM.cpp").read_text(encoding="utf-8")
osx = (root / "kexts/NVRM/os-xnu.cpp").read_text(encoding="utf-8")
stubs = (root / "kexts/NVRM/nv_xnu_stubs.cpp").read_text(encoding="utf-8")
accel = (root / "kexts/NVRM/accel/nvrm-accel.cpp").read_text(encoding="utf-8")
fb = (root / "kexts/NVRMFB/fb/nvrm-fb.cpp").read_text(encoding="utf-8")

arm("NVRM includes the policy", '#include "nvrm_hang_policy.h"' in nvrm)
arm("the boot-arg is nvrmhang and nothing runs without it", '"nvrmhang"' in nvrm and re.search(r"gHangMode\s*<=?\s*0|nvrmHangMode\(\)\s*<\s*1", nvrm) is not None)
m = re.search(r'extern "C" NvS32 NV_API_CALL nv_start_rc_timer\(nv_state_t \*nv\)\s*\{(.*?)\n\}', nvrm, re.S)
arm("a real nv_start_rc_timer overrides the weak stub", m is not None and "weak" in stubs.split("nv_start_rc_timer")[0][-200:])
arm("control: the stub alone never enables the RM's once-a-second callbacks", "rc_timer_enabled" not in stubs)
arm("nv_start_rc_timer enables the callbacks only with nvrmhang and without -nvrmhangnorc",
    m is not None and "nvrmHangMode()" in m.group(1) and "nvrmhangnorc" in nvrm and "rc_timer_enabled = 1" in m.group(1))
tick = re.search(r"void NVRM::hangTick\(\)\s*\{(.*?)\n\}", nvrm, re.S)
arm("the tick runs RM's callbacks only through the PM gate's try-admission while the GPU runs",
    tick is not None and "nv_xnu_pm_try_enter" in tick.group(1) and "rm_run_rc_callback" in tick.group(1) and "kGpuPmRunning" in tick.group(1))
arm("nv_log_error reports every Xid to the policy", "nvrm_hang_note_xid(nv, error_number)" in osx)
note = re.search(r'void NVRM::hangNoteXid\(unsigned xid\)\s*\{(.*?)\n\}', nvrm, re.S)
arm("the Xid hook takes no lock (it runs inside RM, possibly from the interrupt work loop)",
    note is not None and "IOLock" not in note.group(1) and "LOG(" not in note.group(1))
rec = re.search(r"void NVRM::hangRecover\(void \*p0, wait_result_t\)\s*\{(.*?)\n\}", nvrm, re.S)
arm("the restart is the system-sleep path, preflighted and serialised with real sleep",
    rec is not None and "gpuSuspend()" in rec.group(1) and "gpuResume()" in rec.group(1) and "hangPreflight" in rec.group(1) and "fPmSerial" in rec.group(1))
sps = re.search(r"IOReturn NVRM::setPowerState\(.*?\)\s*\{(.*?)\n\}", nvrm, re.S)
arm("setPowerState takes the same serialising lock", sps is not None and "fPmSerial" in sps.group(1))
arm("the fail-safe marks the GPU lost and tells the framebuffers", re.search(r"void NVRM::hangFailSafe\(.*?\)\s*\{[^}]*kGpuPmLost.*?notifyFramebuffers\(2\)", nvrm, re.S) is not None)
arm("NVAccel reports give-up waits to NVRM only with nvrmhang, and stops waiting once NVRM says lost",
    "NVRMHangSignal" in accel and '"nvrmhang"' in accel and "gSurfHangLost" in accel)
arm("NVRMFB does not take a hang restart for a system sleep",
    re.search(r"hangRestart\s*=\s*param2 != nullptr", fb) is not None and "if (!hangRestart) fSysSlept = true" in fb)

print(f"{len(failures)} failure(s)")
sys.exit(1 if failures else 0)

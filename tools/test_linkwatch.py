#!/usr/bin/env python3
"""The GPU link watch and -nvrmaspmoff (kexts/NVRM/nvrm_linkwatch.h): the register reads against a fake config space, the
ASPM-off plan and its write order, the change detection, the NVRAM write budget and the record's format; then the wiring
in NVRM.cpp, and a negative control on the 3.2 source, which had none of it."""
import shutil, subprocess, sys, tempfile
from pathlib import Path

root = Path(__file__).resolve().parents[1]
nvrm = (root / "kexts/NVRM/NVRM.cpp").read_text(encoding="utf-8")
hdr = root / "kexts/NVRM/nvrm_linkwatch.h"
failures = []
def arm(name, ok):
    print(("ok   " if ok else "FAIL ") + name)
    if not ok: failures.append(name)

harness = r'''
#include <cstdio>
#include <cstring>
#include <cstdint>
#include <string>
#include <vector>
#include "nvrm_linkwatch.h"
#define CHECK(name, cond) do { const bool c_ = (cond); std::printf("%s %s\n", c_ ? "ok  " : "FAIL", name); if (!c_) bad++; } while (0)

// A config space: capability list 0x34 -> 0x40 (power management) -> 0x60 (PCI Express); extended 0x100 AER -> 0x200 L1 PM
// substates. Link Status 15:14 and both AER status words are write-1-to-clear, as on hardware. Every write is logged.
struct Fake {
    uint8_t c[4096] = {};
    std::vector<std::string> log;
    const char *name;
    explicit Fake(const char *n) : name(n) {
        w16(0, 0x10de); c[0x34] = 0x40; c[0x40] = 0x01; c[0x41] = 0x60; c[0x60] = 0x10; c[0x61] = 0x00;
        w32(0x100, 0x0001 | (1u << 16) | (0x200u << 20)); w32(0x200, 0x001e | (1u << 16));
    }
    void w16(unsigned o, uint16_t v) { std::memcpy(c + o, &v, 2); }
    void w32(unsigned o, uint32_t v) { std::memcpy(c + o, &v, 4); }
    uint8_t  configRead8(unsigned o)  { return c[o]; }
    uint16_t configRead16(unsigned o) { uint16_t v; std::memcpy(&v, c + o, 2); return v; }
    uint32_t configRead32(unsigned o) { uint32_t v; std::memcpy(&v, c + o, 4); return v; }
    uint32_t extendedConfigRead32(unsigned o) { return configRead32(o); }
    void configWrite16(unsigned o, uint16_t v) {
        char b[64]; std::snprintf(b, sizeof b, "%s w16 %03x %04x", name, o, v); log.push_back(b);
        if (o == 0x72) { w16(o, configRead16(o) & ~(v & 0xc000)); return; }   // Link Status: RW1C bits only
        w16(o, v);
    }
    void extendedConfigWrite32(unsigned o, uint32_t v) {
        char b[64]; std::snprintf(b, sizeof b, "%s w32 %03x %08x", name, o, v); log.push_back(b);
        if (o == 0x104 || o == 0x110) { w32(o, configRead32(o) & ~v); return; }
        w32(o, v);
    }
};
// one shared log, so the order of writes across both ends is visible
static std::vector<std::string> gAll;
struct Logged : Fake {
    explicit Logged(const char *n) : Fake(n) {}
    void configWrite16(unsigned o, uint16_t v) { Fake::configWrite16(o, v); gAll.push_back(log.back()); }
    void extendedConfigWrite32(unsigned o, uint32_t v) { Fake::extendedConfigWrite32(o, v); gAll.push_back(log.back()); }
};

int main() {
    int bad = 0;
    Logged card("card"), port("port");
    // card: Gen 3 x8, L1 on (0x42), L1 substates ASPM L1.1|L1.2 on; port: same plus DLL-active reporting
    card.w32(0x6c, 0x5u | (16u << 4) | (2u << 10)); card.w16(0x70, 0x0042); card.w16(0x72, 0x1083); card.w16(0x90, 0x0005); card.w16(0x88, 0x0002);
    card.w32(0x208, 0x000a | 0x00400000);
    port.w32(0x6c, 0x3u | (16u << 4) | (3u << 10) | (1u << 20)); port.w16(0x70, 0x0042); port.w16(0x72, 0x7083); port.w16(0x90, 0x0003);
    port.w32(0x208, 0x0005);
    NvrmLinkRegs none = {};
    NvrmLinkRegs c = nvrmLinkRead(&card, &none), p = nvrmLinkRead(&port, &none);
    CHECK("the PCIe, AER and L1 substates capabilities are found", c.present && c.pcie == 0x60 && c.aer == 0x100 && c.l1ss == 0x200);
    CHECK("speed and width decode (Gen 3 x8)", nvrmLinkGen(c.lnkSta) == 3 && nvrmLinkWidth(c.lnkSta) == 8);
    CHECK("Link Control, Link Control 2 and Device Control 2 are read", c.lnkCtl == 0x0042 && c.lnkCtl2 == 5 && c.devCtl2 == 2);
    CHECK("a later read reuses the offsets it found", nvrmLinkRead(&card, &c).aer == 0x100);
    Fake dead("dead"); dead.w16(0, 0xffff);
    NvrmLinkRegs g = nvrmLinkRead(&dead, &none);
    CHECK("a vendor ID of 0xffff is a card that is gone, and nothing else is read", g.gone && !g.present);
    CHECK("no device at all reads as absent", !nvrmLinkRead((Fake *)nullptr, &none).present);

    // ASPM off: both ends, card first, L1 before the substates, every other bit kept
    NvrmAspmOff plan = nvrmAspmOffPlan(&c, &p);
    CHECK("the plan clears L0s/L1 and keeps the other Link Control bits", plan.change && plan.epCtl == 0x0040 && plan.upCtl == 0x0040);
    CHECK("the plan clears the four substate enables and keeps the rest of control 1", plan.epL1ss == 0x00400000 && plan.upL1ss == 0);
    gAll.clear();
    nvrmAspmOffApply(&card, &port, &c, &p, &plan);
    CHECK("write order: card ASPM, port ASPM, card substates, port substates",
          gAll.size() == 4 && gAll[0] == "card w16 070 0040" && gAll[1] == "port w16 070 0040" && gAll[2] == "card w32 208 00400000" && gAll[3] == "port w32 208 00000000");
    c = nvrmLinkRead(&card, &c); p = nvrmLinkRead(&port, &p);
    plan = nvrmAspmOffPlan(&c, &p);
    gAll.clear(); nvrmAspmOffApply(&card, &port, &c, &p, &plan);
    CHECK("a link already off is not written again", !plan.change && gAll.empty());
    CHECK("no plan without a PCIe capability at both ends", !nvrmAspmOffPlan(&c, &g).change && !nvrmAspmOffPlan(nullptr, &p).change);

    // events, as the watch sees the port
    NvrmLinkRegs prev = p, now = p;
    CHECK("the start read's retrain flags count as an event", (nvrmLinkEvents(&prev, &now, false) & kLinkEvRetrain) != 0);
    nvrmLinkAck(&port, &now);
    now = nvrmLinkRead(&port, &now);
    CHECK("the acknowledgement clears the retrain flags and nothing else in Link Status", now.lnkSta == 0x3083);
    CHECK("a quiet link has no events", nvrmLinkEvents(&prev, &now, true) == 0);
    port.w16(0x72, 0x2082 | 0x8000);   // Gen 2 now, autonomous bandwidth change
    NvrmLinkRegs n2 = nvrmLinkRead(&port, &now);
    unsigned ev = nvrmLinkEvents(&now, &n2, false);
    CHECK("a drop to Gen 2 is a speed event with the retrain flag", (ev & kLinkEvSpeed) && (ev & kLinkEvRetrain) && !(ev & kLinkEvWidth));
    port.w16(0x72, 0x2042);            // x4
    { const NvrmLinkRegs x4 = nvrmLinkRead(&port, &n2);
      CHECK("x8 to x4 is a width event", nvrmLinkEvents(&n2, &x4, false) & kLinkEvWidth); n2 = x4; }
    port.w16(0x72, 0x0083);            // DLL link active clear
    NvrmLinkRegs n3 = nvrmLinkRead(&port, &n2);
    CHECK("DLL link down is reported where the port reports DLL state", nvrmLinkEvents(&n2, &n3, false) & kLinkEvDllDown);
    NvrmLinkRegs cardNoDll = nvrmLinkRead(&card, &c);
    CHECK("and not where it does not (the card's Link Status bit 13 means nothing)", !(nvrmLinkEvents(&cardNoDll, &cardNoDll, false) & kLinkEvDllDown));
    port.w16(0x72, 0x2083); port.w32(0x110, 0x00000041); port.w32(0x104, 0x00004000);
    NvrmLinkRegs n4 = nvrmLinkRead(&port, &n3);
    ev = nvrmLinkEvents(&n3, &n4, false);
    CHECK("AER correctable (receiver error, bad DLLP) and uncorrectable (completion timeout) are events", (ev & kLinkEvCorr) && (ev & kLinkEvUncorr));
    nvrmLinkAck(&port, &n4);
    CHECK("the acknowledgement clears exactly the AER bits it saw", port.configRead32(0x110) == 0 && port.configRead32(0x104) == 0);
    port.w16(0x70, 0x0042);
    NvrmLinkRegs n5 = nvrmLinkRead(&port, &n4);
    CHECK("ASPM back on is an event only when -nvrmaspmoff switched it off",
          (nvrmLinkEvents(&n4, &n5, true) & kLinkEvAspmBack) && !(nvrmLinkEvents(&n4, &n5, false) & kLinkEvAspmBack));
    CHECK("a card that is gone is that event alone", nvrmLinkEvents(&n5, &g, true) == kLinkEvGone);

    // the NVRAM budget
    NvrmCrumbBudget b = {};
    CHECK("nothing pending, nothing written", !nvrmCrumbAllow(&b, 1000));
    b.pending = true;
    CHECK("the first record is written at once", nvrmCrumbAllow(&b, 5000) && b.writes == 1 && !b.pending);
    b.pending = true;
    CHECK("an event inside the 30 s gap waits", !nvrmCrumbAllow(&b, 20000) && b.pending);
    CHECK("and is written once the gap is over", nvrmCrumbAllow(&b, 35000) && b.writes == 2);
    for (uint64_t t = 70000; b.writes < kNvrmCrumbMax; t += 31000) { b.pending = true; nvrmCrumbAllow(&b, t); }
    b.pending = true;
    CHECK("at most 24 writes per boot", !nvrmCrumbAllow(&b, 10000000) && b.writes == kNvrmCrumbMax);

    // the record
    NvrmLinkTotals t = {};
    nvrmLinkTally(&t, kLinkEvCorr | kLinkEvRetrain, &n4, 412);
    nvrmLinkTally(&t, 0, &n4, 500);
    CHECK("tally: one event, one retrain, the AER kinds OR-ed", t.events == 1 && t.retrains == 1 && t.corSeen == 0x41 && t.uncSeen == 0x4000 && t.lastEvSec == 412);
    char rec[kNvrmCrumbLen];
    nvrmLinkCrumb(rec, sizeof rec, 0xdeadbeef, 420, &n4, &c, &t);
    const char *want = "nl1 boot=0xdeadbeef up=420s port=g3x8 card=g3x8 ctl=0x40/0x40 l1ss=0x0/0x0 ev=0x18@412s n=1 retr=1 cor=0x41 unc=0x4000 aspm=0";
    CHECK("the record reads as documented", std::strcmp(rec, want) == 0);
    if (std::strcmp(rec, want)) std::printf("     got: %s\n", rec);
    nvrmLinkCrumb(rec, sizeof rec, 1, 9, &n4, &g, nullptr);
    CHECK("a card that stopped answering says gone, and no totals without a watch", std::strcmp(rec, "nl1 boot=0x1 up=9s port=g3x8 card=gone ctl=0x40/0x0 l1ss=0x0/0x0") == 0);
    char tiny[12]; std::memset(tiny, 'X', sizeof tiny);
    const size_t len = nvrmLinkCrumb(tiny, sizeof tiny, 0xdeadbeef, 420, &n4, &c, &t);
    CHECK("a short buffer is cut, terminated, never overrun", len < sizeof tiny && tiny[sizeof tiny - 1] == 0 && std::strlen(tiny) == len);
    CHECK("the longest record fits the NVRAM variable", ([&] {
        NvrmLinkTotals m = { 0xffffffffu, 0xffffffffu, 0xffffffffu, 0xffffffffu, 0xffffffffu, 0xffffffffu, 0xffffffffu };
        NvrmLinkRegs w = n4; w.lnkSta = 0x3ff; w.lnkCtl = 0xffff; w.l1ss = 0x200; w.l1ssCtl1 = 0xf;
        char big[512]; return nvrmLinkCrumb(big, sizeof big, 0xffffffffu, 0xffffffffu, &w, &w, &m) < kNvrmCrumbLen - 1; }()));

    CHECK("nvrmlinkwatch: absent or 0 is off, 5 is 5 s, a huge value is held to an hour",
          nvrmLinkWatchMs(false, 5) == 0 && nvrmLinkWatchMs(true, 0) == 0 && nvrmLinkWatchMs(true, 5) == 5000 && nvrmLinkWatchMs(true, 999999) == 3600000);
    return bad;
}
'''
if hdr.exists():
    cxx = shutil.which("clang++") or shutil.which("g++")
    with tempfile.TemporaryDirectory(prefix="linkwatch-") as t:
        t = Path(t); (t / "t.cpp").write_text(harness)
        flags = ["-std=c++17", "-Wall", "-Wextra", "-Werror", "-g", "-fsanitize=address,undefined", "-fno-sanitize-recover=all"]
        r = subprocess.run([cxx, *flags, "-I", str(hdr.parent), str(t / "t.cpp"), "-o", str(t / "t")], capture_output=True, text=True)
        if r.returncode:   # no sanitizer runtime on this host: plain build
            subprocess.run([cxx, "-std=c++17", "-Wall", "-Wextra", "-Werror", "-I", str(hdr.parent), str(t / "t.cpp"), "-o", str(t / "t")], check=True)
        r = subprocess.run([str(t / "t")], capture_output=True, text=True); print(r.stdout, end=""); print(r.stderr, end="")
        if r.returncode: failures.append("linkwatch harness")
else:
    arm("the link watch header exists", False)

def wiring(src, label):
    ok = True
    def w(name, cond):
        nonlocal ok
        if not cond: ok = False
        if label == "now": arm(name, cond)
    w("the header is included", '#include "nvrm_linkwatch.h"' in src)
    w("the link is looked at once the adapter is up, after the ASPM decision",
      "enableAspmL1();\n        rtd3Arm();\n        linkStart();" in src)
    w("the watch stops before the adapter goes and at shutdown",
      "nvrm_power_stop();\n    linkStop();" in src and "linkStop();   // no link record" in src)
    body = src[src.index("void NVRM::enableAspmL1()"):src.index("void NVRM::restoreAspm()")] if "void NVRM::enableAspmL1()" in src else ""
    w("-nvrmaspmoff is read after -nvrmnoaspm and before the L1 opt-in",
      '"-nvrmaspmoff"' in body and body.index('"-nvrmnoaspm"') < body.index('"-nvrmaspmoff"') < body.index('"nvrmaspm"'))
    rest = src[src.index("void NVRM::restoreAspm()"):src.index("// What the app shows about the BAR")] if "void NVRM::restoreAspm()" in src else ""
    restore = rest[:rest.index("// ---- The link watch")] if "// ---- The link watch" in rest else rest
    w("the firmware's ASPM is not handed back at shutdown after -nvrmaspmoff", "forceAspmOff" not in restore)
    ls = src[src.index("void NVRM::linkStart()"):src.index("void NVRM::linkTick")] if "void NVRM::linkStart()" in src else ""
    w("the watch is opt-in: nvrmlinkwatch is read before anything is written or armed",
      'PE_parse_boot_argn("nvrmlinkwatch"' in ls and ls.index('"nvrmlinkwatch"') < ls.index("nvrmLinkAck") < ls.index("thread_call_allocate"))
    lc = src[src.index("void NVRM::linkCheck()"):src.index("void NVRM::linkCrumbWrite")] if "void NVRM::linkCheck()" in src else ""
    w("the card is read only after an event or with ASPM forced off", "if ((ev || fAspmForcedOff) && !fLinkCard.gone) {" in lc and "card = nvrmLinkRead(fPCI" in lc)
    w("NVRAM is written only through the budget", src.count("linkCrumbWrite(") == 4 and src.count("nvrmCrumbAllow(&fLinkBudget") == 2)
    lt = src[src.index("void NVRM::linkTick"):src.index("void NVRM::linkCheck()")] if "void NVRM::linkTick" in src else ""
    w("the tick does not touch the link while the GPU sleeps or is lost", "== kGpuPmRunning) s->linkCheck();" in lt)
    return ok

wiring(nvrm, "now")
r = subprocess.run(["git", "-C", str(root), "show", "f9e3dd0:kexts/NVRM/NVRM.cpp"], capture_output=True, text=True)
if r.returncode == 0:
    arm("negative control: the 3.2 source fails the wiring checks", not wiring(r.stdout, "3.2"))
else:
    print("skip negative control (3.2 revision not in this clone)")
if failures:
    print("FAILED:", ", ".join(failures)); sys.exit(1)
print("PASS")

/* The GPU's PCIe link: what it looks like, whether it changed, and a short record of it that outlives a hard freeze.
 * Pure functions and templates over the device type, no kernel calls, so tools/test_linkwatch.py builds them on a host
 * with a fake device.
 *
 * Why: RTX 5060 / 5060 Ti (GB206) cards on Intel 300/400-series boards freeze or lose the display at light load with the
 * slot at PCIe Gen 3, under NVIDIA's own Windows driver too; the reported cures are the slot at Gen 2 or PEG ASPM off in
 * the firmware. A freeze like that leaves nothing: the unified log is still in memory when the machine stops, and the
 * power button clears the sticky error bits. This keeps the evidence in NVRAM instead, and lets the link's power states
 * be switched off from the driver (-nvrmaspmoff) to test the ASPM half of that without a firmware option.
 *
 * Registers (offsets in the PCI Express capability): Device Status 0x0a, Link Capabilities 0x0c (bit 20: the port reports
 * Data Link Layer Link Active), Link Control 0x10 (bits 1:0 ASPM L0s/L1), Link Status 0x12 (3:0 speed, 9:4 width,
 * 11 training, 13 DLL link active, 14 bandwidth management status, 15 autonomous bandwidth status - 14 and 15 are set by
 * the port whenever the link retrained or changed speed or width and are cleared by writing 1), Link Control 2 0x30
 * (3:0 target speed), Device Control 2 0x28 (3:0 completion timeout range). Extended capabilities: AER (id 1) uncorrectable status +0x04, correctable status +0x10, both write-1-
 * to-clear; L1 PM Substates (id 0x1e) control 1 +0x08 (bits 3:0 PCI-PM L1.2, PCI-PM L1.1, ASPM L1.2, ASPM L1.1). */
#ifndef NVRM_LINKWATCH_H
#define NVRM_LINKWATCH_H
#include <stdint.h>
#include <stddef.h>

struct NvrmLinkRegs {
    bool present;        // the function answered (vendor ID not 0xffff) and has a PCIe capability
    bool gone;           // the vendor ID read back as 0xffff: nothing answers at this address any more
    uint8_t pcie;        // PCIe capability offset
    uint16_t aer, l1ss;  // extended capability offsets, 0 when absent
    uint16_t devSta, lnkCtl, lnkSta, lnkCtl2, devCtl2;
    uint32_t lnkCap;
    uint32_t aerUnc, aerCor, l1ssCtl1;
};

// PCIe 1..5 speeds as the Link Status field encodes them (1 = 2.5 GT/s ... 5 = 32 GT/s)
static inline unsigned nvrmLinkGen(uint16_t lnkSta) { return lnkSta & 0xf; }
static inline unsigned nvrmLinkWidth(uint16_t lnkSta) { return (lnkSta >> 4) & 0x3f; }

template <class D> static inline uint8_t nvrmLinkPcieCap(D *d)
{
    for (uint8_t c = d->configRead8(0x34) & 0xfc, n = 0; c && n < 48; c = d->configRead8(c + 1) & 0xfc, n++)
        if (d->configRead8(c) == 0x10) return c;
    return 0;
}
template <class D> static inline uint16_t nvrmLinkExtCap(D *d, uint16_t id)
{
    for (uint32_t off = 0x100, n = 0; off >= 0x100 && off < 0x1000 && n < 64; n++) {
        const uint32_t h = d->extendedConfigRead32(off);
        if (h == 0 || h == 0xffffffffu) return 0;
        if ((h & 0xffff) == id) return (uint16_t)off;
        off = h >> 20;
    }
    return 0;
}

// Reads one end. The capability offsets found on the first read are passed back in `known` so later reads (every few
// seconds) do not walk the lists again; pass a zeroed struct the first time.
template <class D> static inline NvrmLinkRegs nvrmLinkRead(D *d, const NvrmLinkRegs *known)
{
    NvrmLinkRegs r = {};
    if (!d) return r;
    if (d->configRead16(0x00) == 0xffff) { r.gone = true; return r; }
    r.pcie = (known && known->pcie) ? known->pcie : nvrmLinkPcieCap(d);
    if (!r.pcie) return r;
    r.present = true;
    r.aer  = (known && known->present) ? known->aer  : nvrmLinkExtCap(d, 0x0001);
    r.l1ss = (known && known->present) ? known->l1ss : nvrmLinkExtCap(d, 0x001e);
    r.devSta  = d->configRead16(r.pcie + 0x0a);
    r.lnkCap  = d->configRead32(r.pcie + 0x0c);
    r.lnkCtl  = d->configRead16(r.pcie + 0x10);
    r.lnkSta  = d->configRead16(r.pcie + 0x12);
    r.lnkCtl2 = d->configRead16(r.pcie + 0x30);
    r.devCtl2 = d->configRead16(r.pcie + 0x28);   // 3:0 completion timeout range: how long a read of a dead link can stall
    if (r.aer)  { r.aerUnc = d->extendedConfigRead32(r.aer + 0x04); r.aerCor = d->extendedConfigRead32(r.aer + 0x10); }
    if (r.l1ss) r.l1ssCtl1 = d->extendedConfigRead32(r.l1ss + 0x08);
    return r;
}

// Clears what this read found in the write-1-to-clear status bits (the two retrain flags in Link Status and the AER
// status words), so the next read shows only what happened since. Only the bits that were set are written back.
template <class D> static inline void nvrmLinkAck(D *d, const NvrmLinkRegs *r)
{
    if (!d || !r || !r->present) return;
    if (r->lnkSta & 0xc000) d->configWrite16(r->pcie + 0x12, (uint16_t)(r->lnkSta & 0xc000));
    if (r->aer && r->aerCor) d->extendedConfigWrite32(r->aer + 0x10, r->aerCor);
    if (r->aer && r->aerUnc) d->extendedConfigWrite32(r->aer + 0x04, r->aerUnc);
}

// ---- ASPM off (-nvrmaspmoff) -----------------------------------------------------------------------------------------
// The firmware's "PEG ASPM: Disabled", from the driver: L0s and L1 off in Link Control at both ends, and every L1 PM
// substate off. Disabling goes card first, then the port above it (the reverse of enabling, as Linux's pcie_aspm does),
// and L1 is off before its substates are touched, since a substate is only entered from L1.
struct NvrmAspmOff { bool change; uint16_t epCtl, upCtl; uint32_t epL1ss, upL1ss; };
static inline NvrmAspmOff nvrmAspmOffPlan(const NvrmLinkRegs *ep, const NvrmLinkRegs *up)
{
    NvrmAspmOff p = {};
    if (!ep || !up || !ep->present || !up->present) return p;
    p.epCtl = (uint16_t)(ep->lnkCtl & ~3u); p.upCtl = (uint16_t)(up->lnkCtl & ~3u);
    p.epL1ss = ep->l1ss ? (ep->l1ssCtl1 & ~0xfu) : 0; p.upL1ss = up->l1ss ? (up->l1ssCtl1 & ~0xfu) : 0;
    p.change = (ep->lnkCtl & 3) || (up->lnkCtl & 3) || (ep->l1ss && (ep->l1ssCtl1 & 0xf)) || (up->l1ss && (up->l1ssCtl1 & 0xf));
    return p;
}
template <class D, class U> static inline void nvrmAspmOffApply(D *ep, U *up, const NvrmLinkRegs *e, const NvrmLinkRegs *u,
                                                               const NvrmAspmOff *p)
{
    if (!p->change) return;
    if (e->lnkCtl & 3) ep->configWrite16(e->pcie + 0x10, p->epCtl);
    if (u->lnkCtl & 3) up->configWrite16(u->pcie + 0x10, p->upCtl);
    if (e->l1ss && (e->l1ssCtl1 & 0xf)) ep->extendedConfigWrite32(e->l1ss + 0x08, p->epL1ss);
    if (u->l1ss && (u->l1ssCtl1 & 0xf)) up->extendedConfigWrite32(u->l1ss + 0x08, p->upL1ss);
}

// ---- What changed between two reads of the port above the card --------------------------------------------------------
enum {
    kLinkEvGone     = 1u << 0,   // the card's vendor ID reads 0xffff
    kLinkEvSpeed    = 1u << 1,   // negotiated speed differs from the last read
    kLinkEvWidth    = 1u << 2,   // negotiated width differs
    kLinkEvRetrain  = 1u << 3,   // the port set a retrain flag (Link Status 14/15) since the last acknowledgement
    kLinkEvCorr     = 1u << 4,   // AER correctable error bits (receiver error, bad TLP, bad DLLP, replay...)
    kLinkEvUncorr   = 1u << 5,   // AER uncorrectable error bits (completion timeout, surprise down, malformed TLP...)
    kLinkEvAspmBack = 1u << 6,   // ASPM was switched off by -nvrmaspmoff and is on again
    kLinkEvDllDown  = 1u << 7,   // the port reports DLL link active and it is not
    kLinkEvTraining = 1u << 8,   // the link is training at the moment of the read
};
static inline unsigned nvrmLinkEvents(const NvrmLinkRegs *prev, const NvrmLinkRegs *now, bool aspmForcedOff)
{
    unsigned ev = 0;
    if (!now) return 0;
    if (now->gone) return kLinkEvGone;
    if (!now->present) return 0;
    if (prev && prev->present) {
        if (nvrmLinkGen(prev->lnkSta) != nvrmLinkGen(now->lnkSta)) ev |= kLinkEvSpeed;
        if (nvrmLinkWidth(prev->lnkSta) != nvrmLinkWidth(now->lnkSta)) ev |= kLinkEvWidth;
    }
    if (now->lnkSta & 0xc000) ev |= kLinkEvRetrain;
    if (now->lnkSta & 0x0800) ev |= kLinkEvTraining;
    if ((now->lnkCap & (1u << 20)) && !(now->lnkSta & (1u << 13))) ev |= kLinkEvDllDown;
    if (now->aer && now->aerCor) ev |= kLinkEvCorr;
    if (now->aer && now->aerUnc) ev |= kLinkEvUncorr;
    if (aspmForcedOff && (now->lnkCtl & 3)) ev |= kLinkEvAspmBack;
    return ev;
}

// ---- The record kept in NVRAM -------------------------------------------------------------------------------------------
// One variable, overwritten: the boot's link as the watch first saw it, then the latest event and running totals. Flash
// is written only when something changed, at most once per kNvrmCrumbGapMs after the first write and at most
// kNvrmCrumbMax times per boot, so a link that errors constantly cannot wear the NVRAM store. An event that arrives inside
// the gap is kept as pending and written when the gap is over.
#define NVRM_LINK_CRUMB_VAR "nullmoth-link"
enum { kNvrmCrumbGapMs = 30000, kNvrmCrumbMax = 24, kNvrmCrumbLen = 200 };
struct NvrmCrumbBudget { uint64_t lastMs; unsigned writes; bool pending; };
static inline bool nvrmCrumbAllow(NvrmCrumbBudget *b, uint64_t nowMs)
{
    if (!b->pending) return false;
    if (b->writes >= kNvrmCrumbMax) return false;
    if (b->writes && nowMs - b->lastMs < kNvrmCrumbGapMs && nowMs >= b->lastMs) return false;
    b->writes++; b->lastMs = nowMs; b->pending = false;
    return true;
}

struct NvrmLinkTotals { unsigned events, retrains, aspmBack; uint32_t corSeen, uncSeen; unsigned lastEv; uint32_t lastEvSec; };

static inline size_t nvrmCrumbPut(char *buf, size_t cap, size_t at, const char *s)
{
    while (*s && at + 1 < cap) buf[at++] = *s++;
    if (cap) buf[at < cap ? at : cap - 1] = 0;
    return at;
}
static inline size_t nvrmCrumbHex(char *buf, size_t cap, size_t at, uint32_t v)
{
    char t[11]; int n = 0; t[n++] = '0'; t[n++] = 'x';
    bool lead = true;
    for (int s = 28; s >= 0; s -= 4) {
        const unsigned d = (v >> s) & 0xf;
        if (lead && d == 0 && s) continue;
        lead = false; t[n++] = (char)(d < 10 ? '0' + d : 'a' + d - 10);
    }
    t[n] = 0;
    return nvrmCrumbPut(buf, cap, at, t);
}
static inline size_t nvrmCrumbDec(char *buf, size_t cap, size_t at, uint32_t v)
{
    char t[11]; int n = 0; char r[11]; int m = 0;
    do { r[m++] = (char)('0' + v % 10); v /= 10; } while (v && m < 10);
    while (m) t[n++] = r[--m];
    t[n] = 0;
    return nvrmCrumbPut(buf, cap, at, t);
}
// "nl1 boot=<id> up=<s>s port=g3x8 card=g3x8 ctl=0x40/0x40 l1ss=0x0/0x0 ev=0x18@412s n=3 retr=2 cor=0x41 unc=0x0 aspm=0"
// boot: a number the kernel picks at random per boot, so a record can be told from the boot that wrote it. card fields
// are "gone" when the card stopped answering and "-" when it was not read.
static inline size_t nvrmLinkCrumb(char *buf, size_t cap, uint32_t bootId, uint32_t upSec, const NvrmLinkRegs *port,
                                   const NvrmLinkRegs *card, const NvrmLinkTotals *t)
{
    size_t at = 0;
    if (!buf || !cap) return 0;
    buf[0] = 0;
    at = nvrmCrumbPut(buf, cap, at, "nl1 boot="); at = nvrmCrumbHex(buf, cap, at, bootId);
    at = nvrmCrumbPut(buf, cap, at, " up=");      at = nvrmCrumbDec(buf, cap, at, upSec); at = nvrmCrumbPut(buf, cap, at, "s");
    at = nvrmCrumbPut(buf, cap, at, " port=");
    if (port && port->present) { at = nvrmCrumbPut(buf, cap, at, "g"); at = nvrmCrumbDec(buf, cap, at, nvrmLinkGen(port->lnkSta));
                                 at = nvrmCrumbPut(buf, cap, at, "x"); at = nvrmCrumbDec(buf, cap, at, nvrmLinkWidth(port->lnkSta)); }
    else at = nvrmCrumbPut(buf, cap, at, "-");
    at = nvrmCrumbPut(buf, cap, at, " card=");
    if (card && card->gone) at = nvrmCrumbPut(buf, cap, at, "gone");
    else if (card && card->present) { at = nvrmCrumbPut(buf, cap, at, "g"); at = nvrmCrumbDec(buf, cap, at, nvrmLinkGen(card->lnkSta));
                                      at = nvrmCrumbPut(buf, cap, at, "x"); at = nvrmCrumbDec(buf, cap, at, nvrmLinkWidth(card->lnkSta)); }
    else at = nvrmCrumbPut(buf, cap, at, "-");
    at = nvrmCrumbPut(buf, cap, at, " ctl="); at = nvrmCrumbHex(buf, cap, at, port && port->present ? port->lnkCtl : 0);
    at = nvrmCrumbPut(buf, cap, at, "/");     at = nvrmCrumbHex(buf, cap, at, card && card->present ? card->lnkCtl : 0);
    at = nvrmCrumbPut(buf, cap, at, " l1ss="); at = nvrmCrumbHex(buf, cap, at, port && port->l1ss ? port->l1ssCtl1 & 0xf : 0);
    at = nvrmCrumbPut(buf, cap, at, "/");      at = nvrmCrumbHex(buf, cap, at, card && card->l1ss ? card->l1ssCtl1 & 0xf : 0);
    if (t) {
        at = nvrmCrumbPut(buf, cap, at, " ev="); at = nvrmCrumbHex(buf, cap, at, t->lastEv);
        at = nvrmCrumbPut(buf, cap, at, "@");    at = nvrmCrumbDec(buf, cap, at, t->lastEvSec); at = nvrmCrumbPut(buf, cap, at, "s");
        at = nvrmCrumbPut(buf, cap, at, " n=");  at = nvrmCrumbDec(buf, cap, at, t->events);
        at = nvrmCrumbPut(buf, cap, at, " retr="); at = nvrmCrumbDec(buf, cap, at, t->retrains);
        at = nvrmCrumbPut(buf, cap, at, " cor="); at = nvrmCrumbHex(buf, cap, at, t->corSeen);
        at = nvrmCrumbPut(buf, cap, at, " unc="); at = nvrmCrumbHex(buf, cap, at, t->uncSeen);
        at = nvrmCrumbPut(buf, cap, at, " aspm="); at = nvrmCrumbDec(buf, cap, at, t->aspmBack);
    }
    return at;
}

// Folds one read's events into the running totals (the AER words are OR-ed: which kinds of error were seen this boot).
static inline void nvrmLinkTally(NvrmLinkTotals *t, unsigned ev, const NvrmLinkRegs *port, uint32_t upSec)
{
    if (!t || !ev) return;
    t->events++; t->lastEv = ev; t->lastEvSec = upSec;
    if (ev & (kLinkEvRetrain | kLinkEvSpeed | kLinkEvWidth)) t->retrains++;
    if (ev & kLinkEvAspmBack) t->aspmBack++;
    if (port && port->aer) { t->corSeen |= port->aerCor; t->uncSeen |= port->aerUnc; }
}

// nvrmlinkwatch=<seconds>: 0 or absent is off; anything else is held to 1..3600.
static inline uint32_t nvrmLinkWatchMs(bool given, uint32_t sec)
{
    if (!given || sec == 0) return 0;
    if (sec > 3600) sec = 3600;
    return sec * 1000u;
}
#endif

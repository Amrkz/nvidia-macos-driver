/* GPU hang detection and the recovery it allows (boot-arg nvrmhang). Pure functions on a small state, no kernel calls,
 * so tools/test_hang_policy.py can compile and drive it on a host. NVRM.cpp feeds it events (Xids from nv_log_error,
 * composites NVAccel gave up waiting for, a firmware read that took too long, a dead register read) and a tick once a
 * second, and does what the returned action says. Nothing here touches the GPU.
 *
 * Without nvrmhang nothing calls this and the driver behaves as before. The levels:
 *   1  watch: the RM's own once-a-second checks run (the GSP heartbeat, "is the GPU still on the bus"), every verdict
 *      is logged and published in the registry (nvrm-hang), nothing else changes.
 *   2  fail safe: as 1, and a GPU the RM has given up on (it asked for a reset) or that left the bus is marked lost, so
 *      no part of the driver waits on it again; the machine stays usable until a restart.
 *   3  restart: as 2, and one in-place restart of the GPU per boot is tried first (the system-sleep path: user channels
 *      stopped, RM standby, RM resume, channels restarted, heads re-lit). NOT VALIDATED ON HARDWARE.
 *
 * Every threshold is chosen to stay quiet on a GPU that is only slow: a single late composite, one Xid from an app's
 * own channel (the RM already recovered it: robust channels) or one slow firmware read is never a verdict on its own. */
#ifndef NVRM_HANG_POLICY_H
#define NVRM_HANG_POLICY_H

#include <stdint.h>

enum NvrmHangMode { kHangOff = 0, kHangWatch = 1, kHangFailSafe = 2, kHangRestart = 3 };

enum NvrmHangEvent {
    kHangEvXid = 1,          // arg: the Xid number nv_log_error reported
    kHangEvSurfTimeout = 2,  // NVAccel: a composite was not finished within its wait (100 ms) and the swap went ahead
    kHangEvSurfDone = 3,     // NVAccel: a composite that had to be waited for finished in time (the GPU makes progress)
    kHangEvFwSlow = 4,       // a firmware read held the RM lock longer than the utilization limit (500 ms)
    kHangEvBusDead = 5,      // PMC_BOOT_0 read back as all ones or zero
    kHangEvBusAlive = 6,     // PMC_BOOT_0 read back sane
    kHangEvRecovered = 7,    // a restart finished with the GPU running again
    kHangEvRestartFailed = 8 // a restart finished with the GPU not answering, or was refused by its preflight
};

enum NvrmHangVerdict {
    kHangOk = 0,
    kHangSuspect = 1,   // something late or an Xid burst, not yet a verdict that allows action
    kHangStalled = 2,   // no composite has finished for the stall window while some kept timing out
    kHangFatal = 3,     // the RM declared the GPU needs a reset (GSP error, fatal timeout, recovery action)
    kHangLost = 4,      // the GPU does not answer on the bus
    kHangGaveUp = 5     // marked lost by the driver (fail-safe done); stays until restart
};

enum NvrmHangAction { kHangActNone = 0, kHangActProbeBus = 1, kHangActFailSafe = 2, kHangActRestart = 3 };

enum NvrmXidClass { kXidInfo = 0, kXidChannel = 1, kXidGspSlow = 2, kXidFatal = 3, kXidOffBus = 4 };

// Xids as the RM numbers them (src/common/sdk/nvidia/inc/nverror.h, 620.70.06).
// Channel: the RM's robust-channel recovery already reset the faulting channel and told its client (Vulkan device lost);
//   the GPU itself is fine. Only a long burst of them is worth a line, and it is never acted on.
// GspSlow: 119 GSP_RPC_TIMEOUT. One means GSP-RM was slow to answer one call; the RM itself decides when that becomes
//   fatal (nvrmGspTimeoutFatal in nvrm_startup_policy.h). Three in the window are treated as fatal here as well.
// Fatal: the RM marks the GPU for reset (gpuMarkDeviceForReset) or the firmware stopped: nothing it runs will finish.
// OffBus: 79, the RM itself saw the GPU fall off the bus.
static inline int nvrmXidClass(unsigned xid)
{
    switch (xid) {
    case 79: return kXidOffBus;
    case 119: return kXidGspSlow;
    case 62:    // PMU_HALT_ERROR
    case 95:    // ROBUST_CHANNEL_UNCONTAINED_ERROR
    case 120:   // GSP_ERROR (heartbeat dead, CrashCat report)
    case 140:   // UNRECOVERABLE_ECC_ERROR_ESCAPE
    case 143:   // GPU_INIT_ERROR
    case 154:   // GPU_RECOVERY_ACTION_CHANGED (the RM now asks for a reset)
    case 158:   // GPU_FATAL_TIMEOUT
    case 167:   // PCIE_FATAL_TIMEOUT
    case 169:   // SEC2_HALT_ERROR
    case 175:   // MEMORY_SUBSYSTEM_ERROR
    case 179:   // GPU_CONTAINMENT_ERROR
    case 182:   // PCIE_RESET_FAILURE
    case 183:   // GSP_OOM_ERROR
        return kXidFatal;
    case 13: case 31: case 32: case 43: case 44: case 45: case 69: case 109:
    case 39: case 40: case 41: case 70: case 71: case 72: case 75: case 76: case 77: case 85:
        return kXidChannel;
    default: return kXidInfo;
    }
}

struct NvrmHangLimits {
    uint32_t stallMs;          // no composite finished for this long ...
    uint32_t stallTimeouts;    // ... while at least this many timed out: stalled
    uint32_t windowMs;         // the window Xid and slow-read counts are kept over
    uint32_t channelBurst;     // channel Xids in the window that make a suspect (logged only)
    uint32_t gspSlowFatal;     // GSP_RPC_TIMEOUT Xids in the window treated as fatal
    uint32_t fwSlowSuspect;    // slow firmware reads in the window that make a suspect and ask for a bus probe
    uint32_t busDeadProbes;    // consecutive dead reads (one per tick) before the GPU is lost
    uint32_t maxRestarts;      // restarts per boot
    uint32_t restartGraceMs;   // a new verdict this soon after a restart goes straight to fail safe
};

static inline struct NvrmHangLimits nvrmHangDefaultLimits(void)
{
    struct NvrmHangLimits l;
    l.stallMs = 10000; l.stallTimeouts = 20; l.windowMs = 60000; l.channelBurst = 8; l.gspSlowFatal = 3;
    l.fwSlowSuspect = 2; l.busDeadProbes = 2; l.maxRestarts = 1; l.restartGraceMs = 60000;
    return l;
}

struct NvrmHangState {
    int mode;
    int verdict;
    uint64_t nowMs;
    uint64_t lastProgressMs;    // last composite that finished (or the start)
    uint32_t timeoutsSinceProgress;
    uint64_t windowStartMs;
    uint32_t channelXids, gspSlowXids, fwSlow;
    uint32_t busDead;
    uint32_t restarts;
    uint64_t lastRestartMs;     // 0 = never
    int restarting;             // an action is out; no second one until it reports back
    unsigned lastXid;
    uint32_t verdicts;          // how many verdicts above suspect this boot (for the log)
};

static inline void nvrmHangInit(struct NvrmHangState *s, int mode, uint64_t nowMs)
{
    s->mode = mode < kHangOff ? kHangOff : mode > kHangRestart ? kHangRestart : mode;
    s->verdict = kHangOk; s->nowMs = nowMs; s->lastProgressMs = nowMs; s->timeoutsSinceProgress = 0;
    s->windowStartMs = nowMs; s->channelXids = s->gspSlowXids = s->fwSlow = 0; s->busDead = 0;
    s->restarts = 0; s->lastRestartMs = 0; s->restarting = 0; s->lastXid = 0; s->verdicts = 0;
}

// What a verdict allows at the configured level. Lost: there is nothing to restart (the device is gone from the bus), so
// even level 3 only fails safe. Fatal and stalled: level 3 restarts while the budget lasts and the last restart is not
// recent; otherwise level 2 and 3 fail safe on fatal. A stall alone never fails safe: the RM has not given up, the
// compositor no longer waits on it (the 100 ms wait), and marking the GPU lost would only take the display away.
static inline int nvrmHangActionFor(const struct NvrmHangState *s, const struct NvrmHangLimits *l, int verdict)
{
    if (s->mode < kHangFailSafe || s->restarting || s->verdict == kHangGaveUp) return kHangActNone;
    const int recent = s->lastRestartMs && s->nowMs - s->lastRestartMs < l->restartGraceMs;
    const int canRestart = s->mode >= kHangRestart && s->restarts < l->maxRestarts && !recent;
    switch (verdict) {
    case kHangLost: return kHangActFailSafe;
    case kHangFatal: return canRestart ? kHangActRestart : kHangActFailSafe;
    case kHangStalled: return canRestart ? kHangActRestart : (recent ? kHangActFailSafe : kHangActNone);
    default: return kHangActNone;
    }
}

// Raise the verdict (it never goes down by itself above suspect: a fatal GPU does not heal) and return the action.
static inline int nvrmHangRaise(struct NvrmHangState *s, const struct NvrmHangLimits *l, int verdict)
{
    if (s->verdict == kHangGaveUp) return kHangActNone;
    const int act = nvrmHangActionFor(s, l, verdict);
    if (verdict > s->verdict) { s->verdict = verdict; if (verdict >= kHangStalled) s->verdicts++; }
    if (act == kHangActRestart) { s->restarting = 1; s->restarts++; s->lastRestartMs = s->nowMs ? s->nowMs : 1; }
    if (act == kHangActFailSafe) s->restarting = 1;
    return act;
}

static inline void nvrmHangRoll(struct NvrmHangState *s, const struct NvrmHangLimits *l)
{
    if (s->nowMs - s->windowStartMs >= l->windowMs) {
        s->windowStartMs = s->nowMs; s->channelXids = s->gspSlowXids = s->fwSlow = 0;
        if (s->verdict == kHangSuspect) s->verdict = kHangOk;
    }
}

// One event. Returns the action the caller must take now (kHangActNone almost always).
static inline int nvrmHangEventRaw(struct NvrmHangState *s, const struct NvrmHangLimits *l, int ev, unsigned arg)
{
    if (s->mode == kHangOff) return kHangActNone;
    nvrmHangRoll(s, l);
    switch (ev) {
    case kHangEvXid: {
        s->lastXid = arg;
        switch (nvrmXidClass(arg)) {
        case kXidOffBus: return nvrmHangRaise(s, l, kHangLost);
        case kXidFatal: return nvrmHangRaise(s, l, kHangFatal);
        case kXidGspSlow:
            if (++s->gspSlowXids >= l->gspSlowFatal) return nvrmHangRaise(s, l, kHangFatal);
            if (s->verdict < kHangSuspect) s->verdict = kHangSuspect;
            return kHangActProbeBus;
        case kXidChannel:
            if (++s->channelXids >= l->channelBurst && s->verdict < kHangSuspect) s->verdict = kHangSuspect;
            return kHangActNone;
        default: return kHangActNone;
        }
    }
    case kHangEvSurfTimeout:
        s->timeoutsSinceProgress++;
        return kHangActNone;   // judged on the tick, so a burst of swaps cannot decide faster than the clock
    case kHangEvSurfDone:
        s->lastProgressMs = s->nowMs; s->timeoutsSinceProgress = 0;
        if (s->verdict == kHangStalled && !s->restarting) s->verdict = kHangOk;   // it moved again on its own
        return kHangActNone;
    case kHangEvFwSlow:
        if (++s->fwSlow >= l->fwSlowSuspect && s->verdict < kHangSuspect) s->verdict = kHangSuspect;
        return kHangActProbeBus;
    case kHangEvBusDead:
        if (++s->busDead >= l->busDeadProbes) return nvrmHangRaise(s, l, kHangLost);
        return kHangActProbeBus;   // look again on the next tick before deciding
    case kHangEvBusAlive:
        s->busDead = 0;
        return kHangActNone;
    case kHangEvRecovered:
        s->restarting = 0; s->verdict = kHangOk; s->busDead = 0;
        s->lastProgressMs = s->nowMs; s->timeoutsSinceProgress = 0;
        s->channelXids = s->gspSlowXids = s->fwSlow = 0; s->windowStartMs = s->nowMs;
        return kHangActNone;
    case kHangEvRestartFailed:
        s->restarting = 0;
        if (s->mode >= kHangFailSafe) { s->restarting = 1; return kHangActFailSafe; }
        return kHangActNone;
    default: return kHangActNone;
    }
}

// While a restart or fail-safe is out the GPU is expected to misbehave (the standby itself can time out RPCs), so the
// events are still counted but ask for nothing, not even a probe; the action reports back with Recovered/RestartFailed.
static inline int nvrmHangEvent(struct NvrmHangState *s, const struct NvrmHangLimits *l, int ev, unsigned arg)
{
    const int busy = s->restarting && ev != kHangEvRecovered && ev != kHangEvRestartFailed;
    const int act = nvrmHangEventRaw(s, l, ev, arg);
    return busy && act == kHangActProbeBus ? kHangActNone : act;
}

// The fail-safe was carried out: the GPU is marked lost for the rest of this boot and no further action follows.
static inline void nvrmHangGaveUp(struct NvrmHangState *s) { s->verdict = kHangGaveUp; s->restarting = 0; }

// Once a second. A stall needs both time without progress and a count of composites that gave up, so an idle desktop
// (no composites at all, so no timeouts) is never stalled and a GPU that finishes even one composite is not either.
static inline int nvrmHangTick(struct NvrmHangState *s, const struct NvrmHangLimits *l, uint64_t nowMs)
{
    if (s->mode == kHangOff) return kHangActNone;
    if (nowMs > s->nowMs) s->nowMs = nowMs;
    nvrmHangRoll(s, l);
    if (s->verdict == kHangGaveUp || s->restarting) return kHangActNone;
    if (s->busDead) return kHangActProbeBus;
    if (s->timeoutsSinceProgress >= l->stallTimeouts && s->nowMs - s->lastProgressMs >= l->stallMs) {
        if (s->verdict < kHangStalled) {
            const int act = nvrmHangRaise(s, l, kHangStalled);
            return act == kHangActNone ? kHangActProbeBus : act;
        }
        // Already stalled: nothing new unless the level allows an action now (a restart's grace ran out, say).
        return nvrmHangActionFor(s, l, kHangStalled) == kHangActNone ? kHangActNone : nvrmHangRaise(s, l, kHangStalled);
    }
    if (s->timeoutsSinceProgress && s->verdict < kHangSuspect && s->nowMs - s->lastProgressMs >= l->stallMs / 2)
        s->verdict = kHangSuspect;
    return kHangActNone;
}

static inline const char *nvrmHangVerdictName(int v)
{
    switch (v) {
    case kHangOk: return "ok";
    case kHangSuspect: return "suspect";
    case kHangStalled: return "stalled (no GPU progress)";
    case kHangFatal: return "fatal (the RM asks for a GPU reset)";
    case kHangLost: return "lost (the GPU does not answer on the bus)";
    case kHangGaveUp: return "given up (GPU marked lost until restart)";
    default: return "?";
    }
}
static inline const char *nvrmHangActionName(int a)
{
    switch (a) {
    case kHangActNone: return "none";
    case kHangActProbeBus: return "probe the bus";
    case kHangActFailSafe: return "fail safe";
    case kHangActRestart: return "restart the GPU";
    default: return "?";
    }
}

#endif

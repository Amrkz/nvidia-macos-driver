// nvrm_igpu_proxy.h: when does the NVIDIA framebuffer stand in for a panel that the integrated GPU lit?
//
// BIOS Hybrid laptops wire the internal panel to the integrated GPU. The NVIDIA GPU has no display connected, so
// NVKMS reports zero displays and the framebuffer would refuse to start, and then the accelerator never gets its
// device. With boot-arg nvfbigpu=1 the framebuffer instead starts as a proxy head: it describes the firmware console
// (the integrated GPU's stolen-memory framebuffer) as the only mode, publishes that memory as a CPU-only scanout and
// refuses NVKMS flips, so the accelerator renders on the NVIDIA GPU and copies each frame into the panel's memory.
//
// This file holds the decision only (pure C, no IOKit), so a host test can prove it. It is conservative on purpose:
// a console that sits inside one of the NVIDIA GPU's own BARs is that GPU's console and is not a proxy target, and a
// machine without an Intel display-class PCI device has no integrated GPU to stand in for.
//
// nvfbigpu=2 (auto) is for a desktop whose motherboard output is wired to the integrated GPU (an Intel board with an
// HDMI or DP port and the BIOS primary display on the integrated GPU). The proxy starts only when the NVIDIA GPU finds
// no display at start, as with 1, and on top of that only when no Intel framebuffer driver owns the integrated GPU:
// such a driver reprograms the display engine and reallocates the memory the firmware console sits in, so copying into
// the console address would write into memory that driver owns. Once up, the proxy hands the desktop to a display that
// appears on the NVIDIA GPU, and takes it back when the last one goes away (nvrm_proxy_next). With 1 the proxy never
// hands over: on a BIOS Hybrid laptop the panel is always there, so an external monitor is a second display.

#ifndef NVRM_IGPU_PROXY_H
#define NVRM_IGPU_PROXY_H

#include <stdint.h>

#define NVRM_PROXY_MAX_BARS 8

struct nvrm_proxy_console {
    uint64_t base;          // physical address of the firmware console
    uint32_t width, height; // visible size in pixels
    uint32_t pitch;         // bytes per row
    uint32_t depth;         // bits per pixel
};

struct nvrm_proxy_range { uint64_t base, size; };

enum nvrm_proxy_verdict {
    NVRM_PROXY_OK = 0,
    NVRM_PROXY_OFF,             // boot-arg not set
    NVRM_PROXY_NO_CONSOLE,      // no usable console description
    NVRM_PROXY_BAD_FORMAT,      // not 32 bit per pixel, or pitch smaller than a row
    NVRM_PROXY_TOO_LARGE,       // implausible size (corrupt console record)
    NVRM_PROXY_NO_IGPU,         // no Intel display-class device on the bus
    NVRM_PROXY_OWN_CONSOLE,     // the console lives in the NVIDIA GPU's own BAR
    NVRM_PROXY_IGPU_DRIVEN      // auto only: an Intel framebuffer driver owns the integrated GPU (it is not the console's)
};

// The boot-arg's value: absent or 0 off, 2 auto, any other value always (what every value but 0 meant before auto).
enum nvrm_proxy_mode { NVRM_PROXY_MODE_OFF = 0, NVRM_PROXY_MODE_ALWAYS = 1, NVRM_PROXY_MODE_AUTO = 2 };
static inline enum nvrm_proxy_mode nvrm_proxy_mode_of(int present, uint32_t value)
{
    if (!present || !value) return NVRM_PROXY_MODE_OFF;
    return value == 2 ? NVRM_PROXY_MODE_AUTO : NVRM_PROXY_MODE_ALWAYS;
}

static inline enum nvrm_proxy_verdict nvrm_proxy_decide_mode(enum nvrm_proxy_mode mode, const struct nvrm_proxy_console *c,
                                                             int intelDisplayPresent, int intelDriven,
                                                             const struct nvrm_proxy_range *nvBars, unsigned nBars)
{
    if (mode == NVRM_PROXY_MODE_OFF) return NVRM_PROXY_OFF;
    if (!c || !c->base || !c->width || !c->height) return NVRM_PROXY_NO_CONSOLE;
    if (c->depth != 32 || c->pitch < c->width * 4u) return NVRM_PROXY_BAD_FORMAT;
    // 16384 x 8192 x 4 bytes is more than any panel firmware lights; anything beyond is a corrupt record
    if (c->width > 16384u || c->height > 8192u || (uint64_t)c->pitch * c->height > (512ull << 20)) return NVRM_PROXY_TOO_LARGE;
    if (!intelDisplayPresent) return NVRM_PROXY_NO_IGPU;
    const uint64_t end = c->base + (uint64_t)c->pitch * c->height;
    for (unsigned i = 0; i < nBars && i < NVRM_PROXY_MAX_BARS; i++) {
        const uint64_t b = nvBars[i].base, e = nvBars[i].base + nvBars[i].size;
        if (nvBars[i].size && c->base < e && end > b) return NVRM_PROXY_OWN_CONSOLE;
    }
    if (mode == NVRM_PROXY_MODE_AUTO && intelDriven) return NVRM_PROXY_IGPU_DRIVEN;
    return NVRM_PROXY_OK;
}

// nvfbigpu=1 as before: any non-zero boot-arg, no driver check.
static inline enum nvrm_proxy_verdict nvrm_proxy_decide(int bootArg, const struct nvrm_proxy_console *c,
                                                        int intelDisplayPresent,
                                                        const struct nvrm_proxy_range *nvBars, unsigned nBars)
{
    return nvrm_proxy_decide_mode(bootArg ? NVRM_PROXY_MODE_ALWAYS : NVRM_PROXY_MODE_OFF, c, intelDisplayPresent, 0, nvBars, nBars);
}

// After the start: who has the desktop. SHOWN: the proxy is a connected display and frames are copied to the panel.
// STANDBY (auto only): a display on the NVIDIA GPU has a mode, the proxy reports itself disconnected and nothing is copied.
// RETIRED (auto only): an Intel framebuffer driver started on the integrated GPU after the proxy did; its memory is that
// driver's now, so the proxy stays disconnected for the rest of the boot. NONE: no proxy this boot; nothing ever changes.
enum nvrm_proxy_state { NVRM_PXS_NONE = 0, NVRM_PXS_SHOWN, NVRM_PXS_STANDBY, NVRM_PXS_RETIRED };
enum nvrm_proxy_event {
    NVRM_PXE_RTX_LIT = 0,   // a display on the NVIDIA GPU got a mode from WindowServer, or came back and was lit again
    NVRM_PXE_RTX_GONE,      // a display on the NVIDIA GPU went away
    NVRM_PXE_SETTLED,       // the settle delay after RTX_GONE ran out
    NVRM_PXE_IGPU_DRIVER    // an Intel framebuffer driver published on the integrated GPU
};
enum nvrm_proxy_action {
    NVRM_PXA_NONE = 0,
    NVRM_PXA_HIDE,          // report disconnected, stop handing out the panel's memory
    NVRM_PXA_ARM,           // start (or restart) the settle delay; the decision is made when it runs out
    NVRM_PXA_SHOW,          // report connected again, frames go to the panel again
    NVRM_PXA_RETIRE         // as HIDE, for good
};

// rtxLit: how many displays on the NVIDIA GPU are connected and have a mode right now (after the event).
// A display that goes away is not answered at once: a DisplayPort monitor that goes to sleep, or one switched to another
// input, drops its link for seconds, and moving the desktop to the motherboard output and back each time would shuffle
// every window. RTX_GONE only arms the settle delay; SETTLED shows the proxy if nothing came back in the meantime.
static inline enum nvrm_proxy_action nvrm_proxy_next(enum nvrm_proxy_mode mode, enum nvrm_proxy_state *s,
                                                     enum nvrm_proxy_event e, unsigned rtxLit)
{
    if (!s || mode != NVRM_PROXY_MODE_AUTO) return NVRM_PXA_NONE;
    if (*s == NVRM_PXS_NONE || *s == NVRM_PXS_RETIRED) return NVRM_PXA_NONE;
    switch (e) {
    case NVRM_PXE_IGPU_DRIVER:
        *s = NVRM_PXS_RETIRED; return NVRM_PXA_RETIRE;
    case NVRM_PXE_RTX_LIT:
        if (*s == NVRM_PXS_SHOWN && rtxLit > 0) { *s = NVRM_PXS_STANDBY; return NVRM_PXA_HIDE; }
        return NVRM_PXA_NONE;
    case NVRM_PXE_RTX_GONE:
        return (*s == NVRM_PXS_STANDBY && rtxLit == 0) ? NVRM_PXA_ARM : NVRM_PXA_NONE;
    case NVRM_PXE_SETTLED:
        if (*s == NVRM_PXS_STANDBY && rtxLit == 0) { *s = NVRM_PXS_SHOWN; return NVRM_PXA_SHOW; }
        return NVRM_PXA_NONE;
    }
    return NVRM_PXA_NONE;
}

// Boot-arg nvfbigpuback=<seconds>: the settle delay; 1..120, anything else gives the default of 10 s.
static inline unsigned nvrm_proxy_settle_ms(int present, uint32_t seconds)
{
    return (present && seconds >= 1 && seconds <= 120) ? seconds * 1000u : 10000u;
}

// The display table index a display found after boot gets. With a proxy, framebuffer index 0 is the proxy's (it holds
// display nub 0), so the table keeps index 0 as the proxy's slot and the first NVIDIA display lands on index 1, whose
// idle nub hot-plug can match again. Without the slot it landed on index 0, its nub already had a client, nothing
// started, and a monitor plugged into the NVIDIA GPU while the proxy ran stayed dark until a restart.
static inline int nvrm_proxy_first_index(int proxyActive) { return proxyActive ? 1 : 0; }

#endif

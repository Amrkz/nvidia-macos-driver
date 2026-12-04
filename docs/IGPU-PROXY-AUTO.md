# Motherboard output on a desktop: the integrated-GPU proxy in auto mode (`nvfbigpu=2`)

A desktop board with an Intel processor has HDMI or DP ports wired to the integrated GPU. With the monitor on such a port,
the NVIDIA card has no display, NVKMS reports zero displays and the framebuffer would not start. `nvfbigpu=1` (written for
BIOS Hybrid laptops, `kexts/NVRMFB/nvrm_igpu_proxy.h`) starts the framebuffer as a proxy head instead: it describes the
firmware console (the integrated GPU's framebuffer, lit by its GOP) as the only mode, the NVIDIA GPU renders the desktop,
and the accelerator copies each frame into the console's memory, which the integrated GPU keeps scanning out.

`nvfbigpu=2` is the same proxy for a desktop, where the monitor can be on either GPU:

| at start | what happens |
|---|---|
| a display on the NVIDIA card | the normal path; no proxy this boot (`nvfbigpu=2` changes nothing) |
| no NVIDIA display, console on the integrated GPU, no Intel framebuffer driver on it | proxy: the desktop is on the motherboard output |
| no NVIDIA display and the proxy is refused | as without the boot-arg; the log says why (`nvfbigpu=2 but no proxy (reason N ...)`) |

Reasons: 2 no console, 3 not 32 bpp, 4 implausible size, 5 no Intel display device (switched off, for example
`-wegnoigpu` or `disable-gpu`), 6 the console is in the NVIDIA card's BAR (BIOS primary display on the card),
7 an Intel framebuffer driver (Apple's `AppleIntel*Framebuffer`, `IONDRVFramebuffer`, any `IOFramebuffer`) owns the integrated
GPU: it reprograms the display engine and owns the memory the console sat in, so it is not copied into.

After a proxy start:

- **A monitor plugged into the NVIDIA card** gets a framebuffer (display index 1; index 0 is kept as the proxy's slot, so
  hot-plug finds an idle display nub; before, the first display after a proxy start took index 0, whose nub the proxy held,
  and stayed dark until a restart; this applies to `nvfbigpu=1` too). Once that display has a mode, the proxy reports
  itself disconnected and stops handing out the panel's memory, so WindowServer moves the desktop to the card's display.
- **The last display on the card goes away**: after `nvfbigpuback` seconds (default 10, 1 to 120) with none back, the proxy
  is a connected display again. A display that drops its link and comes back inside that time (a DisplayPort monitor
  going to sleep, an input switch) does not move the desktop.
- **An Intel framebuffer driver publishes on the integrated GPU** (its kext is in the system collection and can start after
  this one): the proxy retires for the rest of the boot.

`nvfbigpu=1` keeps its behaviour: no driver check and no hand-over (a laptop panel stays beside an external monitor).

## Limits

- Fixed resolution and rate: the GOP's mode (OpenCore `UEFI > Output > Resolution`), normally 60 Hz.
- No vsync: the copy is a CPU write into write-combined memory, so fast motion can tear. Each frame costs a full copy.
- The integrated GPU's port must have been lit by the firmware at power-on. Nothing in macOS drives the integrated GPU's
  display engine here: no hot-plug on that port, no display sleep, and after system sleep the port stays dark (the
  firmware does not run the GOP on resume).
- A boot that started on the card has no proxy; moving the cable to the motherboard port then needs a restart.

## OpenCore and BIOS

- BIOS: primary display on the integrated GPU (MSI: `Initiate Graphic Adapter = IGD`), `IGD Multi-Monitor` on, the monitor
  on the motherboard port at power-on.
- The integrated GPU must be visible (no `-wegnoigpu`, no `disable-gpu`) but must not get Apple's framebuffer. Coffee Lake
  `3E98`, `3E9B`, `3E92`, `3E91` are native in macOS 15, so without a change Apple's driver attaches; a `device-id` no macOS
  kext lists (for example `903E0000`, UHD 610) keeps it off. A headless `ig-platform-id` (`3E910003`) still loads Apple's
  framebuffer and is refused (reason 7).
- `Kernel > Block` `com.apple.iokit.IONDRVSupport` `Exclude` (section 4 of `HOW-IT-WORKS.md`): with it loaded,
  `IONDRVFramebuffer` takes the integrated GPU's console as a display of its own (reason 7).

Tests: `cc -std=c11 -Wall -Wextra -Ikexts/NVRMFB -o /tmp/t tools/test_igpu_proxy.c && /tmp/t`, `python3 tools/test_igpu_proxy_auto.py`.
Not run on a desktop with a motherboard output yet.

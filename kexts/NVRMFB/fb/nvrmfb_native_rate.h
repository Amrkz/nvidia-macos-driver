/*
 * Copyright (c) 2026 NullMoth Systems.
 * SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0
 */
// Boot argument nvfbnative=1: start at the highest refresh rate the display's validated modes offer on the start raster.
//
// nvfbhz=N needs the number. A display whose EDID-preferred timing is 60 Hz and whose 100-240 Hz modes sit in a DisplayID
// extension (a typical 1080p144 monitor) otherwise starts at 60 Hz, and WindowServer then steps through whatever modes it
// likes (75 Hz, then the saved one) before the rate the user wants. With nvfbnative=1 the start mode is the top of the
// validated list; nvfbhz=N alongside it is a ceiling (the highest validated rate at most N Hz). Off by default. The start
// mode is the same one the existing nvfbhz path picks (nvrmfb_start_rate.h), so a refused mode set falls back the same way:
// applyMode retries NVKMS's validated mode closest to the firmware's timing, then the firmware's own timing.
// Pure functions, no kernel calls: tools/test_native_rate.py compiles this header on a host.
#pragma once

// Nothing a display offers is above this; it only has to be larger than every rate, so "highest" needs no table.
enum { kNvrmNativeCapHz = 1000 };

// The rate ceiling to hand to nvrmfb_start_rate: nvfbhz's value when it was given, the open ceiling when only nvfbnative is
// set, and 0 (the start mode is left alone) when neither is. hzArgOk: nvfbhz was given and is a refresh rate (24 or more).
static inline unsigned nvrmfb_start_cap(int hzArgOk, unsigned hzArg, int nativeArg)
{
    if (hzArgOk) return hzArg;
    return nativeArg ? (unsigned)kNvrmNativeCapHz : 0;
}

// Whether the mode listing marks this mode "default" for WindowServer. Without nvfbnative every mode on the boot raster is
// default, as it always was. With it only the start mode is, so the one mode WindowServer is told to prefer is the one the
// head already runs. startRaster: the mode is unscaled on the boot raster. isStartMode: it is the rate the head runs.
static inline int nvrmfb_default_flag(int startRaster, int isStartMode, int nativeArg)
{
    if (!startRaster) return 0;
    return nativeArg ? isStartMode : 1;
}

// A timing the start-mode pick may choose: on the start raster, progressive, with a real pixel clock and blanking. Interlaced and
// doublescan timings are never a start mode.
static inline int nvrmfb_timing_usable(unsigned hVis, unsigned vVis, unsigned hTot, unsigned vTot, unsigned long long pclk,
                                       int interlaced, int doubleScan, unsigned startW, unsigned startH)
{
    if (hVis != startW || vVis != startH) return 0;
    if (interlaced || doubleScan || !pclk || hTot <= hVis || vTot <= vVis) return 0;
    return 1;
}

// The refresh rate of a timing in whole Hz (rounded), 0 when its totals are empty.
static inline unsigned nvrmfb_timing_hz(unsigned long long pclk, unsigned hTot, unsigned vTot)
{
    const unsigned long long tot = (unsigned long long)hTot * vTot;
    return tot ? (unsigned)((pclk + tot / 2) / tot) : 0;
}

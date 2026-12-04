#!/usr/bin/env python3
"""nvfbnative=1: the display starts at the highest validated refresh rate on the start raster (kexts/NVRMFB/fb/nvrmfb_native_rate.h,
with the nvfbhz rule in nvrmfb_start_rate.h). A typical 1080p144 monitor lists 1080p60 as its preferred timing and the 100-144 Hz
modes after it, so the EDID-preferred start is 60 Hz.

The pick is run on timings read back out of EDID blocks built here: the EDID is encoded (descriptor, standard timings, checksum),
parsed by an independent decoder, and the timings are fed to the same functions the kext calls. Standard-timing entries carry no
totals; they get a reduced-blanking model (the kext sees NVKMS's own timings for them), which only matters for the rate it rounds to.
Arms: the 1080p144 EDID (60 -> 144; nvfbhz=100 -> 100; nvfbhz=144 -> 144; no argument -> 60), a 4K 95 Hz monitor with a 160 Hz mode
(issue #93), an interlaced-only extra rate that must not be picked, a 60 Hz only monitor (unchanged), a start raster the faster modes
are not on (unchanged), the default-flag rule, and the source arms (kext wiring, the old nvfbhz strings kept). CONTROL: the preferred
rate of the 1080p144 EDID is 60, not 144, so the pick is what moves the start.

usage: test_native_rate.py [repo root]"""
import pathlib, subprocess, sys, tempfile

root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else pathlib.Path(__file__).resolve().parents[1])
fails = 0


def check(name, ok, detail=''):
    global fails
    print(('ok   ' if ok else 'FAIL ') + name + (f' ({detail})' if detail else ''))
    fails += 0 if ok else 1


# ---- EDID encoder / decoder -------------------------------------------------------------------------------------------------
def dtd(h, v, htot, vtot, pclk_hz, hso=88, hsw=44, vso=4, vsw=5, interlaced=False):
    b = bytearray(18)
    pc = pclk_hz // 10000
    b[0], b[1] = pc & 0xff, pc >> 8
    hb, vb = htot - h, vtot - v
    b[2], b[3], b[4] = h & 0xff, hb & 0xff, ((h >> 8) << 4) | (hb >> 8)
    b[5], b[6], b[7] = v & 0xff, vb & 0xff, ((v >> 8) << 4) | (vb >> 8)
    b[8], b[9] = hso & 0xff, hsw & 0xff
    b[10] = ((vso & 0xf) << 4) | (vsw & 0xf)
    b[11] = ((hso >> 8) << 6) | ((hsw >> 8) << 4) | ((vso >> 4) << 2) | (vsw >> 4)
    b[17] = (0x80 if interlaced else 0) | 0x1e
    return bytes(b)


def stdtiming(w, ratio, hz):          # ratio 0 16:10, 1 4:3, 2 5:4, 3 16:9
    return bytes([w // 8 - 31, (ratio << 6) | (hz - 60)])


def edid(dtds, std=()):
    e = bytearray(128)
    e[0:8] = bytes([0, 255, 255, 255, 255, 255, 255, 0])
    e[18], e[19] = 1, 4
    e[8], e[9] = 0x1e, 0x6d                       # an invented vendor id
    s = [bytes([1, 1])] * 8
    for i, t in enumerate(std[:8]):
        s[i] = t
    e[38:54] = b''.join(s)
    for i, d in enumerate(dtds[:4]):
        e[54 + 18 * i:72 + 18 * i] = d
    e[127] = (-sum(e[:127])) & 0xff
    assert sum(e) % 256 == 0
    return bytes(e)


def decode(e):
    """-> [(hVisible, vVisible, pclk_hz, hTotal, vTotal, interlaced)] for the detailed descriptors and standard timings."""
    assert sum(e) % 256 == 0 and e[:8] == bytes([0, 255, 255, 255, 255, 255, 255, 0])
    out = []
    for i in range(4):
        d = e[54 + 18 * i:72 + 18 * i]
        pc = (d[0] | d[1] << 8) * 10000
        if not pc:
            continue
        h = d[2] | ((d[4] >> 4) << 8); hb = d[3] | ((d[4] & 15) << 8)
        v = d[5] | ((d[7] >> 4) << 8); vb = d[6] | ((d[7] & 15) << 8)
        out.append((h, v, pc, h + hb, v + vb, bool(d[17] & 0x80)))
    for i in range(8):
        a, b = e[38 + 2 * i], e[39 + 2 * i]
        if (a, b) == (1, 1):
            continue
        w = (a + 31) * 8
        hh = {0: w * 10 // 16, 1: w * 3 // 4, 2: w * 4 // 5, 3: w * 9 // 16}[b >> 6]
        hz = (b & 63) + 60
        ht, vt = w + 160, hh + 31                    # reduced-blanking model
        out.append((w, hh, ht * vt * hz, ht, vt, False))
    return out


# ---- the monitors -----------------------------------------------------------------------------------------------------------
# 1080p144 (the iMac's EK271-class panel): preferred 1080p60, then 144 (2080x1111, 332.76 MHz as in the driver log), 120/100/75 as
# standard timings.
E144 = edid([dtd(1920, 1080, 2200, 1125, 148_500_000), dtd(1920, 1080, 2080, 1111, 332_760_000, hso=48, hsw=32, vso=3, vsw=5)],
            [stdtiming(1920, 3, 120), stdtiming(1920, 3, 100), stdtiming(1920, 3, 75)])
# 4K at 95 Hz preferred with a 160 Hz mode on the same raster (the monitor of issue #93). Those clocks (844 and 1394 MHz) do not fit a
# base-block descriptor (655 MHz at most) -- such a monitor carries them in a DisplayID block -- so this one is given as the timing list
# the kext reads from NVKMS, with an interlaced 4K timing among them that must never be picked.
T4K = [(3840, 2160, 4000 * 2222 * 95, 4000, 2222, False), (3840, 2160, 3920 * 2222 * 160, 3920, 2222, False),
       (3840, 2160, 4000 * 2222 * 150, 4000, 2222, True)]
# 60 Hz only
E60 = edid([dtd(1920, 1080, 2200, 1125, 148_500_000)])
# an interlaced 1080i at a higher field rate next to 1080p60: only the progressive one counts
EINT = edid([dtd(1920, 1080, 2200, 1125, 148_500_000), dtd(1920, 1080, 2640, 1125, 297_000_000, interlaced=True)])


def row(t):
    return '%u %u %u %u %u %u' % (t[0], t[1], t[2], t[3], t[4], int(t[5]))


prog = r'''
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "nvrmfb_start_rate.h"
#include "nvrmfb_native_rate.h"
/* stdin: startW startH preferredHz hzArgOk hzArg nativeArg, then rows "h v pclk htot vtot interlaced" (a row per timing) */
int main(void) {
    unsigned sw, sh, pref, hzok, hz, nat;
    if (scanf("%u %u %u %u %u %u", &sw, &sh, &pref, &hzok, &hz, &nat) != 6) return 2;
    unsigned rates[256] = {0}, n = 0, h, v, ht, vt, il; unsigned long long pc;
    while (n < 256 && scanf("%u %u %llu %u %u %u", &h, &v, &pc, &ht, &vt, &il) == 6)
        rates[n++] = nvrmfb_timing_usable(h, v, ht, vt, pc, il, 0, sw, sh) ? nvrmfb_timing_hz(pc, ht, vt) : 0;
    const unsigned cap = nvrmfb_start_cap(hzok, hz, nat);
    printf("%u\n", cap ? nvrmfb_start_rate(rates, 256, pref, cap) : pref);
    return 0;
}'''
d = pathlib.Path(tempfile.mkdtemp())
(d / 't.c').write_text(prog)
cc = subprocess.run(['clang', '-Wall', '-Werror', '-I', str(root / 'kexts/NVRMFB/fb'), '-o', str(d / 't'), str(d / 't.c')], capture_output=True, text=True)
check('the rule compiles on a host', cc.returncode == 0, cc.stderr.strip()[:300])


def pick(timings, sw, sh, pref, hzok=0, hz=0, nat=0):
    inp = '%u %u %u %u %u %u\n' % (sw, sh, pref, hzok, hz, nat) + '\n'.join(row(t) for t in timings) + '\n'
    r = subprocess.run([str(d / 't')], input=inp, capture_output=True, text=True)
    return int(r.stdout.split()[0])


if cc.returncode == 0:
    t144 = decode(E144)
    check('the 1080p144 EDID decodes to 60, 144 and the three standard timings',
          sorted({round(t[2] / (t[3] * t[4])) for t in t144}) == [60, 75, 100, 120, 144],
          str(sorted({round(t[2] / (t[3] * t[4])) for t in t144})))
    check('the 144 Hz descriptor decodes to the driver log\'s timing (2080x1111 at 332.76 MHz)',
          (1920, 1080, 332_760_000, 2080, 1111, False) in t144)
    # CONTROL: the EDID-preferred start is the first descriptor's rate, 60 Hz
    pref = round(t144[0][2] / (t144[0][3] * t144[0][4]))
    check('control: the EDID-preferred rate of the 1080p144 EDID is 60, not 144', pref == 60, str(pref))
    check('no argument: unchanged (60)', pick(t144, 1920, 1080, 60) == 60)
    check('nvfbnative=1: starts at 144', pick(t144, 1920, 1080, 60, nat=1) == 144)
    check('nvfbhz=144: starts at 144', pick(t144, 1920, 1080, 60, 1, 144) == 144)
    check('nvfbnative=1 with nvfbhz=100 as a ceiling: 100', pick(t144, 1920, 1080, 60, 1, 100, 1) == 100)
    check('nvfbnative=1 with nvfbhz=90 as a ceiling: 75', pick(t144, 1920, 1080, 60, 1, 90, 1) == 75)
    check('nvfbhz alone below 24 is not a rate and not a ceiling: nvfbnative still wins', pick(t144, 1920, 1080, 60, 0, 10, 1) == 144)
    check('an nvfbhz ceiling lower than every other rate keeps the preferred 60', pick(t144, 1920, 1080, 60, 1, 30, 1) == 60)
    check('a mode at a different raster is never picked (start raster 1280x720: nothing qualifies)',
          pick(t144, 1280, 720, 60, nat=1) == 60)
    t4k = T4K
    pref4k = round(t4k[0][2] / (t4k[0][3] * t4k[0][4]))
    check('the issue-93 monitor prefers 4K at 95 Hz', pref4k == 95, str(pref4k))
    check('nvfbnative=1 starts the 95 Hz 4K monitor at 160', pick(t4k, 3840, 2160, 95, nat=1) == 160)
    check('the interlaced 4K timing (150 Hz) is never a start mode: with a 155 Hz ceiling the pick is the progressive 95', pick(t4k, 3840, 2160, 95, 1, 155, 1) == 95)
    tint = decode(EINT)
    check('an interlaced timing is not picked: 1080p60 + 1080i keeps 60', pick(tint, 1920, 1080, 60, nat=1) == 60)
    t60 = decode(E60)
    check('a 60 Hz only monitor stays at 60 with nvfbnative=1', pick(t60, 1920, 1080, 60, nat=1) == 60)
    check('no timings at all keeps the preferred rate', pick([], 1920, 1080, 60, nat=1) == 60)

    flags = r'''
#include <stdio.h>
#include "nvrmfb_native_rate.h"
int main(void) {
    printf("%d %d %d %d %d %d\n",
        nvrmfb_default_flag(1, 0, 0),   /* no argument: every rate on the boot raster is default */
        nvrmfb_default_flag(1, 1, 0),
        nvrmfb_default_flag(1, 0, 1),   /* nvfbnative: only the start rate */
        nvrmfb_default_flag(1, 1, 1),
        nvrmfb_default_flag(0, 1, 1),   /* never off the boot raster */
        nvrmfb_default_flag(0, 0, 0));
    return 0;
}'''
    (d / 'f.c').write_text(flags)
    c2 = subprocess.run(['clang', '-Wall', '-Werror', '-I', str(root / 'kexts/NVRMFB/fb'), '-o', str(d / 'f'), str(d / 'f.c')], capture_output=True, text=True)
    check('the flag rule compiles', c2.returncode == 0, c2.stderr[:200])
    if c2.returncode == 0:
        o = subprocess.run([str(d / 'f')], capture_output=True, text=True).stdout.split()
        check('default flag: unchanged without the argument (every rate), only the start rate with it, never off the raster',
              o == ['1', '1', '0', '1', '0', '0'], ' '.join(o))

# ---- source arms ------------------------------------------------------------------------------------------------------------
src = (root / 'kexts/NVRMFB/fb/nvrm-fb.cpp').read_text()
check('the kext includes the header', '#include "nvrmfb_native_rate.h"' in src)
check('nvfbnative is read at the same place as nvfbhz, after the boot pair',
      src.index('PE_parse_boot_argn("nvfbnative"') > src.index('boot pair: display 0x%x keeps the firmware') and
      src.index('PE_parse_boot_argn("nvfbnative"') > src.index('PE_parse_boot_argn("nvfbhz"') - 200)
check('the cap and the usable-timing rule are the header\'s', 'nvrmfb_start_cap(hzArg, wantHz, fNativeArg)' in src and 'nvrmfb_timing_usable(' in src)
check('the old nvfbhz strings are kept (test_start_rate.py)', 'nvrmfb_start_rate(rates, 256, prefHz, wantHz)' in src and
      'PE_parse_boot_argn("nvfbhz", &wantHz, sizeof wantHz) && wantHz >= 24' in src)
check('the firmware timing is saved before the pick replaces it, on the boot pair only',
      'fFwMode = fMode; fHaveFwMode = true;' in src and src.index('fFwMode = fMode; fHaveFwMode = true;') < src.index('fMode = cand[i]; fStartPicked = true;'))
check('applyMode reports the rate it really runs when the pick is refused (validated fallback and flip fallback)',
      'if (fStartPicked) { fBootMode = fMode;' in src and 'if (fStartPicked && fHaveFwMode) { fMode = fFwMode; fBootMode = fMode; }' in src)
check('the default flag goes through the rule', 'nvrmfb_default_flag(1, dtIsBootRaster(d), fNativeArg)' in src)
sys.exit(1 if fails else 0)

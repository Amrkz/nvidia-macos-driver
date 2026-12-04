// test_igpu_proxy.c: the decision that makes the NVIDIA framebuffer a proxy head for an integrated-GPU panel.
//
//   cc -std=c11 -Wall -Wextra -I../kexts/NVRMFB -o /tmp/test_igpu_proxy test_igpu_proxy.c && /tmp/test_igpu_proxy
//
// Negative controls that must FIRE: a decision that ignored the boot-arg, the bus check or the BAR overlap fails here.

#include "nvrm_igpu_proxy.h"
#include <stdio.h>

static int g_fail;
#define CHECK(cond, msg) do { if (!(cond)) { printf("  FAIL: %s\n", msg); g_fail++; } } while (0)

int main(void)
{
    const struct nvrm_proxy_console good = { 0x7c000000ull, 2560, 1600, 2560 * 4, 32 };
    const struct nvrm_proxy_range bars[2] = { { 0x90000000ull, 0x1000000ull }, { 0x4000000000ull, 0x400000000ull } };

    CHECK(nvrm_proxy_decide(1, &good, 1, bars, 2) == NVRM_PROXY_OK, "a 32-bit console outside the NVIDIA BARs with an Intel display device is a proxy target");
    CHECK(nvrm_proxy_decide(0, &good, 1, bars, 2) == NVRM_PROXY_OFF, "without nvfbigpu=1 nothing changes");
    CHECK(nvrm_proxy_decide(1, 0, 1, bars, 2) == NVRM_PROXY_NO_CONSOLE, "no console record means no proxy");

    struct nvrm_proxy_console c = good; c.base = 0;
    CHECK(nvrm_proxy_decide(1, &c, 1, bars, 2) == NVRM_PROXY_NO_CONSOLE, "a zero base address means no proxy");
    c = good; c.depth = 16;
    CHECK(nvrm_proxy_decide(1, &c, 1, bars, 2) == NVRM_PROXY_BAD_FORMAT, "a 16-bit console is not copied into");
    c = good; c.pitch = 2560 * 4 - 4;
    CHECK(nvrm_proxy_decide(1, &c, 1, bars, 2) == NVRM_PROXY_BAD_FORMAT, "a pitch smaller than a row is refused");
    c = good; c.width = 70000; c.pitch = 70000 * 4;
    CHECK(nvrm_proxy_decide(1, &c, 1, bars, 2) == NVRM_PROXY_TOO_LARGE, "a corrupt width is refused before any mapping");
    CHECK(nvrm_proxy_decide(1, &good, 0, bars, 2) == NVRM_PROXY_NO_IGPU, "no Intel display device means there is no panel to stand in for");

    c = good; c.base = 0x90000000ull;
    CHECK(nvrm_proxy_decide(1, &c, 1, bars, 2) == NVRM_PROXY_OWN_CONSOLE, "a console inside the NVIDIA GPU's BAR is its own console");
    c = good; c.base = 0x8fffe000ull; c.pitch = 0x1000; c.width = 1000; c.height = 2;   // ends at the BAR base
    CHECK(nvrm_proxy_decide(1, &c, 1, bars, 2) == NVRM_PROXY_OK, "a console that ends exactly below the BAR is still a proxy target");
    c.height = 8;   // 0x8fffe000 + 0x8000 crosses 0x90000000
    CHECK(nvrm_proxy_decide(1, &c, 1, bars, 2) == NVRM_PROXY_OWN_CONSOLE, "a console that runs into the BAR is refused");

    // nvfbigpu=2 (auto): the boot-arg's values
    CHECK(nvrm_proxy_mode_of(0, 0) == NVRM_PROXY_MODE_OFF && nvrm_proxy_mode_of(1, 0) == NVRM_PROXY_MODE_OFF, "absent or 0 is off");
    CHECK(nvrm_proxy_mode_of(1, 1) == NVRM_PROXY_MODE_ALWAYS && nvrm_proxy_mode_of(1, 7) == NVRM_PROXY_MODE_ALWAYS, "1 (and any other value, as before) is always");
    CHECK(nvrm_proxy_mode_of(1, 2) == NVRM_PROXY_MODE_AUTO, "2 is auto");

    // auto refuses an integrated GPU an Intel framebuffer driver owns; 1 keeps its old answer
    CHECK(nvrm_proxy_decide_mode(NVRM_PROXY_MODE_AUTO, &good, 1, 0, bars, 2) == NVRM_PROXY_OK, "auto, no Intel driver: proxy");
    CHECK(nvrm_proxy_decide_mode(NVRM_PROXY_MODE_AUTO, &good, 1, 1, bars, 2) == NVRM_PROXY_IGPU_DRIVEN, "auto refuses a driven integrated GPU");
    CHECK(nvrm_proxy_decide_mode(NVRM_PROXY_MODE_ALWAYS, &good, 1, 1, bars, 2) == NVRM_PROXY_OK, "1 does not look at the Intel driver (unchanged)");
    CHECK(nvrm_proxy_decide_mode(NVRM_PROXY_MODE_AUTO, &good, 0, 0, bars, 2) == NVRM_PROXY_NO_IGPU, "auto: the integrated GPU switched off (-wegnoigpu) is reason 5");
    c = good; c.base = 0x90000000ull;
    CHECK(nvrm_proxy_decide_mode(NVRM_PROXY_MODE_AUTO, &c, 1, 0, bars, 2) == NVRM_PROXY_OWN_CONSOLE, "auto: BIOS primary display on the RTX is reason 6");
    CHECK(nvrm_proxy_decide_mode(NVRM_PROXY_MODE_OFF, &good, 1, 0, bars, 2) == NVRM_PROXY_OFF, "off stays off");
    CHECK(nvrm_proxy_decide(1, &good, 1, bars, 2) == nvrm_proxy_decide_mode(NVRM_PROXY_MODE_ALWAYS, &good, 1, 1, bars, 2), "the old entry point is mode 1");

    // the display slot: with a proxy the first NVIDIA display gets index 1
    CHECK(nvrm_proxy_first_index(1) == 1 && nvrm_proxy_first_index(0) == 0, "proxy keeps index 0");

    // the settle delay
    CHECK(nvrm_proxy_settle_ms(0, 0) == 10000 && nvrm_proxy_settle_ms(1, 0) == 10000 && nvrm_proxy_settle_ms(1, 121) == 10000, "default 10 s");
    CHECK(nvrm_proxy_settle_ms(1, 1) == 1000 && nvrm_proxy_settle_ms(1, 120) == 120000, "1..120 s taken");

    // the handover state machine
    {
        enum nvrm_proxy_state s = NVRM_PXS_SHOWN;
        // auto: cable moved from the motherboard HDMI to the RTX while running
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_AUTO, &s, NVRM_PXE_RTX_LIT, 0) == NVRM_PXA_NONE && s == NVRM_PXS_SHOWN, "a lit event with nothing lit changes nothing");
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_AUTO, &s, NVRM_PXE_RTX_LIT, 1) == NVRM_PXA_HIDE && s == NVRM_PXS_STANDBY, "a display on the RTX takes the desktop");
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_AUTO, &s, NVRM_PXE_RTX_LIT, 1) == NVRM_PXA_NONE && s == NVRM_PXS_STANDBY, "a second lit event is idempotent");
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_AUTO, &s, NVRM_PXE_SETTLED, 1) == NVRM_PXA_NONE && s == NVRM_PXS_STANDBY, "a stray settle with a display lit does nothing");
        // one of two RTX displays goes: nothing
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_AUTO, &s, NVRM_PXE_RTX_GONE, 1) == NVRM_PXA_NONE && s == NVRM_PXS_STANDBY, "one display left: the proxy stays hidden");
        // the last one goes: wait, then the desktop comes back
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_AUTO, &s, NVRM_PXE_RTX_GONE, 0) == NVRM_PXA_ARM && s == NVRM_PXS_STANDBY, "the last display gone arms the settle delay, no move yet");
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_AUTO, &s, NVRM_PXE_SETTLED, 0) == NVRM_PXA_SHOW && s == NVRM_PXS_SHOWN, "still nothing after the delay: back to the panel");
        // monitor sleep: the link drops and comes back inside the delay
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_AUTO, &s, NVRM_PXE_RTX_LIT, 1) == NVRM_PXA_HIDE, "re-plug hands over again");
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_AUTO, &s, NVRM_PXE_RTX_GONE, 0) == NVRM_PXA_ARM, "link drop arms");
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_AUTO, &s, NVRM_PXE_RTX_LIT, 1) == NVRM_PXA_NONE && s == NVRM_PXS_STANDBY, "the link is back inside the delay: no move");
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_AUTO, &s, NVRM_PXE_SETTLED, 1) == NVRM_PXA_NONE && s == NVRM_PXS_STANDBY, "the delay runs out with the display back: no move (no window shuffle)");
        // an Intel framebuffer driver shows up: retire for good, from either state
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_AUTO, &s, NVRM_PXE_IGPU_DRIVER, 1) == NVRM_PXA_RETIRE && s == NVRM_PXS_RETIRED, "Intel driver in standby: retire");
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_AUTO, &s, NVRM_PXE_SETTLED, 0) == NVRM_PXA_NONE && s == NVRM_PXS_RETIRED, "retired never shows again");
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_AUTO, &s, NVRM_PXE_RTX_GONE, 0) == NVRM_PXA_NONE && s == NVRM_PXS_RETIRED, "retired ignores displays");
        s = NVRM_PXS_SHOWN;
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_AUTO, &s, NVRM_PXE_IGPU_DRIVER, 0) == NVRM_PXA_RETIRE && s == NVRM_PXS_RETIRED, "Intel driver while shown: retire");
        // no proxy this boot, or mode 1: nothing ever moves
        s = NVRM_PXS_NONE;
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_AUTO, &s, NVRM_PXE_RTX_LIT, 1) == NVRM_PXA_NONE && s == NVRM_PXS_NONE, "no proxy: nothing");
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_AUTO, &s, NVRM_PXE_SETTLED, 0) == NVRM_PXA_NONE && s == NVRM_PXS_NONE, "no proxy: settle does nothing");
        s = NVRM_PXS_SHOWN;
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_ALWAYS, &s, NVRM_PXE_RTX_LIT, 1) == NVRM_PXA_NONE && s == NVRM_PXS_SHOWN, "mode 1: the laptop panel stays beside an external monitor");
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_ALWAYS, &s, NVRM_PXE_IGPU_DRIVER, 0) == NVRM_PXA_NONE && s == NVRM_PXS_SHOWN, "mode 1: unchanged by an Intel driver");
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_AUTO, 0, NVRM_PXE_RTX_LIT, 1) == NVRM_PXA_NONE, "no state pointer is refused");
    }

    // Negative control: a machine that hid on the first gone event (no settle) would move the desktop on a monitor nap
    {
        enum nvrm_proxy_state s = NVRM_PXS_STANDBY;
        CHECK(nvrm_proxy_next(NVRM_PROXY_MODE_AUTO, &s, NVRM_PXE_RTX_GONE, 0) != NVRM_PXA_SHOW, "a gone event never shows the proxy by itself");
    }

    printf(g_fail ? "FAILED %d\n" : "ok\n", g_fail);
    return g_fail != 0;
}

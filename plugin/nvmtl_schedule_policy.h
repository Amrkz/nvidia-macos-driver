/* nvmtl_schedule_policy.h - how much of a command buffer's surface writes are published before it reports "scheduled".
   Modes: 3 two-plane surfaces written through private images, 2 every private image, 1 every surface write, 0 none.
   Pure, so tools/test_schedule_policy.c proves it on the host. */
#ifndef NVMTL_SCHEDULE_POLICY_H
#define NVMTL_SCHEDULE_POLICY_H
#include <string.h>

/* The Chromium family hands layers to another process from its scheduled callbacks, and that process has no queue
   dependency on ours, so these processes publish every surface write first. */
static inline int nvmtl_schedule_is_chromium_family(const char *process)
{
    if (!process) return 0;
    return strstr(process, "Google Chrome") || strstr(process, "Chromium") || strstr(process, "Microsoft Edge");
}
/* `setting` is NVMTL_SCHEDULE_AFTER_SURFACE_WRITES (may be NULL). Only a single digit 0..3 is an override; anything else
   is ignored rather than turned into a mode number that no code path knows. */
/* WebKit's GPU process (com.apple.WebKit.GPU; Safari and every WKWebView app) draws a WebGL frame into an IOSurface, waits
   until the work is scheduled, and hands the surface to the compositor: the same hand-off with no queue dependency. With
   shared family VRAM WindowServer then sampled a frame the GPU was still drawing (a band of the page background across
   the canvas on frames that took longer than the reader's 10 ms busy wait). */
static inline int nvmtl_schedule_is_webkit(const char *process)
{
    return process && strstr(process, "com.apple.WebKit") != NULL;
}
static inline int nvmtl_schedule_after_mode(const char *setting, const char *process)
{
    if (setting && setting[0] >= '0' && setting[0] <= '3' && !setting[1]) return setting[0] - '0';
    return nvmtl_schedule_is_chromium_family(process) || nvmtl_schedule_is_webkit(process) ? 1 : 3;
}
/* WebKit does not wait on the command buffer that draws the frame: ANGLE flushes that one, then WebKit waits until a
   later, empty one on the same queue is scheduled, and hands the surface over. Apple's queue is serial, so that wait
   covers the frame; ours reported the later buffer scheduled while the frame was still being drawn. In WebKit's
   processes a wait for "scheduled" therefore also waits for the earlier publish-first buffers of its queue. */
static inline int nvmtl_schedule_wait_follows_queue(int mode, const char *process)
{
    return mode == 1 && nvmtl_schedule_is_webkit(process);
}
#endif

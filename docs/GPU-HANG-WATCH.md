# GPU hang watch (`nvrmhang`, experimental, off by default)

Without the boot-arg nothing below runs and the driver behaves as before.

| boot-arg | what it does |
|---|---|
| `nvrmhang=1` | Watch and log. The RM's once-a-second checks run (GSP heartbeat, "is the GPU still on the bus", watchdog), as they do on Linux. Every verdict goes to the log (`NVRM-xnu: hang watch:`) and to the `nvrm-hang` registry property. Nothing else changes. |
| `nvrmhang=2` | As 1. A GPU the RM has given up on (it asks for a reset) or that left the bus is marked lost, so no part of the driver waits on it again. The screen keeps its last frame and macOS keeps running: SSH works and a restart is clean. |
| `nvrmhang=3` | As 2, but the driver first tries one in-place GPU restart per boot (the system-sleep path without sleeping). **Not validated on hardware.** With `nvrtd3=1` it acts as level 2. |
| `-nvrmhangnorc` | With any level: leave the RM's once-a-second checks off and watch with the driver's own signals only. |

A stall is 10 s with no finished composite while at least 20 gave up. An idle desktop is never a stall. One Xid from
an app's own channel (13, 31, 43, 109 ...) is the RM's normal channel recovery and is never acted on.

Read it from a shell, also over SSH while the screen is frozen:

```bash
sysctl debug.nvrm_hang debug.nvrm_hang_xid    # 0 ok, 1 suspect, 2 stalled, 3 fatal, 4 lost, 5 given up
ioreg -l -w0 | grep -E '"nvrm-hang"|"nvrm-pm"'
log show --last boot --predicate 'eventMessage CONTAINS "hang watch" OR eventMessage CONTAINS "hang restart" OR eventMessage CONTAINS "Xid"'
```

Testing the plumbing on a healthy GPU (root, only with `nvrmhang`): `sudo sysctl debug.nvrm_hang_inject=N` feeds the
policy a made-up stall (1), fatal Xid 120 (2) or two dead bus reads (3). It touches no register, but what the policy then
does is real: at level 2, 2 or 3 marks the GPU lost until the next restart; at level 3, 1 or 2 restarts the GPU.

To try the RM's own checks without letting them mark the GPU for reset, add `nvregdwords=RmGspStallDetection=0`
for that boot (the RM then logs a dead GSP heartbeat as an Xid and does nothing else).

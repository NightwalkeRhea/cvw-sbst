# zbb/example

**Target:** the Zbb unit of the bit manipulation unit (`\bitmanipalu.balu .\zbb.ZBB `). **Runs on:** configurations that provide `zbb`; the task is on `b`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: counts (clz, ctz, cpop), byte operations (orc.b, rev8), extensions (sext.b, sext.h, zext.h), minimum and maximum.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `b` | 222 | `faults/zbb.sff`, 2828 prime faults (4946 in all) | 42.75 %, alone (`TESTS=zbb/example`, whole program 1202 cycles) |

Numbers measured on the reference netlist of `b`; the baselines of the task are in its issue.

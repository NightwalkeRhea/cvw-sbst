# zbbzbc/example

**Target:** the Zbb and Zbc units of the bit manipulation unit (`\bitmanipalu.balu .\zbb.ZBB `, `\bitmanipalu.balu .\zbc.ZBC `). **Runs on:** configurations that provide `zbb` and `zbc`; the task is on `b`.

The example of the task, not a test: every function of the two units used once,
with fixed operands and no loop. It shows how a routine reaches them: counts (clz, ctz, cpop), byte operations (orc.b, rev8), extensions (sext.b, sext.h, zext.h), minimum and maximum (Zbb); carry-less multiplication clmul, clmulh, clmulr (Zbc).
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `b` | 276 | `faults/zbbzbc.sff`, 8450 prime faults (14747 in all) | 29.14 %, alone (`TESTS=zbbzbc/example`, whole program 1256 cycles) |

Numbers measured on the reference netlist of `b`; the baselines of the task are in its issue.

# mul/example

**Target:** the multiplier (`\mdu.mdu .mul`). **Runs on:** configurations that provide `m`; the task is on `m`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: the 32x32 multiplier of the M extension, with its partial-product registers: mul, mulh, mulhsu, mulhu.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `m` | 99 | `faults/mul.sff`, 23801 prime faults (40438 in all) | 34.97 %, alone (`TESTS=mul/example`, whole program 1082 cycles) |

Numbers measured on the reference netlist of `m`; the baselines of the task are in its issue.

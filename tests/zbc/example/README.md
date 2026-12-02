# zbc/example

**Target:** the Zbc unit of the bit manipulation unit (`\bitmanipalu.balu .\zbc.ZBC `). **Runs on:** configurations that provide `zbc`; the task is on `b`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: carry-less multiplication: clmul, clmulh, clmulr.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `b` | 87 | `faults/zbc.sff`, 5622 prime faults (9801 in all) | 22.29 %, alone (`TESTS=zbc/example`, whole program 1067 cycles) |

Numbers measured on the reference netlist of `b`; the baselines of the task are in its issue.

# fetch/example

**Target:** the instruction fetch unit (`ifu`). **Runs on:** every configuration; the task is on `base`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: PC register and next-PC logic (PC + 4, branch and jump targets), the instruction registers of the pipeline and the bus interface for fetches.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `base` | 151 | `faults/fetch.sff`, 5694 prime faults (10872 in all) | 44.46 %, alone (`TESTS=fetch/example`, whole program 1134 cycles) |

Numbers measured on the reference netlist of `base`; the baselines of the task are in its issue.

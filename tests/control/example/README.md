# control/example

**Target:** the controller and comparator (`ieu.c`, `ieu.dp.comp`). **Runs on:** every configuration; the task is on `base`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: the controller decodes every instruction and drives the pipeline of the integer unit; the comparator computes equal and less than (signed, unsigned) for branches and slt.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `base` | 243 | `faults/control.sff`, 2396 prime faults (4791 in all) | 65.86 %, alone (`TESTS=control/example`, whole program 1226 cycles) |

Numbers measured on the reference netlist of `base`; the baselines of the task are in its issue.

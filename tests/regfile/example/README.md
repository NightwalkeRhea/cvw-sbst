# regfile/example

**Target:** the integer register file (`ieu.dp.regf`). **Runs on:** every configuration; the task is on `base`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: 31 registers of 32 bits built from latches, each row with its clock gate; one write port, two read ports; x0 reads 0.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `base` | 119 | `faults/regfile.sff`, 15444 prime faults (22996 in all) | 52.60 %, alone (`TESTS=regfile/example`, whole program 1102 cycles) |

Numbers measured on the reference netlist of `base`; the baselines of the task are in its issue.

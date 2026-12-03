# pmpi/example

**Target:** the PMP checker of instruction fetch (`ifu.\immu.immu .\pmp.pmpchecker `). **Runs on:** the configurations with PMP (`REQUIRES` in `test.mk`); the task is on `pmp`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: code run in user mode from regions protected in the three address-matching modes (NAPOT, NA4, TOR), with and without X: instruction access faults handled by a handler of the test in front of the one of the kit.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `pmp` | 866 | `faults/pmpi.sff`, 21089 prime faults (46670 in all) | 4.43 %, alone (`TESTS=pmpi/example`, whole program 1849 cycles) |

Numbers measured on the reference netlist of `pmp`; the baselines of the task are in its issue.

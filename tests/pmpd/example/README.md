# pmpd/example

**Target:** the PMP checker of loads and stores (`lsu.\dmmu.dmmu .\pmp.pmpchecker `). **Runs on:** the configurations with PMP (`REQUIRES` in `test.mk`); the task is on `pmp`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: loads and stores of user mode inside, at the edges and outside of regions protected in the three address-matching modes, the access faults, then machine mode with and without `mstatus.MPRV`.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `pmp` | 1338 | `faults/pmpd.sff`, 21610 prime faults (48911 in all) | 4.62 %, alone (`TESTS=pmpd/example`, whole program 2321 cycles) |

Numbers measured on the reference netlist of `pmp`; the baselines of the task are in its issue.

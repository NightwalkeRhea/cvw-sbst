# pmpregs/example

**Target:** the PMP registers (`pmpaddr0`-`15` and `pmpcfg0`-`3` in `\priv.priv .csr.csrm `). **Runs on:** the configurations with PMP (`REQUIRES` in `test.mk`); the task is on `pmp`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: each PMP CSR saved, written with its own value, read back and restored.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `pmp` | 1139 | `faults/pmpregs.sff`, 8196 prime faults (14248 in all) | 63.48 %, alone (`TESTS=pmpregs/example`, whole program 2122 cycles) |

Numbers measured on the reference netlist of `pmp`; the baselines of the task are in its issue.

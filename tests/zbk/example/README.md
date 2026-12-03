# zbk/example

**Target:** the bitmanip unit of the ALU and its decoder (`ieu.dp.alu.\bitmanipalu.balu `, `ieu.c.\bitmanipi.bmuctrl `). **Runs on:** the configurations with Zbkb and Zbkx (`REQUIRES` in `test.mk`); the task is on `zbk`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: each Zbkb and Zbkx instruction once (pack, packh, brev8, rev8, zip, unzip, xperm4, xperm8, ror, rol, rori, andn, orn, xnor).
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `zbk` | 261 | `faults/zbk.sff`, 4056 prime faults (7381 in all) | 42.22 %, alone (`TESTS=zbk/example`, whole program 1244 cycles) |

Numbers measured on the reference netlist of `zbk`; the baselines of the task are in its issue.

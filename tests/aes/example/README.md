# aes/example

**Target:** the AES unit (`\bitmanipalu.balu .\zknde.genblk1.ZKN32 `). **Runs on:** configurations that provide `zknd` and `zkne`; the task is on `crypto`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: aes32esi, aes32esmi, aes32dsi, aes32dsmi: one S-box lookup (forward or inverse), optionally MixColumns, on byte bs of rs2.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `crypto` | 105 | `faults/aes.sff`, 6095 prime faults (12360 in all) | 29.76 %, alone (`TESTS=aes/example`, whole program 1088 cycles) |

Numbers measured on the reference netlist of `crypto`; the baselines of the task are in its issue.

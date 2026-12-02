# div/example

**Target:** the divider (`\mdu.mdu .\div.div `). **Runs on:** configurations that provide `m`; the task is on `m`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: the iterative divider of the M extension, 2 bits of the quotient per cycle: div, divu, rem, remu.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `m` | 167 | `faults/div.sff`, 7044 prime faults (13394 in all) | 45.68 %, alone (`TESTS=div/example`, whole program 1150 cycles) |

Numbers measured on the reference netlist of `m`; the baselines of the task are in its issue.

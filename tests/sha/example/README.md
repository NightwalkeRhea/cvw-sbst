# sha/example

**Target:** the SHA-2 unit (`\bitmanipalu.balu .\zknh.genblk1.ZKNH32 `). **Runs on:** configurations that provide `zknh`; the task is on `crypto`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: the sigma and sum functions of SHA-256 and SHA-512 (on register pairs).
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `crypto` | 195 | `faults/sha.sff`, 2966 prime faults (5376 in all) | 68.54 %, alone (`TESTS=sha/example`, whole program 1178 cycles) |

Numbers measured on the reference netlist of `crypto`; the baselines of the task are in its issue.

# zkn/example

**Target:** the AES and SHA-2 units (`\bitmanipalu.balu .\zknde.genblk1.ZKN32 `, `\bitmanipalu.balu .\zknh.genblk1.ZKNH32 `). **Runs on:** configurations that provide `zknd`, `zkne` and `zknh`; the task is on `crypto`.

The example of the task, not a test: every function of the two units used once,
with fixed operands and no loop. It shows how a routine reaches them: aes32esi, aes32esmi, aes32dsi, aes32dsmi: one S-box lookup (forward or inverse), optionally MixColumns, on byte bs of rs2; the sigma and sum functions of SHA-256 and SHA-512 (the latter on register pairs).
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `crypto` | 267 | `faults/zkn.sff`, 9061 prime faults (17736 in all) | 42.46 %, alone (`TESTS=zkn/example`, whole program 1250 cycles) |

Numbers measured on the reference netlist of `crypto`; the baselines of the task are in its issue.

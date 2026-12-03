# ptw/example

**Target:** the page table walker and the supervisor CSRs (`lsu.\hptw.hptw `, `\priv.priv .csr.\csrs.csrs `). **Runs on:** the configurations with Sv32 and supervisor mode (`REQUIRES` in `test.mk`); the task is on `sv`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: the supervisor CSRs written and read back, then walks of every shape: two levels, a megapage, and the walks that end in a page fault (misaligned megapage, W without R, invalid entry, pointer in the last level, store with D = 0).
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `sv` | 1402 | `faults/ptw.sff`, 5841 prime faults (10475 in all) | 55.59 %, alone (`TESTS=ptw/example`, whole program 2385 cycles) |

Numbers measured on the reference netlist of `sv`; the baselines of the task are in its issue.

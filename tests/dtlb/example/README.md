# dtlb/example

**Target:** the data TLB of Sv32 (`lsu.\dmmu.dmmu .\tlb.tlb `). **Runs on:** the configurations with Sv32 and supervisor mode (`REQUIRES` in `test.mk`); the task is on `sv`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: loads and stores of supervisor mode through pages with every kind of permission: misses, hits, more pages than the 8 entries, the page faults of the permission checks, `sfence.vma`, `mstatus.SUM` and `MXR`, a second ASID with a global entry.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `sv` | 1629 | `faults/dtlb.sff`, 10531 prime faults (19532 in all) | 39.02 %, alone (`TESTS=dtlb/example`, whole program 2612 cycles) |

Numbers measured on the reference netlist of `sv`; the baselines of the task are in its issue.

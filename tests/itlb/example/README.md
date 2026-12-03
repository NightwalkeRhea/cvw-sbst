# itlb/example

**Target:** the instruction TLB of Sv32 (`ifu.\immu.immu .\tlb.tlb `). **Runs on:** the configurations with Sv32 and supervisor mode (`REQUIRES` in `test.mk`); the task is on `sv`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: instruction fetch of supervisor and user mode through pages with every kind of permission: misses, hits, more pages than the 8 entries, the instruction page faults (with a handler of the test in front of the one of the kit), `sfence.vma`.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `sv` | 1318 | `faults/itlb.sff`, 9964 prime faults (18423 in all) | 43.21 %, alone (`TESTS=itlb/example`, whole program 2301 cycles) |

Numbers measured on the reference netlist of `sv`; the baselines of the task are in its issue.

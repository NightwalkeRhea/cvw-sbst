# amo/example

**Target:** the atomic unit of the LSU (`lsu.\atomic.atomic `). **Runs on:** the configurations with A (Zaamo, Zalrsc) (`REQUIRES` in `test.mk`); the task is on `a`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: each AMO on a known word (old value and word after), `lr.w` and `sc.w`, and an `sc.w` with no reservation.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `a` | 410 | `faults/amo.sff`, 3188 prime faults (5968 in all) | 45.97 %, alone (`TESTS=amo/example`, whole program 1393 cycles) |

Numbers measured on the reference netlist of `a`; the baselines of the task are in its issue.

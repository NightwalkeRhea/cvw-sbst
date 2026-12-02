# zbazbs/example

**Target:** the bit manipulation unit, outside Zbb and Zbc (`\bitmanipalu.balu ` without `\zbb.ZBB ` and `\zbc.ZBC `). **Runs on:** configurations that provide `zba` and `zbs`; the task is on `b`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: sh1add, sh2add, sh3add (Zba); bset, bclr, binv, bext and their immediate forms (Zbs); the bit reversal and the result selection of the unit.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `b` | 210 | `faults/zbazbs.sff`, 2019 prime faults (3554 in all) | 52.11 %, alone (`TESTS=zbazbs/example`, whole program 1190 cycles) |

Numbers measured on the reference netlist of `b`; the baselines of the task are in its issue.

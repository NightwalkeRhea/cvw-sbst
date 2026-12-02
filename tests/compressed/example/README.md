# compressed/example

**Target:** the decompressor and spill logic (`ifu.\decomp.decomp `, `ifu.\Spill.*`). **Runs on:** configurations that provide `zca` and `zcb`; the task is on `c`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: the decompressor expands 16-bit instructions (Zca, Zcb) into their 32-bit form; the spill logic fetches 32-bit instructions that cross a word in two halves.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `c` | 401 | `faults/compressed.sff`, 2715 prime faults (4646 in all) | 66.08 %, alone (`TESTS=compressed/example`, whole program 1609 cycles) |

Numbers measured on the reference netlist of `c`; the baselines of the task are in its issue.

# loadstore/example

**Target:** the load/store unit and bus unit (`lsu`, `\ebu.ebu `). **Runs on:** every configuration; the task is on `base`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: subword selection and extension of loads, byte masks of stores, the bus interface of data accesses, and the arbiter between fetches and data accesses.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `base` | 148 | `faults/loadstore.sff`, 3944 prime faults (8109 in all) | 67.42 %, alone (`TESTS=loadstore/example`, whole program 1131 cycles) |

Numbers measured on the reference netlist of `base`; the baselines of the task are in its issue.

# alu/shifter

**Target:** the shifter of the ALU (`ieu.dp.alu`). **Runs on:** every configuration.

A model test, not a task: the data-driven loop of the lab, with its 16 random
(value, amount) pairs. For each pair the routine computes SLL, SRL and SRA and
compacts the three results into the signature.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `base` | 1140 | `faults/alu.sff`, 4222 faults | 94.41 %, together with `alu/adder` |
| `m`, `b`, `crypto` | 1140 | | not graded |
| `c` | 1677 | | not graded: 32-bit instructions at odd halfwords need two fetches |

For comparison, the default program of the CVW lab flow (`sbst/`, 316 cycles) covers 32.21 % of the ALU on `base`.

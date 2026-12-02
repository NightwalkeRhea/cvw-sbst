# alu/adder

**Target:** the adder of the ALU (`ieu.dp.alu`). **Runs on:** every configuration.

A model test, not a task: the data-driven loop of the lab, with its 16 random
operand pairs. For each pair (a, b) the routine computes a + b and compacts the
sum into the signature. Random operands leave long carry chains and many single
bits untested: better tables are the point of a real test.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `base` | 660 | `faults/alu.sff`, 4222 faults | 94.41 %, together with `alu/shifter` |
| `m`, `b`, `crypto` | 660 | | not graded |
| `c` | 1005 | | not graded: 32-bit instructions at odd halfwords need two fetches |

For comparison, the default program of the CVW lab flow (`sbst/`, 316 cycles) covers 32.21 % of the ALU on `base`.

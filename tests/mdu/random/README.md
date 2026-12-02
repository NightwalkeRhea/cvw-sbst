# mdu/random

**Target:** the multiply/divide unit (`\mdu.mdu `: multiplier and divider).
**Runs on:** configurations that provide `m`.

A model test and a baseline: the eight M instructions (MUL, MULH, MULHSU, MULHU,
DIV, DIVU, REM, REMU) on 16 random operand pairs, the same pairs as
`alu/adder`. None of them divides by zero or overflows, and random operands rarely
reach the corner cases of either unit.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `m` | 3428 | `faults/mdu.sff`, 31544 faults | 80.99 %, with the whole program of `m` (7505 cycles) |

Z01X took about 20 minutes for this fault list and this program: while
developing, grade the unit with shorter programs (`TESTS=mdu/<test>`).

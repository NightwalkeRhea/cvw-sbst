/* Multiply/divide unit: the eight M instructions on random operands, a baseline
 * in the style of the lab's data-driven loops. For every pair (a, b) of
 * vectors.inc, the results of MUL, MULH, MULHSU, MULHU, DIV, DIVU, REM and REMU
 * go into the signature, in this order. Needs the M extension (test.mk). */
#include "sbst.inc"
#include "vectors.inc"

SBST_BEGIN
    la   t0, mdu_vectors
    la   t1, mdu_vectors_end
    SBST_SIG_INIT
1:  beq  t0, t1, 2f
    lw   a1, 0(t0)
    lw   a2, 4(t0)
    mul    a3, a1, a2
    SBST_SIG a3
    mulh   a3, a1, a2
    SBST_SIG a3
    mulhsu a3, a1, a2
    SBST_SIG a3
    mulhu  a3, a1, a2
    SBST_SIG a3
    div    a3, a1, a2
    SBST_SIG a3
    divu   a3, a1, a2
    SBST_SIG a3
    rem    a3, a1, a2
    SBST_SIG a3
    remu   a3, a1, a2
    SBST_SIG a3
    addi t0, t0, 8
    j    1b
2:  ret
SBST_END

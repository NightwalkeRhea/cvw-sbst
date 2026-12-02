/* Shifter of the ALU: the data-driven loop of the lab flow (shift_test.S with a
 * rotate-and-XOR signature). For every pair (value, amount) of vectors.inc, the
 * results of SLL, SRL and SRA go into the signature, in this order. */
#include "sbst.inc"
#include "vectors.inc"

SBST_BEGIN
    la   t0, shift_vectors
    la   t1, shift_vectors_end
    SBST_SIG_INIT
1:  beq  t0, t1, 2f
    lw   a1, 0(t0)
    lw   a2, 4(t0)
    sll  a3, a1, a2
    SBST_SIG a3
    srl  a3, a1, a2
    SBST_SIG a3
    sra  a3, a1, a2
    SBST_SIG a3
    addi t0, t0, 8
    j    1b
2:  ret
SBST_END

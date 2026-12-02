/* Adder of the ALU: the data-driven loop of the lab flow (add_test.S with a
 * rotate-and-XOR signature). For every pair (a, b) of vectors.inc, a + b goes
 * into the signature. The quality of the test is in the table. */
#include "sbst.inc"
#include "vectors.inc"

SBST_BEGIN
    la   t0, add_vectors
    la   t1, add_vectors_end
    SBST_SIG_INIT
1:  beq  t0, t1, 2f
    lw   a1, 0(t0)
    lw   a2, 4(t0)
    add  a3, a1, a2
    SBST_SIG a3
    addi t0, t0, 8
    j    1b
2:  ret
SBST_END

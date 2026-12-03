/* Bit manipulation for cryptography, Zbkb and Zbkx (the bitmanip unit of the ALU,
 * ieu.dp.alu.\bitmanipalu.balu , and its decoder, ieu.c.\bitmanipi.bmuctrl ): how
 * a test reaches them. Not a test: every instruction is used once, with fixed
 * operands and no loop. Needs Zbkb and Zbkx (test.mk). */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    li    a1, 0x13579bdf
    li    a2, 0x02468ace        /* nibbles 0-7 select, 8-15 give 0 (xperm4) */
    li    a4, 0x07030102        /* bytes 0-3 select, 7 gives 0 (xperm8) */
    pack  a3, a1, a2            /* low halves of a2 and a1 */
    SBST_SIG a3
    packh a3, a1, a2            /* low bytes */
    SBST_SIG a3
    brev8 a3, a1                /* bits reversed in each byte */
    SBST_SIG a3
    rev8  a3, a1                /* bytes reversed */
    SBST_SIG a3
    zip   a3, a1                /* bits of the halves interleaved */
    SBST_SIG a3
    unzip a3, a1                /* even and odd bits apart */
    SBST_SIG a3
    xperm4 a3, a1, a2
    SBST_SIG a3
    xperm8 a3, a1, a4
    SBST_SIG a3
    ror   a3, a1, a2            /* by 14 (a2 & 31) */
    SBST_SIG a3
    rol   a3, a1, a2
    SBST_SIG a3
    rori  a3, a1, 7
    SBST_SIG a3
    andn  a3, a1, a2
    SBST_SIG a3
    orn   a3, a1, a2
    SBST_SIG a3
    xnor  a3, a1, a2
    SBST_SIG a3
    ret
SBST_END

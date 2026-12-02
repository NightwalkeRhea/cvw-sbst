/* Controller (ieu.c) and comparator (ieu.dp.comp): how a test reaches them. Not a
 * test: every function is used once, with fixed values and no loop.
 *
 * The controller decodes every instruction: here one of each format it tells
 * apart (register, immediate, shift by an immediate, lui, load, store, branch,
 * jal, jalr). The comparator decides branches and slt/sltu from three results of
 * rs1 and rs2: equal, less than signed, less than unsigned. With a1 = -5 and
 * a2 = 3, a1 < a2 signed but a1 > a2 unsigned. */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    li   a1, -5
    li   a2, 3

    li   a3, 0                  /* one bit for each branch not taken */
    beq  a1, a2, 1f
    ori  a3, a3, 1
1:  bne  a1, a2, 1f
    ori  a3, a3, 2
1:  blt  a1, a2, 1f
    ori  a3, a3, 4
1:  bge  a1, a2, 1f
    ori  a3, a3, 8
1:  bltu a1, a2, 1f
    ori  a3, a3, 16
1:  bgeu a1, a2, 1f
    ori  a3, a3, 32
1:  SBST_SIG a3
    slt  a3, a1, a2
    SBST_SIG a3
    sltu a3, a1, a2
    SBST_SIG a3

    sub  a3, a1, a2             /* register format */
    SBST_SIG a3
    xori a3, a1, 0x55           /* immediate format */
    SBST_SIG a3
    srai a3, a1, 1              /* shift by an immediate */
    SBST_SIG a3
    lui  a3, 0x12345            /* upper immediate */
    SBST_SIG a3
    addi sp, sp, -16
    sw   a1, 4(sp)              /* store */
    lw   a3, 4(sp)              /* load */
    addi sp, sp, 16
    SBST_SIG a3
    jal  a4, 2f                 /* jal: skips the next instruction */
    ori  a3, a3, 1
2:  la   a5, 3f
    jalr a4, 0(a5)              /* jalr: skips the next instruction */
    ori  a3, a3, 2
3:  SBST_SIG a3
    ret
SBST_END

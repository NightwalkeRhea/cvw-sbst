/* Instruction fetch unit (ifu): how a test reaches it. Not a test: every function
 * is used once, with fixed values and no loop.
 *
 * The fetch unit computes the next PC: PC + 4, or the target of a taken branch,
 * of jal (PC + offset) and of jalr (a register + offset); jal and jalr also write
 * PC + 4 into rd, and auipc reads the PC. A value that depends on where the code
 * sits in memory changes when other tests are linked before this one: sign the
 * difference from a label, which does not. */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    li   a3, 0                  /* one bit for each instruction executed by mistake */
    beq  zero, zero, 1f         /* taken branch: PC + offset */
    ori  a3, a3, 1
1:  bne  zero, zero, 2f         /* branch not taken: PC + 4 */
    j    3f
2:  ori  a3, a3, 2
3:  jal  a4, 4f                 /* jal: PC + offset; a4 = PC + 4 */
    ori  a3, a3, 4
4:  la   a5, 3b
    sub  a4, a4, a5             /* link address - address of the jal = 4 */
    SBST_SIG a4
    la   a5, 5f
    jalr a4, 4(a5)              /* jalr: a5 + 4, past the next instruction */
5:  ori  a3, a3, 8
    la   a5, 5b
    sub  a4, a4, a5             /* link address = the label 5: difference 0 */
    SBST_SIG a4
6:  auipc a4, 0                 /* auipc: the PC of this instruction */
    la   a5, 6b
    sub  a4, a4, a5             /* 0 */
    SBST_SIG a4
    SBST_SIG a3
    ret
SBST_END

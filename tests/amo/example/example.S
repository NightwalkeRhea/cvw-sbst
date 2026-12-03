/* Atomic memory operations, Zaamo and Zalrsc (lsu.\atomic.atomic : the AMO ALU,
 * the reservation of lr/sc and the read-modify-write sequence on the bus): how a
 * test reaches them. Not a test: every instruction is used once, with fixed
 * operands and no loop.
 *
 * Each AMO works on a word of the test's data section that holds a known value
 * first; the old value (rd) and the word after the operation both go into the
 * signature. Then lr.w and sc.w (the store succeeds: rd = 0), and an sc.w with no
 * reservation left (it fails: rd = 1, the word stays). Needs A (test.mk). */
#include "sbst.inc"

SBST_DATA
amo_example_word: .word 0

SBST_BEGIN
    SBST_SIG_INIT
    la   a1, amo_example_word
    li   a2, 0x8000000f         /* the word before each AMO: negative */
    li   a4, 0x7ffffff3         /* the operand: positive */
    sw   a2, 0(a1)
    amoadd.w  a3, a4, (a1)
    SBST_SIG a3
    lw   a3, 0(a1)
    SBST_SIG a3
    sw   a2, 0(a1)
    amoswap.w a3, a4, (a1)
    lw   a3, 0(a1)
    SBST_SIG a3
    sw   a2, 0(a1)
    amoand.w  a3, a4, (a1)
    lw   a3, 0(a1)
    SBST_SIG a3
    sw   a2, 0(a1)
    amoor.w   a3, a4, (a1)
    lw   a3, 0(a1)
    SBST_SIG a3
    sw   a2, 0(a1)
    amoxor.w  a3, a4, (a1)
    lw   a3, 0(a1)
    SBST_SIG a3
    sw   a2, 0(a1)
    amomin.w  a3, a4, (a1)      /* signed: the word */
    lw   a3, 0(a1)
    SBST_SIG a3
    sw   a2, 0(a1)
    amomax.w  a3, a4, (a1)      /* signed: the operand */
    lw   a3, 0(a1)
    SBST_SIG a3
    sw   a2, 0(a1)
    amominu.w a3, a4, (a1)      /* unsigned: the operand */
    lw   a3, 0(a1)
    SBST_SIG a3
    sw   a2, 0(a1)
    amomaxu.w a3, a4, (a1)      /* unsigned: the word */
    lw   a3, 0(a1)
    SBST_SIG a3
    lr.w a3, (a1)               /* reservation on the word */
    SBST_SIG a3
    sc.w a3, a4, (a1)           /* succeeds: 0 */
    SBST_SIG a3
    lw   a3, 0(a1)
    SBST_SIG a3
    sc.w a3, a2, (a1)           /* no reservation left: fails, 1 */
    SBST_SIG a3
    lw   a3, 0(a1)
    SBST_SIG a3
    ret
SBST_END

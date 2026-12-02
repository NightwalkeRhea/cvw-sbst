/* Multiplier (mul in the multiply/divide unit): how a test reaches it. Not a test:
 * every function is used once, with fixed operands and no loop.
 *
 * The four multiplications of the M extension: the low 32 bits of the product
 * (mul) and the high 32 bits with both operands signed (mulh), signed by
 * unsigned (mulhsu) and both unsigned (mulhu). With a1 = -3 and a2 = 0x10000,
 * the high word tells the three apart. Needs the M extension (test.mk). */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    li     a1, -3
    li     a2, 0x10000
    mul    a3, a1, a2           /* 0xfffd0000 */
    SBST_SIG a3
    mulh   a3, a1, a2           /* -3 * 65536 signed: 0xffffffff */
    SBST_SIG a3
    mulhsu a3, a1, a2           /* a1 signed, a2 unsigned: 0xffffffff */
    SBST_SIG a3
    mulhu  a3, a1, a2           /* 0xfffffffd * 0x10000 unsigned: 0x0000ffff */
    SBST_SIG a3
    ret
SBST_END

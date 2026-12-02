/* Zbb unit of the bit manipulation unit: how a test reaches it. Not a test: every
 * function of the unit is used once, with fixed operands and no loop.
 *
 * The unit counts (clz, ctz, cpop), works on bytes (orc.b, rev8), extends (sext.b,
 * sext.h, zext.h) and selects the minimum or maximum (min, minu, max, maxu, which
 * reuse the comparator of the integer unit). The other Zbb instructions (andn,
 * orn, xnor, rol, ror, rori) are computed by the ALU and its shifter, outside this
 * unit. Needs Zbb (test.mk). */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    li     a1, 0x00f08100
    li     a2, -7
    clz    a3, a1               /* 8 */
    SBST_SIG a3
    ctz    a3, a1               /* 8 */
    SBST_SIG a3
    cpop   a3, a1               /* 6 */
    SBST_SIG a3
    orc.b  a3, a1               /* 0x00ffff00 */
    SBST_SIG a3
    rev8   a3, a1               /* 0x0081f000 */
    SBST_SIG a3
    sext.b a3, a1               /* 0x00000000: the low byte is 0x00 */
    SBST_SIG a3
    sext.h a3, a1               /* 0xffff8100 */
    SBST_SIG a3
    zext.h a3, a2               /* 0x0000fff9 */
    SBST_SIG a3
    min    a3, a1, a2           /* -7 */
    SBST_SIG a3
    minu   a3, a1, a2           /* 0x00f08100 */
    SBST_SIG a3
    max    a3, a1, a2           /* 0x00f08100 */
    SBST_SIG a3
    maxu   a3, a1, a2           /* 0xfffffff9 */
    SBST_SIG a3
    ret
SBST_END

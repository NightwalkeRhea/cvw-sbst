/* Bit manipulation unit outside Zbb and Zbc: how a test reaches it. Not a test:
 * every function is used once, with fixed operands and no loop.
 *
 * Zba adds a register shifted left by 1, 2 or 3 bits (address of an element of
 * an array of halfwords, words, doublewords). Zbs sets, clears, inverts or
 * extracts the single bit chosen by rs2 or by an immediate. Needs Zba and Zbs
 * (test.mk). */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    li     a1, 0x12345678
    li     a2, 0x1000
    sh1add a3, a1, a2           /* (a1 << 1) + a2 */
    SBST_SIG a3
    sh2add a3, a1, a2           /* (a1 << 2) + a2 */
    SBST_SIG a3
    sh3add a3, a1, a2           /* (a1 << 3) + a2 */
    SBST_SIG a3
    li     a2, 7                /* bit 7: 0 in a1 */
    bset   a3, a1, a2
    SBST_SIG a3
    bclr   a3, a1, a2
    SBST_SIG a3
    binv   a3, a1, a2
    SBST_SIG a3
    bext   a3, a1, a2
    SBST_SIG a3
    bseti  a3, a1, 31
    SBST_SIG a3
    bclri  a3, a1, 3            /* bit 3: 1 in a1 */
    SBST_SIG a3
    binvi  a3, a1, 0
    SBST_SIG a3
    bexti  a3, a1, 4
    SBST_SIG a3
    ret
SBST_END

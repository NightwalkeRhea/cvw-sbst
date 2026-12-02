/* Zbc unit of the bit manipulation unit: how a test reaches it. Not a test: every
 * function of the unit is used once, with fixed operands and no loop.
 *
 * Carry-less multiplication: partial products are added with XOR, without
 * carries, as in CRC and Galois-field arithmetic. clmul gives the low 32 bits of
 * the 64-bit product, clmulh the high 32 bits, clmulr bits 62..31. Needs Zbc
 * (test.mk). */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    li     a1, 0x80000003
    li     a2, 0x00000005
    clmul  a3, a1, a2           /* low word of the carry-less product */
    SBST_SIG a3
    clmulh a3, a1, a2           /* high word */
    SBST_SIG a3
    clmulr a3, a1, a2           /* bits 62..31 */
    SBST_SIG a3
    ret
SBST_END

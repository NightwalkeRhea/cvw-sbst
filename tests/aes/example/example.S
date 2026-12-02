/* AES unit of the bit manipulation unit: how a test reaches it. Not a test: every
 * function of the unit is used once, with fixed operands and no loop.
 *
 * Each instruction takes byte bs (0-3) of rs2, passes it through the AES S-box
 * (forward for encryption, inverse for decryption), optionally through the
 * MixColumns step (the "m" forms), rotates it to byte bs and XORs it into rs1.
 * Four instructions make one AES round column. Needs Zkne and Zknd (test.mk). */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    li     a1, 0x01234567
    li     a2, 0x89abcdef
    aes32esi  a3, a1, a2, 0     /* encryption, final round: S-box only */
    SBST_SIG a3
    aes32esmi a3, a1, a2, 1     /* encryption, middle round: S-box and MixColumns */
    SBST_SIG a3
    aes32dsi  a3, a1, a2, 2     /* decryption, final round */
    SBST_SIG a3
    aes32dsmi a3, a1, a2, 3     /* decryption, middle round */
    SBST_SIG a3
    ret
SBST_END

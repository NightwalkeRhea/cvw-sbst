/* AES and SHA-2 units of the bit manipulation unit: how a test reaches them. Not a
 * test: every function of the two units is used once, with fixed operands and no
 * loop.
 *
 * Each AES instruction takes byte bs (0-3) of rs2, passes it through the AES
 * S-box (forward for encryption, inverse for decryption), optionally through the
 * MixColumns step (the "m" forms), rotates it to byte bs and XORs it into rs1;
 * four instructions make one AES round column. The SHA-2 unit computes the sigma
 * and sum functions of SHA-256 (rotations and shifts of one word XORed together)
 * and of SHA-512, whose 64-bit words are split in two registers: the h and l forms
 * give the high and low halves, the r forms take both. Needs Zkne, Zknd and Zknh
 * (test.mk). */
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

    li     a1, 0x6a09e667
    li     a2, 0xf3bcc908
    sha256sig0  a3, a1
    SBST_SIG a3
    sha256sig1  a3, a1
    SBST_SIG a3
    sha256sum0  a3, a1
    SBST_SIG a3
    sha256sum1  a3, a1
    SBST_SIG a3
    sha512sig0h a3, a1, a2
    SBST_SIG a3
    sha512sig0l a3, a1, a2
    SBST_SIG a3
    sha512sig1h a3, a1, a2
    SBST_SIG a3
    sha512sig1l a3, a1, a2
    SBST_SIG a3
    sha512sum0r a3, a1, a2
    SBST_SIG a3
    sha512sum1r a3, a1, a2
    SBST_SIG a3
    ret
SBST_END

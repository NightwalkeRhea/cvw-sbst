/* SHA-2 unit of the bit manipulation unit: how a test reaches it. Not a test:
 * every function of the unit is used once, with fixed operands and no loop.
 *
 * The sigma and sum functions of SHA-256 (rotations and shifts of one word
 * XORed together) and of SHA-512, whose 64-bit words are split in two registers:
 * the h and l forms give the high and low halves, the r forms take both. Needs
 * Zknh (test.mk). */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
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

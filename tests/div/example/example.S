/* Divider (div in the multiply/divide unit): how a test reaches it. Not a test:
 * every function is used once, with fixed operands and no loop.
 *
 * The four divisions of the M extension: quotient and remainder, signed (div,
 * rem) and unsigned (divu, remu). The divider computes 2 bits of the quotient
 * per cycle, so a division takes about 16 cycles: the pipeline waits for it.
 * With a1 = -100 and a2 = 7 the signed and unsigned results differ. Needs the M
 * extension (test.mk). */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    li     a1, -100
    li     a2, 7
    div    a3, a1, a2           /* -14 */
    SBST_SIG a3
    rem    a3, a1, a2           /* -2 */
    SBST_SIG a3
    divu   a3, a1, a2           /* 0xffffff9c / 7 = 0x24924916 */
    SBST_SIG a3
    remu   a3, a1, a2           /* 2 */
    SBST_SIG a3
    ret
SBST_END

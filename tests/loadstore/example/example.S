/* Load/store unit (lsu) and bus unit (ebu): how a test reaches them. Not a test:
 * every function is used once, with fixed values and no loop.
 *
 * One store of each width (sw, sh, sb) and one load of each kind (lw, lh, lhu,
 * lb, lbu), on a buffer in the test's own data section. The load/store unit
 * selects the bytes of a word and extends them; every access goes on the bus,
 * which the bus unit shares with the instruction fetches. */
#include "sbst.inc"

SBST_DATA
buffer:
    .word 0, 0

SBST_BEGIN
    SBST_SIG_INIT
    la   a1, buffer
    li   a2, 0x8899aabb
    sw   a2, 0(a1)              /* word: 0x8899aabb */
    li   a2, 0x1234
    sh   a2, 6(a1)              /* upper half of the second word */
    li   a2, 0xc5
    sb   a2, 4(a1)              /* lowest byte of the second word */
    lw   a3, 0(a1)              /* 0x8899aabb */
    SBST_SIG a3
    lh   a3, 2(a1)              /* 0x8899, sign-extended: 0xffff8899 */
    SBST_SIG a3
    lhu  a3, 6(a1)              /* 0x1234 */
    SBST_SIG a3
    lb   a3, 4(a1)              /* 0xc5, sign-extended: 0xffffffc5 */
    SBST_SIG a3
    lbu  a3, 1(a1)              /* 0xaa */
    SBST_SIG a3
    ret
SBST_END

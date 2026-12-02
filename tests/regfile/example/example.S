/* Register file (ieu.dp.regf): how a test reaches it. Not a test: every function
 * of the module is used once, with fixed values and no loop.
 *
 * The register file has one write port (rd) and two read ports (rs1, rs2), and
 * register x0, which reads 0 and ignores writes. A routine may use a0-a7 and
 * t0-t4 freely (t5 and t6 are taken by SBST_SIG); s0-s11 must be saved first and
 * restored before returning, as here with s0. */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    li   a1, 0x5a5a00ff         /* write port: a1 <- a constant */
    add  a2, a1, zero           /* read port 1 reads a1, read port 2 reads x0 */
    SBST_SIG a2
    add  a2, zero, a1           /* read port 2 reads a1 */
    SBST_SIG a2
    addi zero, a1, 1            /* a write to x0 is discarded... */
    add  a2, zero, zero         /* ...so x0 still reads 0 on both ports */
    SBST_SIG a2

    addi sp, sp, -16            /* a callee-saved register: save it first */
    sw   s0, 0(sp)
    li   s0, 0xa5a5ff00
    SBST_SIG s0
    lw   s0, 0(sp)              /* restore it before returning */
    addi sp, sp, 16
    ret
SBST_END

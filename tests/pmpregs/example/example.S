/* PMP registers (the 16 pmpaddr and the pmpcfg of \priv.priv .csr.csrm ): how a
 * test reaches them. Not a test: every register is used once, with fixed values
 * and no loop.
 *
 * Each of pmpaddr0-15 and pmpcfg0-3 is saved, written with its own value and read
 * back into the signature, then restored. The pmpcfg values set R in every entry
 * (W without R is reserved) and never L: a locked entry would stay until reset.
 * In machine mode the entries, not being locked, do not apply. */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    addi sp, sp, -80            /* the 20 PMP CSRs as found */
    csrr t0, pmpaddr0
    sw   t0, 0(sp)
    csrr t0, pmpaddr1
    sw   t0, 4(sp)
    csrr t0, pmpaddr2
    sw   t0, 8(sp)
    csrr t0, pmpaddr3
    sw   t0, 12(sp)
    csrr t0, pmpaddr4
    sw   t0, 16(sp)
    csrr t0, pmpaddr5
    sw   t0, 20(sp)
    csrr t0, pmpaddr6
    sw   t0, 24(sp)
    csrr t0, pmpaddr7
    sw   t0, 28(sp)
    csrr t0, pmpaddr8
    sw   t0, 32(sp)
    csrr t0, pmpaddr9
    sw   t0, 36(sp)
    csrr t0, pmpaddr10
    sw   t0, 40(sp)
    csrr t0, pmpaddr11
    sw   t0, 44(sp)
    csrr t0, pmpaddr12
    sw   t0, 48(sp)
    csrr t0, pmpaddr13
    sw   t0, 52(sp)
    csrr t0, pmpaddr14
    sw   t0, 56(sp)
    csrr t0, pmpaddr15
    sw   t0, 60(sp)
    csrr t0, pmpcfg0
    sw   t0, 64(sp)
    csrr t0, pmpcfg1
    sw   t0, 68(sp)
    csrr t0, pmpcfg2
    sw   t0, 72(sp)
    csrr t0, pmpcfg3
    sw   t0, 76(sp)
    li   a1, 0x9e3779b9
    csrw pmpaddr0, a1
    csrr a2, pmpaddr0
    SBST_SIG a2
    li   a1, 0x6634a928
    csrw pmpaddr1, a1
    csrr a2, pmpaddr1
    SBST_SIG a2
    li   a1, 0xdaa66d2b
    csrw pmpaddr2, a1
    csrr a2, pmpaddr2
    SBST_SIG a2
    li   a1, 0x2287bcbe
    csrw pmpaddr3, a1
    csrr a2, pmpaddr3
    SBST_SIG a2
    li   a1, 0x1715609d
    csrw pmpaddr4, a1
    csrr a2, pmpaddr4
    SBST_SIG a2
    li   a1, 0xef16800c
    csrw pmpaddr5, a1
    csrr a2, pmpaddr5
    SBST_SIG a2
    li   a1, 0x5384540f
    csrw pmpaddr6, a1
    csrr a2, pmpaddr6
    SBST_SIG a2
    li   a1, 0xabe19792
    csrw pmpaddr7, a1
    csrr a2, pmpaddr7
    SBST_SIG a2
    li   a1, 0x8ff34781
    csrw pmpaddr8, a1
    csrr a2, pmpaddr8
    SBST_SIG a2
    li   a1, 0x74709b60
    csrw pmpaddr9, a1
    csrr a2, pmpaddr9
    SBST_SIG a2
    li   a1, 0xcc623af3
    csrw pmpaddr10, a1
    csrr a2, pmpaddr10
    SBST_SIG a2
    li   a1, 0x30c3eef6
    csrw pmpaddr11, a1
    csrr a2, pmpaddr11
    SBST_SIG a2
    li   a1, 0x08d12e65
    csrw pmpaddr12, a1
    csrr a2, pmpaddr12
    SBST_SIG a2
    li   a1, 0xfd52f244
    csrw pmpaddr13, a1
    csrr a2, pmpaddr13
    SBST_SIG a2
    li   a1, 0x454021d7
    csrw pmpaddr14, a1
    csrr a2, pmpaddr14
    SBST_SIG a2
    li   a1, 0xb92dc1ca
    csrw pmpaddr15, a1
    csrr a2, pmpaddr15
    SBST_SIG a2
    li   a1, 0x07050301
    csrw pmpcfg0, a1
    csrr a2, pmpcfg0
    SBST_SIG a2
    li   a1, 0x0f0d0b09
    csrw pmpcfg1, a1
    csrr a2, pmpcfg1
    SBST_SIG a2
    li   a1, 0x17151311
    csrw pmpcfg2, a1
    csrr a2, pmpcfg2
    SBST_SIG a2
    li   a1, 0x1f1d1b19
    csrw pmpcfg3, a1
    csrr a2, pmpcfg3
    SBST_SIG a2
    lw   t0, 0(sp)
    csrw pmpaddr0, t0
    lw   t0, 4(sp)
    csrw pmpaddr1, t0
    lw   t0, 8(sp)
    csrw pmpaddr2, t0
    lw   t0, 12(sp)
    csrw pmpaddr3, t0
    lw   t0, 16(sp)
    csrw pmpaddr4, t0
    lw   t0, 20(sp)
    csrw pmpaddr5, t0
    lw   t0, 24(sp)
    csrw pmpaddr6, t0
    lw   t0, 28(sp)
    csrw pmpaddr7, t0
    lw   t0, 32(sp)
    csrw pmpaddr8, t0
    lw   t0, 36(sp)
    csrw pmpaddr9, t0
    lw   t0, 40(sp)
    csrw pmpaddr10, t0
    lw   t0, 44(sp)
    csrw pmpaddr11, t0
    lw   t0, 48(sp)
    csrw pmpaddr12, t0
    lw   t0, 52(sp)
    csrw pmpaddr13, t0
    lw   t0, 56(sp)
    csrw pmpaddr14, t0
    lw   t0, 60(sp)
    csrw pmpaddr15, t0
    lw   t0, 64(sp)
    csrw pmpcfg0, t0
    lw   t0, 68(sp)
    csrw pmpcfg1, t0
    lw   t0, 72(sp)
    csrw pmpcfg2, t0
    lw   t0, 76(sp)
    csrw pmpcfg3, t0
    addi sp, sp, 80
    ret
SBST_END

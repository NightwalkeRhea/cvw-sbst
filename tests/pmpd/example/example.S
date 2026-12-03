/* Data PMP checker (lsu.\dmmu.dmmu .\pmp.pmpchecker ): how a test reaches it.
 * Not a test: every function is used once, with fixed values and no loop.
 *
 * Entry 15 gives user mode the whole address space (NAPOT, R W X), so that the
 * code and the stack work in user mode; entries 0-4 protect parts of a data
 * block of the test, one address-matching mode each: a 4-byte word read-only
 * (NA4), 16 bytes with no permission (TOR, from pmpaddr1 to pmpaddr2), 32 bytes
 * read-write and 32 bytes execute-only (NAPOT). In user mode (SBST_PRIV_ENTER,
 * sbst.inc) the routine loads and stores inside, at the edges and outside of
 * them: the accesses that are not allowed raise access faults (mcause 5 for a
 * load, 7 for a store), which the handler of the kit adds to the signature.
 * Back in machine mode, the same store is allowed (the entries are not locked),
 * then mstatus.MPRV with MPP = user makes a load of machine mode be checked as
 * one of user mode. The PMP CSRs used are saved first and restored at the end;
 * no entry is locked (L): a locked entry would stay until reset. */
#include "sbst.inc"

SBST_DATA
    .balign 64
pmpd_example_block:
    .word 0x11111111            /*  0: NA4, read-only */
    .word 0x55555555, 0x55555555, 0x55555555
    .word 0x22222222, 0x22222222, 0x22222222, 0x22222222   /* 16: TOR, none */
    .word 0x33333333, 0, 0, 0, 0, 0, 0, 0                  /* 32: NAPOT 32, R W */
    .word 0x77777777, 0, 0, 0, 0, 0, 0, 0                  /* 64: NAPOT 32, X */

SBST_BEGIN
    SBST_SIG_INIT
    SBST_TRAP_BEGIN pmpd_example_handler
    li   t0, 0x20000            /* mstatus.MPRV = 0 (SBST_TRAP_END puts it back): */
    csrc mstatus, t0            /* machine-mode accesses unchecked */
    addi sp, sp, -48            /* PMP CSRs as found */
    csrr t0, pmpcfg0
    sw   t0, 0(sp)
    csrr t0, pmpcfg1
    sw   t0, 4(sp)
    csrr t0, pmpcfg3
    sw   t0, 8(sp)
    csrr t0, pmpaddr0
    sw   t0, 12(sp)
    csrr t0, pmpaddr1
    sw   t0, 16(sp)
    csrr t0, pmpaddr2
    sw   t0, 20(sp)
    csrr t0, pmpaddr3
    sw   t0, 24(sp)
    csrr t0, pmpaddr4
    sw   t0, 28(sp)
    csrr t0, pmpaddr15
    sw   t0, 32(sp)

    la   a1, pmpd_example_block
    srli a2, a1, 2
    csrw pmpaddr0, a2           /* NA4: the word at 0 */
    addi a3, a2, 4
    csrw pmpaddr1, a3           /* TOR base: 16 */
    addi a3, a2, 8
    csrw pmpaddr2, a3           /* TOR top: 32 (excluded) */
    ori  a3, a3, 3
    csrw pmpaddr3, a3           /* NAPOT 32 bytes at 32 */
    addi a3, a2, 16
    ori  a3, a3, 3
    csrw pmpaddr4, a3           /* NAPOT 32 bytes at 64 */
    li   a3, -1
    csrw pmpaddr15, a3          /* NAPOT, the whole address space */
    li   a3, 0x1b080011         /* entry 3 NAPOT R W, 2 TOR none, 1 off, 0 NA4 R */
    csrw pmpcfg0, a3
    li   a3, 0x1c               /* entry 4 NAPOT X */
    csrw pmpcfg1, a3
    li   a3, 0x1f000000         /* entry 15 NAPOT R W X */
    csrw pmpcfg3, a3

    SBST_PRIV_ENTER 0
    lw   a5, 0(a1)              /* NA4, read: allowed */
    SBST_SIG a5
    sw   a5, 0(a1)              /* NA4, write: mcause 7 */
    sb   a5, 1(a1)              /* a byte of it: mcause 7 */
    lw   a5, 16(a1)             /* TOR, first word: mcause 5 */
    lw   a5, 28(a1)             /* TOR, last word: mcause 5 */
    lw   a5, 32(a1)             /* just above the TOR range: NAPOT R W */
    SBST_SIG a5
    li   a4, 0x44
    sw   a4, 36(a1)             /* NAPOT R W, write and read back */
    lw   a5, 36(a1)
    SBST_SIG a5
    lw   a5, 12(a1)             /* just below the TOR range: entry 15 */
    SBST_SIG a5
    lw   a5, 64(a1)             /* NAPOT X only: mcause 5 */
    SBST_PRIV_EXIT

    li   a4, 0x66
    sw   a4, 0(a1)              /* machine mode: entry 0 does not apply */
    lw   a5, 0(a1)
    SBST_SIG a5
    li   a4, 0x1800             /* MPP = user (as SBST_PRIV_EXIT leaves it), */
    csrc mstatus, a4
    li   a4, 0x20000            /* MPRV = 1: loads checked as user mode */
    csrs mstatus, a4
    lw   a5, 16(a1)             /* TOR: mcause 5 (the trap sets MPP = machine) */
    csrc mstatus, a4

    lw   t0, 0(sp)
    csrw pmpcfg0, t0
    lw   t0, 4(sp)
    csrw pmpcfg1, t0
    lw   t0, 8(sp)
    csrw pmpcfg3, t0
    lw   t0, 12(sp)
    csrw pmpaddr0, t0
    lw   t0, 16(sp)
    csrw pmpaddr1, t0
    lw   t0, 20(sp)
    csrw pmpaddr2, t0
    lw   t0, 24(sp)
    csrw pmpaddr3, t0
    lw   t0, 28(sp)
    csrw pmpaddr4, t0
    lw   t0, 32(sp)
    csrw pmpaddr15, t0
    addi sp, sp, 48
    SBST_TRAP_END
    ret

    SBST_PRIV_HANDLER pmpd_example_handler
SBST_END

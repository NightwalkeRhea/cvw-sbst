/* Instruction PMP checker (ifu.\immu.immu .\pmp.pmpchecker ): how a test reaches
 * it. Not a test: every function is used once, with fixed values and no loop.
 *
 * Four copies of a two-instruction snippet (it counts its calls in a1 and jumps
 * back to t0), 8 bytes each, are protected by entries 0-4 in the three
 * address-matching modes: A by NAPOT 8 bytes without X, B by NA4 with X on its
 * first instruction only (the second falls to entry 15), C by TOR (pmpaddr2 to
 * pmpaddr3) without X, D by NAPOT 8 bytes with X. Entry 15 gives user mode the
 * whole address space (NAPOT, R W X), so that the routine runs in user mode
 * (SBST_PRIV_ENTER, sbst.inc). There it calls the four snippets: the fetches
 * that are not allowed raise instruction access faults (mcause 1); they cannot
 * be skipped like a data fault, so the test has a handler of its own in front
 * of the one of the kit, which adds mcause to the signature and returns to t0,
 * the caller. Back in machine mode, snippet A runs (the entries are not locked).
 * The PMP CSRs used are saved first and restored at the end; no entry is
 * locked (L): a locked entry would stay until reset. */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    SBST_TRAP_BEGIN pmpi_example_handler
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

    la   a7, pmpi_example_snippets
    srli a2, a7, 2
    csrw pmpaddr0, a2           /* A: NAPOT 8 bytes */
    addi a3, a2, 2
    csrw pmpaddr1, a3           /* B: NA4 */
    addi a3, a2, 4
    csrw pmpaddr2, a3           /* C: TOR base (entry 2 is off) */
    addi a3, a2, 6
    csrw pmpaddr3, a3           /* C: TOR top */
    csrw pmpaddr4, a3           /* D: NAPOT 8 bytes */
    li   a3, -1
    csrw pmpaddr15, a3          /* NAPOT, the whole address space */
    li   a3, 0x09001519         /* entry 3 TOR R, 2 off, 1 NA4 R X, 0 NAPOT R */
    csrw pmpcfg0, a3
    li   a3, 0x1d               /* entry 4 NAPOT R X */
    csrw pmpcfg1, a3
    li   a3, 0x1f000000         /* entry 15 NAPOT R W X */
    csrw pmpcfg3, a3
    li   a1, 0

    SBST_PRIV_ENTER 0
    jalr t0, 0(a7)              /* A, no X: mcause 1 */
    jalr t0, 8(a7)              /* B: runs */
    jalr t0, 16(a7)             /* C, no X: mcause 1 */
    jalr t0, 24(a7)             /* D: runs */
    SBST_PRIV_EXIT
    SBST_SIG a1
    jalr t0, 0(a7)              /* A from machine mode: runs */
    SBST_SIG a1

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

    .balign 32
pmpi_example_snippets:          /* A, B, C, D: 8 bytes each */
    addi a1, a1, 1
    jr   t0
    addi a1, a1, 1
    jr   t0
    addi a1, a1, 1
    jr   t0
    addi a1, a1, 1
    jr   t0

    .balign 4
pmpi_example_handler:
    csrr t3, mcause
    li   t4, 1                  /* instruction access fault? */
    bne  t3, t4, pmpi_example_kit
    SBST_SIG t3
    csrw mepc, t0               /* back to the caller of the snippet */
    mret
    SBST_PRIV_HANDLER pmpi_example_kit
SBST_END

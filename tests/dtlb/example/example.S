/* Data TLB of Sv32 (lsu.\dmmu.dmmu .\tlb.tlb ): how a test reaches it. Not a
 * test: every function is used once, with fixed values and no loop.
 *
 * The routine builds two page tables in its data section: the root maps the
 * 4 MiB megapage at 0x80000000 (code, data, stack) to itself, for supervisor
 * mode, and points to a second-level table that maps nine virtual pages from
 * 0x00400000 onto one physical page P, each with other permissions. Then it
 * turns on Sv32 (satp) and, in supervisor mode (SBST_PRIV_ENTER, sbst.inc),
 * loads and stores through those pages: TLB misses and hits, more pages than
 * the 8 entries of the TLB, a store to a read-only page, a user page, a page
 * never accessed (A = 0: this core does not set A and D in hardware), an
 * execute-only page and an invalid entry (page faults, mcause 13 and 15, added
 * to the signature by the handler of the kit), sfence.vma of one page, then
 * mstatus.SUM and MXR, and a second address space (ASID) where only the
 * global entry still matches. At the end satp is 0 again and the TLB flushed.
 * Only data and mcause go into the signature, never an address, so that it
 * does not change with the layout of the program. */
#include "sbst.inc"

SBST_DATA
    .balign 4096
dtlb_example_root: .space 4096
dtlb_example_l0:   .space 4096
dtlb_example_page: .space 4096

SBST_BEGIN
    SBST_SIG_INIT
    SBST_TRAP_BEGIN dtlb_example_handler
    li   a2, 0xe0000            /* mstatus.MXR, SUM, MPRV = 0 (SBST_TRAP_END puts */
    csrc mstatus, a2            /* them back): the checks below expect them off */
    la   a1, dtlb_example_root
    li   a2, 0x200000cf         /* megapage 0x80000000: D A X W R V */
    li   t0, 0x800              /* root[0x200] */
    add  t0, a1, t0
    sw   a2, 0(t0)
    la   a3, dtlb_example_l0
    srli a2, a3, 12
    slli a2, a2, 10
    ori  a2, a2, 0x01           /* root[1]: pointer to the second level (V only) */
    sw   a2, 4(a1)
    la   a4, dtlb_example_page
    srli a2, a4, 12
    slli a2, a2, 10             /* PPN of P, in place in a PTE */
    ori  a5, a2, 0xc7           /* 0x00400000: D A W R V */
    sw   a5, 0(a3)
    ori  a5, a2, 0x43           /* 0x00401000: A R V, read-only */
    sw   a5, 4(a3)
    ori  a5, a2, 0xd7           /* 0x00402000: D A U W R V, user page */
    sw   a5, 8(a3)
    ori  a5, a2, 0x87           /* 0x00403000: D W R V, A = 0 */
    sw   a5, 12(a3)
    ori  a5, a2, 0x49           /* 0x00404000: A X V, execute-only */
    sw   a5, 16(a3)
                                /* 0x00405000: entry left at 0, invalid */
    ori  a5, a2, 0xc7           /* 0x00406000, 0x00407000: D A W R V */
    sw   a5, 24(a3)
    sw   a5, 28(a3)
    ori  a5, a2, 0xe7           /* 0x00408000: D A G W R V, global */
    sw   a5, 32(a3)
    csrr a6, satp               /* as found (0, bare): restored at the end */
    srli a2, a1, 12
    li   a5, 0x80000000         /* MODE = Sv32, ASID 0, PPN of the root */
    or   a2, a2, a5
    csrw satp, a2
    sfence.vma
    li   a7, 0x00400000

    SBST_PRIV_ENTER 1
    li   a3, 0x12345678
    sw   a3, 0(a7)              /* miss, walk, write into P */
    li   t0, 0x00401000
    lw   a5, 0(t0)              /* the same word through the read-only page */
    SBST_SIG a5
    li   t0, 0x00401000
    sw   a3, 4(t0)              /* store to a read-only page: mcause 15 */
    li   t0, 0x00402000
    lw   a5, 0(t0)              /* user page, SUM = 0: mcause 13 */
    li   t0, 0x00403000
    lw   a5, 0(t0)              /* A = 0: mcause 13 */
    li   t0, 0x00404000
    lw   a5, 0(t0)              /* execute-only, MXR = 0: mcause 13 */
    li   t0, 0x00405000
    lw   a5, 0(t0)              /* invalid: mcause 13 */
    li   t0, 0x00406000
    lhu  a5, 2(t0)              /* three more pages: past the 8 entries */
    SBST_SIG a5
    li   t0, 0x00407000
    lbu  a5, 3(t0)
    SBST_SIG a5
    li   t0, 0x00408000
    lw   a5, 0(t0)
    SBST_SIG a5
    lw   a5, 0(a7)              /* the first page again */
    SBST_SIG a5
    sfence.vma a7, zero         /* flush that page only */
    lw   a5, 0(a7)              /* miss again */
    SBST_SIG a5
    SBST_PRIV_EXIT

    li   a2, 0xc0000            /* mstatus.MXR and SUM */
    csrs mstatus, a2
    SBST_PRIV_ENTER 1
    li   t0, 0x00402000
    lw   a5, 0(t0)              /* user page, SUM = 1: readable */
    SBST_SIG a5
    li   t0, 0x00404000
    lw   a5, 0(t0)              /* execute-only, MXR = 1: readable */
    SBST_SIG a5
    SBST_PRIV_EXIT
    csrc mstatus, a2

    csrr a5, satp               /* ASID 1: only the global entry matches */
    li   a2, 1 << 22
    or   a5, a5, a2
    csrw satp, a5
    SBST_PRIV_ENTER 1
    li   t0, 0x00408000
    lw   a5, 0(t0)
    SBST_SIG a5
    li   t0, 0x00401000
    lw   a5, 0(t0)
    SBST_SIG a5
    SBST_PRIV_EXIT

    csrw satp, a6
    sfence.vma
    SBST_TRAP_END
    ret

    SBST_PRIV_HANDLER dtlb_example_handler
SBST_END

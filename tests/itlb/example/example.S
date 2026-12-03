/* Instruction TLB of Sv32 (ifu.\immu.immu .\tlb.tlb ): how a test reaches it.
 * Not a test: every function is used once, with fixed values and no loop.
 *
 * The root page table maps the 4 MiB megapage at 0x80000000 (code, data, stack)
 * to itself and points to a second-level table that maps nine virtual pages from
 * 0x00400000 onto the physical page of a two-instruction snippet (it counts its
 * calls in a1 and jumps back to t0), each with other permissions. In supervisor
 * mode (SBST_PRIV_ENTER, sbst.inc) the routine calls the snippet through each
 * page: executable pages, more pages than the 8 entries of the TLB, a page
 * without X, a user page, a page never accessed (A = 0) and an invalid entry
 * (instruction page faults, mcause 12), sfence.vma of one page; then, with the
 * megapage turned into a user page, the same calls from user mode. An
 * instruction page fault cannot be skipped like a data fault (the instruction is
 * not there), so the test has a handler of its own in front of the one of the
 * kit: it adds mcause to the signature and returns to t0, the caller. Only the
 * count and mcause go into the signature, never an address. */
#include "sbst.inc"

SBST_DATA
    .balign 4096
itlb_example_root: .space 4096
itlb_example_l0:   .space 4096

SBST_BEGIN
    SBST_SIG_INIT
    SBST_TRAP_BEGIN itlb_example_handler
    la   a3, itlb_example_root
    li   a2, 0x200000cf         /* megapage 0x80000000: D A X W R V */
    li   t0, 0x800              /* root[0x200] */
    add  a4, a3, t0
    sw   a2, 0(a4)
    la   a5, itlb_example_l0
    srli a2, a5, 12
    slli a2, a2, 10
    ori  a2, a2, 0x01           /* root[1]: pointer to the second level */
    sw   a2, 4(a3)
    la   a7, itlb_example_snippet
    srli a2, a7, 12
    slli a2, a2, 10             /* PPN of the page of the snippet */
    ori  a6, a2, 0x49           /* 0x00400000: A X V */
    sw   a6, 0(a5)
    ori  a6, a2, 0xc7           /* 0x00401000: D A W R V, no X */
    sw   a6, 4(a5)
    ori  a6, a2, 0x59           /* 0x00402000: A U X V, user page */
    sw   a6, 8(a5)
    ori  a6, a2, 0x09           /* 0x00403000: X V, A = 0 */
    sw   a6, 12(a5)
                                /* 0x00404000: left at 0, invalid */
    ori  a6, a2, 0x4b           /* 0x00405000-0x00408000: A X R V */
    sw   a6, 20(a5)
    sw   a6, 24(a5)
    sw   a6, 28(a5)
    sw   a6, 32(a5)
    slli a7, a7, 20             /* virtual address of the snippet in the first page */
    srli a7, a7, 20
    li   a2, 0x00400000
    or   a7, a7, a2
    csrr a6, satp               /* as found (0, bare): restored at the end */
    srli a2, a3, 12
    li   a5, 0x80000000         /* MODE = Sv32, ASID 0 */
    or   a2, a2, a5
    csrw satp, a2
    sfence.vma
    li   a1, 0
    li   t1, 0x1000

    SBST_PRIV_ENTER 1
    jalr t0, 0(a7)              /* executable: miss, walk, runs */
    add  a2, a7, t1
    jalr t0, 0(a2)              /* no X: mcause 12 */
    add  a2, a2, t1
    jalr t0, 0(a2)              /* user page from supervisor mode: mcause 12 */
    add  a2, a2, t1
    jalr t0, 0(a2)              /* A = 0: mcause 12 */
    add  a2, a2, t1
    jalr t0, 0(a2)              /* invalid: mcause 12 */
    add  a2, a2, t1
    jalr t0, 0(a2)              /* four more pages: past the 8 entries */
    add  a2, a2, t1
    jalr t0, 0(a2)
    add  a2, a2, t1
    jalr t0, 0(a2)
    add  a2, a2, t1
    jalr t0, 0(a2)
    jalr t0, 0(a7)              /* the first page again */
    sfence.vma a7, zero         /* flush that page only */
    jalr t0, 0(a7)              /* miss again */
    SBST_PRIV_EXIT
    SBST_SIG a1

    li   a2, 0x200000df         /* the megapage becomes a user page */
    sw   a2, 0(a4)
    sfence.vma
    SBST_PRIV_ENTER 0
    li   t1, 0x2000
    add  a2, a7, t1
    jalr t0, 0(a2)              /* user page from user mode: runs */
    jalr t0, 0(a7)              /* supervisor page from user mode: mcause 12 */
    SBST_PRIV_EXIT
    SBST_SIG a1

    csrw satp, a6
    sfence.vma
    SBST_TRAP_END
    ret

itlb_example_snippet:
    addi a1, a1, 1
    jr   t0

    .balign 4
itlb_example_handler:
    csrr t3, mcause
    li   t4, 12                 /* instruction page fault? */
    bne  t3, t4, itlb_example_kit
    SBST_SIG t3
    csrw mepc, t0               /* back to the caller of the snippet */
    mret
    SBST_PRIV_HANDLER itlb_example_kit
SBST_END

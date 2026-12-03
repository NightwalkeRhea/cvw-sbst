/* Page table walker and supervisor CSRs (lsu.\hptw.hptw , \priv.priv
 * .csr.\csrs.csrs ): how a test reaches them. Not a test: every function is
 * used once, with fixed values and no loop.
 *
 * In supervisor mode (SBST_PRIV_ENTER, sbst.inc) the routine first writes and
 * reads back the supervisor CSRs of csrs (sscratch, stvec, sepc, scause, stval,
 * senvcfg; saved first, restored at the end), then makes the walker go through
 * page tables of every shape: a leaf in the second level (4 KiB page), a leaf
 * in the root (4 MiB megapage), and the walks that end in a page fault, each a
 * different check of the walker: a misaligned megapage, a leaf with W and no R
 * (reserved), an invalid root entry, a pointer where the last level must have a
 * leaf, and a store to a page with D = 0 (this core does not set A and D in
 * hardware). Faults are added to the signature by the handler of the kit
 * (mcause 13 and 15); data and CSR values go in too, never an address. */
#include "sbst.inc"

SBST_DATA
    .balign 4096
ptw_example_root: .space 4096
ptw_example_l0:   .space 4096
ptw_example_page: .word 0x13579bdf
    .space 4092

SBST_BEGIN
    SBST_SIG_INIT
    SBST_TRAP_BEGIN ptw_example_handler
    addi sp, sp, -32            /* supervisor CSRs, as found */
    csrr t0, sscratch
    sw   t0, 0(sp)
    csrr t0, stvec
    sw   t0, 4(sp)
    csrr t0, sepc
    sw   t0, 8(sp)
    csrr t0, scause
    sw   t0, 12(sp)
    csrr t0, stval
    sw   t0, 16(sp)
    csrr t0, senvcfg
    sw   t0, 20(sp)

    la   a1, ptw_example_root
    li   a2, 0x200000cf         /* root[0x200]: megapage 0x80000000, D A X W R V */
    li   t0, 0x800
    add  t0, a1, t0
    sw   a2, 0(t0)
    la   a3, ptw_example_l0
    srli a2, a3, 12
    slli a2, a2, 10
    ori  a2, a2, 0x01           /* root[1] (0x00400000): pointer to the second level */
    sw   a2, 4(a1)
    li   a2, 0x200000c7         /* root[2] (0x00800000): megapage 0x80000000, D A W R V */
    sw   a2, 8(a1)
    la   a4, ptw_example_page
    srli a2, a4, 12
    slli a2, a2, 10             /* PPN of the data page, in place in a PTE */
    ori  a5, a2, 0xc7           /* root[3] (0x00c00000): leaf on a 4 KiB page, */
    sw   a5, 12(a1)             /* a misaligned megapage */
    ori  a5, a2, 0xc5           /* root[4] (0x01000000): D A W V, no R: reserved */
    sw   a5, 16(a1)
                                /* root[5] (0x01400000): left at 0, invalid */
    ori  a5, a2, 0xc7           /* l0[0] (0x00400000): D A W R V */
    sw   a5, 0(a3)
    ori  a5, a2, 0x01           /* l0[1] (0x00401000): a pointer in the last level */
    sw   a5, 4(a3)
    ori  a5, a2, 0x47           /* l0[2] (0x00402000): A W R V, D = 0 */
    sw   a5, 8(a3)
    li   t0, 0x80000000         /* virtual address of the data page in the megapage */
    sub  a4, a4, t0             /* at 0x00800000 */
    li   t0, 0x00800000
    add  a4, a4, t0
    csrr a6, satp               /* as found (0, bare): restored at the end */
    srli a2, a1, 12
    li   a5, 0x80000000         /* MODE = Sv32, ASID 0 */
    or   a2, a2, a5
    csrw satp, a2
    sfence.vma
    li   a7, 0x00400000

    SBST_PRIV_ENTER 1
    li   a2, 0x5a5aa5a5
    csrw sscratch, a2
    csrr a5, sscratch
    SBST_SIG a5
    li   a2, 0x00000103         /* stvec: direct mode only, low bits cleared */
    csrw stvec, a2
    csrr a5, stvec
    SBST_SIG a5
    li   a2, 0x00000aaf         /* sepc: instruction alignment */
    csrw sepc, a2
    csrr a5, sepc
    SBST_SIG a5
    li   a2, 0x8000000d
    csrw scause, a2
    csrr a5, scause
    SBST_SIG a5
    li   a2, 0x0f0f0f0f
    csrw stval, a2
    csrr a5, stval
    SBST_SIG a5
    li   a2, -1
    csrw senvcfg, a2            /* only the implemented bits stay */
    csrr a5, senvcfg
    SBST_SIG a5
    csrw senvcfg, zero

    lw   a5, 0(a7)              /* two-level walk to a 4 KiB page */
    SBST_SIG a5
    lw   a5, 0(a4)              /* one-level walk to a megapage */
    SBST_SIG a5
    li   t0, 0x00c00000
    lw   a5, 0(t0)              /* misaligned megapage: mcause 13 */
    li   t0, 0x01000000
    lw   a5, 0(t0)              /* W without R: mcause 13 */
    li   t0, 0x01400000
    lw   a5, 0(t0)              /* invalid root entry: mcause 13 */
    li   t0, 0x00401000
    lw   a5, 0(t0)              /* pointer in the last level: mcause 13 */
    li   t0, 0x00402000
    lw   a5, 0(t0)              /* D = 0, load: allowed */
    SBST_SIG a5
    li   t0, 0x00402000
    sw   a5, 0(t0)              /* D = 0, store: mcause 15 */
    SBST_PRIV_EXIT

    csrw satp, a6
    sfence.vma
    lw   t0, 0(sp)
    csrw sscratch, t0
    lw   t0, 4(sp)
    csrw stvec, t0
    lw   t0, 8(sp)
    csrw sepc, t0
    lw   t0, 12(sp)
    csrw scause, t0
    lw   t0, 16(sp)
    csrw stval, t0
    lw   t0, 20(sp)
    csrw senvcfg, t0
    addi sp, sp, 32
    SBST_TRAP_END
    ret

    SBST_PRIV_HANDLER ptw_example_handler
SBST_END

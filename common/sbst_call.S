/* uint32_t sbst_call(uint32_t (*run)(void), uint32_t mark, uint32_t *status)
 *
 * Runs one test routine for main.c and checks the rules of CONTRIBUTING.md
 * ("Rules for test routines") that can be checked from outside:
 *   - sp, gp, tp and s0-s11 as found: s0-s11 hold known values during the test;
 *   - mtvec, mie and the MIE and MPRV bits of mstatus as found.
 * A broken rule sets SBST_BAD_REGISTERS or SBST_BAD_CSRS in *status, and the
 * register or CSR is restored so that the next tests run as usual.
 *
 * The routine starts with a0-a7 and t0-t6 at zero, whatever ran before it: its
 * signature cannot depend on the other tests.
 *
 * Before the call, mark (1 for the first test, 2 for the second...) is stored in
 * sbst_mark; after the return, 0 is stored there. The two stores delimit the test
 * on the bus and in the testbench's stores.log: scripts/sbst.py counts the cycles
 * between them.
 */
#define SBST_BAD_REGISTERS 2
#define SBST_BAD_CSRS      4
#define CANARY             0x5ca1ab00
#define MSTATUS_CHECKED    0x00020008   /* MIE (bit 3) and MPRV (bit 17) */
#define FRAME              80

    .section .text.sbst_call, "ax"
    .balign 4
    .globl sbst_call
    .type sbst_call, @function
sbst_call:
    addi sp, sp, -FRAME
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    sw   s1, 8(sp)
    sw   s2, 12(sp)
    sw   s3, 16(sp)
    sw   s4, 20(sp)
    sw   s5, 24(sp)
    sw   s6, 28(sp)
    sw   s7, 32(sp)
    sw   s8, 36(sp)
    sw   s9, 40(sp)
    sw   s10, 44(sp)
    sw   s11, 48(sp)
    sw   a2, 52(sp)                 /* status pointer */
    csrr t0, mtvec
    sw   t0, 56(sp)
    csrr t0, mie
    sw   t0, 60(sp)
    csrr t0, mstatus
    li   t1, MSTATUS_CHECKED
    and  t0, t0, t1
    sw   t0, 64(sp)
    la   t0, sbst_saved
    sw   sp, 0(t0)
    sw   gp, 4(t0)
    sw   tp, 8(t0)

    .irp n, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11
    li   s\n, CANARY + \n
    .endr

    mv   ra, a0                     /* routine */
    mv   t1, a1                     /* mark */
    la   t0, sbst_mark
    .irp r, a0, a1, a2, a3, a4, a5, a6, a7, t2, t3, t4, t5, t6
    li   \r, 0
    .endr
    sw   t1, 0(t0)                  /* the test starts */
    li   t0, 0
    li   t1, 0
    jalr ra, 0(ra)
    la   t0, sbst_mark
    sw   zero, 0(t0)                /* the test has returned */

    li   t3, 0                      /* status */
    la   t0, sbst_saved
    lw   t1, 0(t0)
    beq  sp, t1, 1f
    mv   sp, t1
    ori  t3, t3, SBST_BAD_REGISTERS
1:  lw   t1, 4(t0)
    beq  gp, t1, 1f
    mv   gp, t1
    ori  t3, t3, SBST_BAD_REGISTERS
1:  lw   t1, 8(t0)
    beq  tp, t1, 1f
    mv   tp, t1
    ori  t3, t3, SBST_BAD_REGISTERS
1:
    .irp n, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11
    li   t1, CANARY + \n
    beq  s\n, t1, 1f
    ori  t3, t3, SBST_BAD_REGISTERS
1:
    .endr

    lw   t2, 56(sp)
    csrr t1, mtvec
    beq  t1, t2, 1f
    csrw mtvec, t2
    ori  t3, t3, SBST_BAD_CSRS
1:  lw   t2, 60(sp)
    csrr t1, mie
    beq  t1, t2, 1f
    csrw mie, t2
    ori  t3, t3, SBST_BAD_CSRS
1:  lw   t2, 64(sp)
    li   t4, MSTATUS_CHECKED
    csrr t1, mstatus
    and  t1, t1, t4
    beq  t1, t2, 1f
    csrc mstatus, t4
    csrs mstatus, t2
    ori  t3, t3, SBST_BAD_CSRS
1:  lw   t1, 52(sp)
    sw   t3, 0(t1)

    lw   ra, 0(sp)
    lw   s0, 4(sp)
    lw   s1, 8(sp)
    lw   s2, 12(sp)
    lw   s3, 16(sp)
    lw   s4, 20(sp)
    lw   s5, 24(sp)
    lw   s6, 28(sp)
    lw   s7, 32(sp)
    lw   s8, 36(sp)
    lw   s9, 40(sp)
    lw   s10, 44(sp)
    lw   s11, 48(sp)
    addi sp, sp, FRAME
    ret
    .size sbst_call, . - sbst_call

    .section .data.sbst_call, "aw"
    .balign 4
    .globl sbst_mark
sbst_mark:  .word 0                 /* index of the running test, 0 between tests */
sbst_saved: .word 0, 0, 0           /* sp, gp, tp before the test */

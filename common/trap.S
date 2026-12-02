/* Default trap handler (mtvec, direct mode), installed by crt0.S.
 *
 * The suite expects no trap. A test that uses traps installs its own handler and
 * restores mtvec before returning (CONTRIBUTING.md). On any other trap this
 * handler stores mcause, mepc and mtval in sbst_trap, then ends the program with
 * exit status 0x100 + mcause[7:0]: the testbench prints
 * "CVW FAIL: exit mailbox=<(status << 1) | 1>", and scripts/sbst.py names the cause.
 */
    .section .vectors, "ax"
    .balign 4
    .globl sbst_trap_handler
    .type sbst_trap_handler, @function
sbst_trap_handler:
    la   t0, sbst_trap
    csrr t1, mcause
    sw   t1, 0(t0)
    csrr t1, mepc
    sw   t1, 4(t0)
    csrr t1, mtval
    sw   t1, 8(t0)
    csrr a0, mcause
    andi a0, a0, 0xff
    ori  a0, a0, 0x100
    tail _exit
    .size sbst_trap_handler, . - sbst_trap_handler

    .section .data.sbst_trap, "aw"
    .balign 4
    .globl sbst_trap
sbst_trap: .word 0, 0, 0            /* mcause, mepc, mtval of an unexpected trap */

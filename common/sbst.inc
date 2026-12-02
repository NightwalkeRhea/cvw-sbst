/* sbst.inc: macros for the test routines of the suite.
 *
 * Every test starts with
 *
 *     #include "sbst.inc"
 *
 *     SBST_BEGIN
 *         ...                 the routine: signature in a0, then ret
 *     SBST_END
 *
 * The Makefile compiles each test with three definitions:
 *     SBST_NAME        <module>_<test>, from the folder tests/<module>/<test>/
 *     SBST_MAX_CYCLES  MAX_CYCLES of its test.mk
 *     SBST_GOLDEN      expected signature, from golden_<config>.inc (0 while recording)
 *
 * SBST_BEGIN registers the test: it writes a descriptor (struct sbst_test in
 * sbst.h) into the section .sbst_tests.<name>, which the linker script collects
 * sorted by name. No central list of tests exists, and none has to be edited.
 * The rules a routine must follow are in CONTRIBUTING.md.
 */
#ifndef SBST_INC
#define SBST_INC

#if !defined(SBST_NAME) || !defined(SBST_MAX_CYCLES) || !defined(SBST_GOLDEN)
#error "Build the tests with the Makefile of the suite (SBST_NAME, SBST_MAX_CYCLES, SBST_GOLDEN)"
#endif

.macro SBST_BEGIN_ name, max_cycles, golden
    .section .sbst_tests.\name, "a"
    .balign 4
    .globl __sbst_desc_\name
__sbst_desc_\name:
    .word __sbst_name_\name
    .word \name
    .word \golden
    .word \max_cycles
    .section .rodata.sbst_name.\name, "a"
__sbst_name_\name:
    .asciz "\name"
    .section .text.sbst.\name, "ax"
    .balign 4
    .globl \name
    .type \name, @function
\name:
.endm

.macro SBST_END_ name
    .size \name, . - \name
.endm

/* Sections of the test. Write only into your own data section (and the stack). */
.macro SBST_TEXT_ name
    .section .text.sbst.\name, "ax"
.endm
.macro SBST_DATA_ name
    .section .TEST_DATA.\name, "aw"
    .balign 4
.endm
.macro SBST_RODATA_ name
    .section .TEST_RODATA.\name, "a"
    .balign 4
.endm

#define SBST_BEGIN  SBST_BEGIN_ SBST_NAME, SBST_MAX_CYCLES, SBST_GOLDEN
#define SBST_END    SBST_END_ SBST_NAME
#define SBST_TEXT   SBST_TEXT_ SBST_NAME
#define SBST_DATA   SBST_DATA_ SBST_NAME
#define SBST_RODATA SBST_RODATA_ SBST_NAME

/* Signature: a software MISR in a0, as in Lab 6 (OBSERVE = 3).
 *   SBST_SIG_INIT              a0 = 0
 *   SBST_SIG reg[, t1, t2]     a0 = rotate_left(a0, 1) XOR reg
 * The rotation keeps an error in one result from cancelling an error in the same
 * bit of another result, which a plain XOR would allow. SBST_SIG clobbers t1 and
 * t2 (default t5 and t6); reg must be neither of them, nor a0.
 */
.macro SBST_SIG_INIT
    li   a0, 0
.endm

.macro SBST_SIG reg, t1=t5, t2=t6
    slli \t1, a0, 1
    srli \t2, a0, 31
    or   a0, \t1, \t2
    xor  a0, a0, \reg
.endm

#endif

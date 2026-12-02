/* sbst.h: data shared by main.c, sbst_call.S and scripts/sbst.py. */
#ifndef SBST_H
#define SBST_H

#include <stdint.h>
#include "cvw_config.h"     /* CVW_<PARAMETER> of the configuration (Makefile) */

/* Descriptor of a test, written by SBST_BEGIN (sbst.inc) into the section
   .sbst_tests.<name>; common/link.ld collects the descriptors sorted by name
   between __sbst_tests_start and __sbst_tests_end. */
struct sbst_test {
    const char *name;
    uint32_t (*run)(void);
    uint32_t golden;          /* expected signature */
    uint32_t max_cycles;      /* declared in test.mk; checked by scripts/sbst.py */
};

/* One record per test, in execution order, written by main.c after the test.
   The two stores put the signature and the status on the bus. */
struct sbst_result {
    uint32_t signature;
    uint32_t status;          /* 0 or a combination of the flags below */
};

#define SBST_BAD_SIGNATURE 1u /* signature differs from the expected one */
#define SBST_BAD_REGISTERS 2u /* sp, gp, tp or s0-s11 changed (sbst_call.S) */
#define SBST_BAD_CSRS      4u /* mtvec, mie or mstatus.MIE/MPRV changed (sbst_call.S) */

extern const struct sbst_test __sbst_tests_start[], __sbst_tests_end[];
extern volatile struct sbst_result sbst_results[];

/* Runs one test; returns its signature and writes the SBST_BAD_REGISTERS and
   SBST_BAD_CSRS flags into *status. mark (1, 2, ...) is the index of the test. */
uint32_t sbst_call(uint32_t (*run)(void), uint32_t mark, uint32_t *status);

#endif

/* main.c: scheduler of the suite.
 *
 * Runs every test of the program once, in order of name, through sbst_call
 * (common/sbst_call.S), which also checks the calling convention. For each test it
 * stores the signature and the status in sbst_results, then compares the signature
 * with the expected one. The return value is the number of failed tests: crt0.S
 * passes it to the testbench, which prints CVW PASS only when it is 0.
 *
 * Tests are not listed here. SBST_BEGIN (common/sbst.inc) puts a descriptor of each
 * test into the linker section .sbst_tests; the Makefile links only the tests whose
 * REQUIRES the configuration PROVIDES.
 *
 * Built with SBST_RECORD (make golden), the expected signatures are not compared:
 * the program only records them for scripts/sbst.py.
 */
#include "sbst.h"

int main(void)
{
    const struct sbst_test *test;
    uint32_t index = 0;
    int failures = 0;

    for (test = __sbst_tests_start; test < __sbst_tests_end; test++, index++) {
        uint32_t status = 0;
        uint32_t signature = sbst_call(test->run, index + 1, &status);
#ifndef SBST_RECORD
        if (signature != test->golden)
            status |= SBST_BAD_SIGNATURE;
#endif
        sbst_results[index].signature = signature;
        sbst_results[index].status = status;
        if (status != 0)
            failures++;
    }
    return failures;
}

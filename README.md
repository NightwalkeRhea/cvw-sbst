# cvw-sbst

Software-based self-test (SBST) programs for [CORE-V Wally](https://github.com/openhwgroup/cvw)
(CVW), a RISC-V core, with the flow to grade them by fault simulation.

Each test is a short assembly routine that exercises one module of the core (the
ALU, the multiplier, the CSRs...) and compacts what it computes into a 32-bit
signature. A small scheduler, `main.c`, runs every test, saves each signature and
compares it with the expected one. A fault in the module that changes a signature,
or what the core puts on its bus, is detected. Fault coverage is measured with
Z01X on the synthesized netlist of the core.

The suite is developed in the *Testing and Fault Tolerance* course at Politecnico
di Torino: work is organized as issues, one per module, and arrives as pull
requests. See [`CONTRIBUTING.md`](CONTRIBUTING.md) for how to work on a task and
[`GRADING.md`](GRADING.md) for how contributions are evaluated.

> **Draft.** The structure of this repository is still being defined.

## Requirements

- The CVW fork [`cad-polito-it/cvw`](https://github.com/cad-polito-it/cvw), branch
  `tft_sbst`: synthesis, simulation and fault simulation of the course
  configurations (see its `README_tft_lab.md`).
- Questa, Design Compiler and Z01X on `PATH`; a RISC-V GCC with the `rv32` multilib
  (the CVW flow finds the course toolchain); Python 3.6 or later; GNU make.
- The Nangate45 Open Cell Library, which is not redistributed:
  `NangateOpenCellLibrary_typical.db` and `NangateOpenCellLibrary.v` in `lib/` of CVW.

## First steps

The suite lives inside a CVW checkout, which it finds as its parent folder
(override with `CVW=<path>`).

```bash
git clone --branch tft_sbst https://github.com/cad-polito-it/cvw.git
cd cvw
cp <folder with the Nangate files>/NangateOpenCellLibrary* lib/
git clone https://github.com/cad-polito-it/cvw-sbst.git
cd cvw-sbst
git config core.hooksPath scripts/hooks     # checks every commit (CONTRIBUTING.md)
```

Then, for the base configuration (the core of the lab: RV32I + Zicsr):

```bash
make list CONFIG=base     # which tests exist and which run on this configuration
make synth CONFIG=base    # synthesize the core once (a few minutes): gate/syn_polito_rv32e/
make rtl CONFIG=base      # build the program and simulate it on the RTL
make gate CONFIG=base     # the same on the netlist; also records the trace for Z01X
make fault CONFIG=base    # Z01X on the ALU (faults/alu.sff)
```

`make rtl` and `make gate` end with a report of every test:

```console
Configuration base (syn_polito_rv32e), gate run: .../run/syn_polito_rv32e/questa/gate/<time>
test                         signature   expected     cycles     max  result
alu/adder                    0x64a24347  0x64a24347      660     800  ok
alu/shifter                  0x854330cc  0x854330cc     1140    1400  ok
Whole program: CVW PASS cycles=3430. Cycles of a test: between its start and end marks (sbst_call.S).
```

The configuration with the M extension works the same way, with one more test:

```bash
make synth CONFIG=m
make gate CONFIG=m
make fault CONFIG=m FAULTS=faults/mdu.sff   # the multiply/divide unit
```

To work on a few tests only, add `TESTS="alu/adder"` to any command.

## Configurations

| `CONFIG` | Core | Name in CVW | Tests that run |
|---|---|---|---|
| `base` | RV32I + Zicsr, user mode, no caches, no PMP | `syn_polito_rv32e` | those with an empty `REQUIRES` |
| `m` | `base` + M (multiply and divide) | `syn_polito_rv32im` | also those that require `m` |

Each configuration is a file `configs/<config>.mk`: the name of the derivative in
CVW, the `-march` of the compiler and the extensions it `PROVIDES`. A test
declares what it `REQUIRES` in its `test.mk`; the Makefile builds, for a
configuration, only the tests whose requirements it provides. A configuration is
synthesized from CVW's `config/derivlist_polito.txt`, which also rejects
parameter combinations known to break the flow.

## Layout

```text
cvw-sbst/
├── main.c                     scheduler: runs the tests, saves and checks the signatures
├── common/                    startup, trap handler, linker script, macros (sbst.inc)
├── configs/<config>.mk        one file per configuration
├── faults/<module>.sff        fault lists of the modules (Z01X)
├── tests/<module>/<test>/
│   ├── <test>.S               the routine
│   ├── test.mk                REQUIRES and MAX_CYCLES
│   ├── golden_<config>.inc    expected signature, written by `make golden`
│   └── README.md              idea of the test and its results
└── scripts/                   sbst.py (reports, expected signatures), check.sh and git hooks
```

Results stay in the CVW checkout, in `run/<CVW name>/` (simulations, Z01X runs,
syntheses), and in `build/<config>/` of the suite (program, `results_rtl.json`,
`results_gate.json`). Neither is versioned.

## How a test is written

```asm
#include "sbst.inc"
#include "vectors.inc"          /* the operands, in SBST_RODATA */

SBST_BEGIN                      /* registers the test: no list to edit */
    la   t0, add_vectors
    la   t1, add_vectors_end
    SBST_SIG_INIT               /* signature in a0 */
1:  beq  t0, t1, 2f
    lw   a1, 0(t0)
    lw   a2, 4(t0)
    add  a3, a1, a2
    SBST_SIG a3                 /* a0 = rotate_left(a0, 1) XOR a3 */
    addi t0, t0, 8
    j    1b
2:  ret
SBST_END
```

The rules a routine must follow (registers, CSRs, memory, duration) and how to add
a test are in [`CONTRIBUTING.md`](CONTRIBUTING.md).

## License

[Apache License 2.0](LICENSE). Contributions are accepted under the same license.

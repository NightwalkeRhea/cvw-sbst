# When a test does not pass

A list of checks, in the order that usually finds the problem fastest. Work on
one test at a time (`TESTS=<task>/<test>`) until it passes alone.

## 1. RTL first, then gate level

`make rtl` is fast and has no unknown values from the netlist: make the test pass
there first. Run `make gate` only after a clean RTL run; a test that fails on
both has a bug in the routine, not in the netlist.

## 2. Read the report

`make rtl` and `make gate` end with one line per test:

| Column | What it tells you |
|---|---|
| `signature` | what the routine returned in `a0`; `-` if the test never finished |
| `expected` | the signature of `golden_<config>.inc`; `(recording)` during `make golden` |
| `cycles` | between the start and the end mark of the test |
| `result` | `ok`, or what went wrong |

What goes wrong, and where to look:

- **`wrong signature`**: the routine computed something else. If you changed the
  routine on purpose, record the new signature with `make golden`; if not, the
  routine depends on something that changes (see 4 and 5).
- **`registers not preserved`**: the routine left `sp`, `gp`, `tp`, `ra` or
  `s0`–`s11` different from how it found them (CONTRIBUTING.md, "Rules for test
  routines").
- **`CSRs not restored`**: `mtvec`, `mie` or the `MIE`/`MPRV` bits of `mstatus`
  changed.
- **`longer than MAX_CYCLES`**: the test is slower than it declares in `test.mk`.
- **`did not complete`**: the program stopped inside this test. Look at the
  lines below the table: an **unexpected trap** is reported with its cause
  (`mcause`, for example illegal instruction or load access fault) and the
  address of the instruction (`mepc`); `Whole program:` gives the message of the
  testbench (`CVW TIMEOUT`, `Address outside configured RAM`...).

The same data are in `build/<config>/results_rtl.json` and `results_gate.json`.

## 3. The program next to its stores

Two files tell you what the core did:

- `build/<config>/sbst.objdump`: the program, disassembled, with addresses;
- `stores.log` in the folder of the run (the report prints it on its first
  line): every store on the bus, with address, data, byte mask and clock cycle.

The scheduler writes the number of the test into `sbst_mark` before calling it
and 0 after the return, then the signature and the status into `sbst_results`
(addresses in `build/<config>/sbst.symbols`). Between the two marks, every store
belongs to your test: compare them with what you expect, in order. A store that
is missing tells you where the routine left its path.

## 4. The test alone

`make rtl TESTS=<task>/<test>` runs your test without the others;
`make isolation` runs every test alone, one after the other. A test that passes
alone and fails with the others (or the opposite) depends on something another
test leaves behind: a register it reads before writing, a data word outside its
own section, the order of the tests. Every test starts with `a0`–`a7` and
`t0`–`t6` at zero; nothing else is guaranteed.

## 5. Passes on the RTL, fails at gate level

Before thinking of a bug in the netlist, look for a value read before it is
written: a stack slot, a word of memory outside your data section, a register of
the core with no reset. At gate level such a value is unknown (X), and an X
reaching the bus or a branch stops the simulation or changes the result. Write
every location before reading it.

## 6. Waveforms

`make rtl-gui` and `make gate-gui` (with the usual `CONFIG` and `TESTS`) open
the run in the Questa GUI with the waveforms of the lab flow (`testbench/waves.tcl`
of CVW, the same as in Lab 6: the AHB bus, the PC and more). Find the start
of your test from the cycle of its mark in `stores.log`.

`DO=<file>` runs a Questa do-file before the simulation, with `make rtl`,
`make gate` and their `-gui` forms: for example a `force` that injects a fault
(see [coverage.md](coverage.md)). A run with a do-file is never graded by Z01X.

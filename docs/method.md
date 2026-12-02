# Working method, ideas and tools

Hints on how to work, not solutions: the method of your task is yours to find.

## Work in steps

- **One routine at a time.** Add or change one thing, then measure it. A change
  whose effect you did not measure cannot be explained in the README.
- **Measure after every change**: `make gate` and `make fault` with
  `TESTS=<task>/<test>`, so that Z01X grades only your test, on the fault list of
  your task.
- **One line per attempt in the issue** (CONTRIBUTING.md, "Reporting results"),
  including the attempts that did not improve the coverage, with the reason.
- **Short programs first.** The time of Z01X grows with the number of cycles of
  the program and with the number of faults. Find what works on a short routine,
  then extend it; compare with the baselines at the same number of cycles.
- **Keep the scripts.** If a script generates your routine or its data, it is
  part of the test: it goes into the test folder, with the command that
  regenerates the files (CONTRIBUTING.md, "What a pull request contains").

## Ideas

Starting points from the course; which one fits your module is part of the task.

- **Deterministic patterns for regular structures.** Arrays of identical cells
  (a register file, the bits of an adder, the slices of a multiplier, the rows of
  a table) are tested by a few regular patterns that walk through all of them,
  with the same reasoning as March tests for memories.
- **ATPG on the module, with functional constraints.** Generate patterns for the
  module alone with an ATPG, constrained to the values that instructions can
  produce at its inputs, then turn each pattern into instructions: this is the
  optional part of Lab 6 for the adder. It works where the inputs of the module
  are close to the operands of an instruction.
- **Pseudo-random operands from an LFSR in software.** An LFSR written in a few
  instructions (Lab 5) produces many operands with no table in memory; it
  trades memory for cycles, and leaves the faults that random patterns miss.
- **Generators in Python.** A script that writes the routine or its tables (a
  sequence of instructions, the operands that excite a given block) lets you
  try many variants quickly. Deliver it in the test folder.

## Optional tools

**Byron** ([cad-polito-it/byron](https://github.com/cad-polito-it/byron)), the
successor of MicroGP, is an evolutionary generator of programs: it evolves a
population of programs towards a goal, here the coverage of your task. It is
distributed under the Apache 2.0 license and installed with `pip install byron`
(Python 3.10 or later); the version on PyPI is an alpha (0.8a1.dev67, July 2026).

**Mind the cost.** Every program that Byron evaluates is compiled, simulated at
gate level and graded by Z01X: on the ALU one such evaluation takes from about
half a minute to a minute and a half, and an evolution needs many of them. The
licenses of the tools are shared by everyone in the course. Use it on short
programs, with a budget decided in advance, and never as a substitute for
understanding what the module needs.

## Use of AI tools

Allowed. If you use them, the README of the test says which tool and for which
steps, how you reached the algorithm (prompts, a loop between the tool and the
fault simulation, something else), and what you checked yourselves
(CONTRIBUTING.md, "Adding a test").

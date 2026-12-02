# Contributing to cvw-sbst

Everything in this repository is in English: code, comments, issues, pull requests,
commit messages and reviews. The repository is public, with its whole history:
whatever you write here can be read by anyone, for good.

## Workflow

1. **Get a task.** Every task is an issue, opened by the maintainers from the
   *Task* template: target module, configuration, fault list, baseline numbers and
   what "done" means. To be assigned a task, a member of the group comments on its
   issue; the maintainers then assign it.
2. **Fork and branch.** Work in your fork, on a branch named `test/<issue>-<slug>`
   (for example `test/12-csr-mstatus`). Enable the checks once per clone:
   `git config core.hooksPath scripts/hooks`.
3. **Keep the issue alive.** Write partial results, doubts and questions in the
   issue, as they come: answers stay there for everyone. Report every attempt on
   one line (see "Reporting results"), including those that did not improve the
   coverage, with the reason: a negative result is a result.
4. **Open a pull request** from your branch, as a draft, with `Closes #<issue>`.
   Mark it ready when the checklist of the template is complete.
5. **Review.** The maintainers rebuild and rerun your tests, then comment. Answer
   on the same branch, with a fix or a reason in the thread. Comments are about
   the code and the numbers only.
6. **Merge.** Only maintainers merge, with a squash: one commit per pull request.

A pull request adds files only inside your test folders (`tests/<module>/<test>/`).
If you need anything else (a fault list, a configuration, a change to `common/` or
to the flow), ask in the issue first: it will be a separate pull request.

## Adding a test

1. Create `tests/<module>/<test>/`: `<module>` is the target module, lower case
   letters and digits (`alu`, `mdu`, `csr`); `<test>` is lower case letters, digits
   and `_`. The program calls the test `<module>_<test>`.
2. Write `<test>.S` (start from `tests/alu/adder/adder.S`), its data files if any,
   and `test.mk`:

   ```make
   # Extensions the test needs besides RV32I (matched against PROVIDES in configs/*.mk).
   REQUIRES = m
   # Maximum duration declared by the test, in clock cycles (checked by make report).
   MAX_CYCLES = 4000
   ```

3. Record its expected signature on every configuration where it runs:
   `make golden CONFIG=<config> TESTS=<module>/<test>`. This writes
   `golden_<config>.inc` from an RTL simulation, then checks it with a second one.
   Never write or edit these files by hand.
4. Check it: `make gate CONFIG=<config>` (all tests together must pass),
   `make isolation CONFIG=<config>` (each test alone must pass too), and
   `make fault` with the fault list of your module.
5. Write `README.md`: the idea of the test, what it targets and why, and the table
   of its results (cycles, coverage, baseline).

## Rules for test routines

A test is a function called by `main.c` with the RISC-V calling convention. The
same rules make a self-test usable in the field, next to an application.

| Rule | Checked by |
|---|---|
| Return the signature in `a0`, built with `SBST_SIG_INIT` and `SBST_SIG` (rotate and XOR); another compaction must be motivated in the issue | review |
| Leave `sp`, `gp`, `tp`, `ra` and `s0`–`s11` as found (save and restore what you use) | `sbst_call.S`: status `registers not preserved` |
| Restore any CSR you change (`mtvec`, `mstatus`, `mie`, ...); remove any trap handler you install | `sbst_call.S` for `mtvec`, `mie`, `mstatus.MIE/MPRV`: status `CSRs not restored`; review for the others |
| Write only into your own data section (`SBST_DATA`) and the stack | review |
| Do not depend on other tests or on their order: the same signature alone and with the others | `make isolation`; every test starts with `a0`–`a7` and `t0`–`t6` at zero |
| Stay within your declared `MAX_CYCLES` | `make report` |
| Do not trap unless the test installs its own handler | `common/trap.S` ends the program and the report names the cause |

## Reporting results

In the issue, one line per attempt:

| Commit | Configuration | Tests | Cycles | Fault list | Coverage | Note |
|---|---|---|---|---|---|---|
| `abc1234` | `base` | `alu/adder`, `alu/shifter` | 660 + 1140 | `faults/alu.sff` | 94.41 % | the model tests: 16 random pairs each |

Cycles come from `make report`; coverage from `make fault` (the `Test Coverage`
line). Numbers must be reproducible: the maintainers rerun every pull request
from its commit, and numbers that cannot be reproduced do not count.

## What never goes in

- Netlists, cell libraries (Nangate45 included), simulation traces (`.vcd`,
  `.evcd`, `.wlf`), tool logs, build products: they stay in `build/` and in the
  `run/` and `gate/` folders of CVW, which are not versioned.
- Text copied from the output or the manuals of commercial tools: summarize the
  numbers instead.
- Personal data: names, student numbers, e-mail addresses, grades. Your GitHub
  username is the only identity this repository needs.

`scripts/check.sh` (run by the git hooks, and by the maintainers on every pull
request) rejects the files of the first kind.

## Commits

Messages and pull request titles follow `type(module): summary`, in the imperative
mood: `test(alu): cover the carry chain with walking ones`. Types: `test` (a test),
`fix`, `docs`, `flow` (Makefile, scripts, `common/`), `config`.

## Configurations

The official configurations are those in `configs/`. A group that needs another
one (for instance fewer PMP entries, or a larger branch predictor) asks in its
issue and explains why. If the maintainers agree, the configuration is added with
its own pull request, checked with the whole flow, and from then on it is official
for everyone.

## License of contributions

The suite is distributed under the [Apache License 2.0](LICENSE). By opening a
pull request you agree that your contribution is licensed under the same terms
(Apache 2.0, section 5).

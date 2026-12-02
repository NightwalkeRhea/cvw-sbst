# Grading

> **Draft.** The weights below are still under discussion.

The same rules hold for every group and are known from the start. There is no
single coverage threshold and no ranking on absolute coverage: modules differ too
much in size and difficulty (from about a thousand to almost fifty thousand
faults). A test is judged by how much it improves on a baseline measured on the
same netlist, for the same module.

## Baselines

Before a task starts, its issue publishes these numbers, measured by the
maintainers on the netlist of the task's configuration:

| Number | What it is | What it is for |
|---|---|---|
| N | faults of the module (prime and total) | how large the task is |
| B0 | coverage of the boot code alone | what you get by doing nothing |
| B_bench | coverage of a generic program, the same for everyone, compiled for the configuration | what an ordinary program covers |
| B_rand(n) | coverage of a data-driven loop with n random operands, for a few values of n | what random operands cover (modules with operands only) |

## What a group shows

1. **Coverage against cycles** for its test, next to the random baseline **at the
   same number of cycles** (or next to the generic program, where random operands
   make no sense: CSRs, traps, MMU, PMP, fetch, control).
2. **How much of what the baseline leaves the test recovers**:
   (FC − B) / (100 − B), with FC the coverage of the test and B the baseline. It
   does not depend on the size of the module and does not reward starting from zero.
3. **What remains, and why**: classes of undetected faults, with a few faults
   followed by hand (not excitable by software, not observable, too costly).
4. **That the numbers are reproducible**: the maintainers rerun them with the same
   scripts, from the commit of the pull request.

## Weights

| Item | What is looked at | Weight |
|---|---|---|
| Correctness and reproducibility | builds, passes on RTL and gate level, follows the rules for routines, numbers reproduced | prerequisite: without it nothing else is evaluated |
| Gain over the baseline | points 1 and 2 | 35 % |
| Efficiency | cycles and memory per point of coverage | 15 % |
| Analysis | point 3 | 30 % |
| Work in the repository | issue kept up to date, readable pull request, README of the test | 20 % |

Tasks of different difficulty are balanced by their breadth, written in the issue:
for a small module, two blocks or also the transition faults.

Grades and individual feedback are never written in this repository.

---
name: Task
about: A module to test (opened by the maintainers)
title: "Task: "
labels: ["task"]
---

## Target

- Module and path in the netlist:
- Configuration (`configs/<config>.mk`) and its reference netlist:
- Fault list (`faults/<task>.sff`) and fault model:
- Folder of the tests: `tests/<task>/`
- Example program: `tests/<task>/example/`

## Baselines
<!-- Measured by the maintainers on the reference netlist of the configuration
     (GRADING.md). Coverage is the Test Coverage on prime faults. -->

| N (prime / total) | Example: cycles, coverage | Random (n pairs): cycles, coverage |
|---|---|---|
| | | |

## How to start

1. Run the example on RTL and gate level and grade it: you should get the numbers above.
2. Vary it.
3. Design a method of your own, and compare it with the baselines at the same cycles.

## Done when

- [ ] one or more tests in `tests/<task>/`, following the rules of CONTRIBUTING.md
- [ ] PASS on RTL and gate level, `make isolation` passes, expected signatures recorded
- [ ] coverage against cycles compared with the baselines at the same cycles
- [ ] what remains undetected is classified and explained
- [ ] README.md of each test with its results

## Results
<!-- The group adds one line per attempt (CONTRIBUTING.md, "Reporting results"). -->

| Commit | Configuration | Tests | Cycles | Fault list | Coverage | Note |
|---|---|---|---|---|---|---|

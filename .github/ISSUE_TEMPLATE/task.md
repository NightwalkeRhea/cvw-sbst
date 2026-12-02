---
name: Task
about: A module to test (opened by the maintainers)
title: "Task: "
labels: ["task"]
---

## Target

- Module and path in the netlist:
- Configuration (`configs/<config>.mk`):
- Fault list (`faults/<module>.sff`) and fault model:

## Baselines
<!-- Measured by the maintainers on the netlist of the configuration (GRADING.md). -->

| N (prime / total) | B0 | B_bench | B_rand(n) |
|---|---|---|---|
| | | | |

## Done when

- [ ] one or more tests in `tests/<module>/`, following the rules of CONTRIBUTING.md
- [ ] PASS on RTL and gate level, `make isolation` passes, expected signatures recorded
- [ ] coverage against cycles compared with the baseline at the same cycles
- [ ] what remains undetected is classified and explained
- [ ] README.md of each test with its results

## Results
<!-- The group adds one line per attempt (CONTRIBUTING.md, "Reporting results"). -->

| Commit | Configuration | Tests | Cycles | Fault list | Coverage | Note |
|---|---|---|---|---|---|---|

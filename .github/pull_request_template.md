Closes #

## What changes
<!-- The tests added or changed, and the idea behind them. -->

## Results
<!-- Configuration, tests, cycles (make report), fault list and coverage (make fault),
     measured on the reference netlist of the configuration. -->

| Configuration | Tests | Cycles | Fault list | Coverage | Baseline at the same cycles |
|---|---|---|---|---|---|
| | | | | | |

## Checklist
- [ ] only files inside the test folders of my task `tests/<task>/<test>/`
- [ ] `make gate` passes on every configuration where the tests run
- [ ] `make isolation` passes
- [ ] expected signatures written by `make golden`, not by hand
- [ ] rules for test routines respected (CONTRIBUTING.md), `MAX_CYCLES` declared
- [ ] scripts that generate the tests are in the test folder, and the README gives the command that regenerates them
- [ ] README.md of each test: method, results, what remains and why
- [ ] README.md says whether AI tools were used, which ones, for what, and what we checked ourselves
- [ ] numbers measured on the reference netlist (`Netlist: reference netlist` in the reports)
- [ ] no netlists, logs, traces or personal data (`scripts/check.sh` passes)

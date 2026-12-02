Closes #

## What changes
<!-- The tests added or changed, and the idea behind them. -->

## Results
<!-- Configuration, tests, cycles (make report), fault list and coverage (make fault). -->

| Configuration | Tests | Cycles | Fault list | Coverage | Baseline at the same cycles |
|---|---|---|---|---|---|
| | | | | | |

## Checklist
- [ ] only files inside my test folders `tests/<module>/<test>/`
- [ ] `make gate` passes on every configuration where the tests run
- [ ] `make isolation` passes
- [ ] expected signatures written by `make golden`, not by hand
- [ ] rules for test routines respected (CONTRIBUTING.md), `MAX_CYCLES` declared
- [ ] README.md of each test updated with its results
- [ ] no netlists, logs, traces or personal data (`scripts/check.sh` passes)

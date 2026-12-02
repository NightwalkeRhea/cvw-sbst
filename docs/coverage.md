# Reading the coverage

`make fault` prints three lines from Z01X: the number of faults (prime, then
total), the Test Coverage and the Fault Coverage. Prime faults are the faults
left after collapsing the equivalent ones; the numbers of the issue and of your
README are the Test Coverage on prime faults. This page is about what lies
behind that number.

## What the statuses mean

Z01X gives every fault a two-letter status. The ones you will meet, in short
(the Z01X user guide, "Interpreting Fault Status", has the full table):

| Status | Meaning |
|---|---|
| `DD`, `DT` | detected: at some strobe the faulty core had a known value different from the good one |
| `PD`, `PT` | possibly detected: the good core had a known value, the faulty one an unknown (X) |
| `ND` | not detected: the faulty core never differed from the good one where and when it was observed |
| `UU`, `UT`, `UB`, `UR` | untestable: unused, tied to a constant, blocked by a constant, or masked by another fault |
| `--` | collapsed: equivalent to a prime fault, whose status it shares |

Untestable faults are left out of the Test Coverage. Possibly detected faults
are not counted as detected: do not rely on them.

## Where the undetected faults are

Each Z01X run leaves, in `run/<CVW name>/zoix/<time>/` of CVW:

- `cvw_coverage_hierarchical.sff`: a table with one row per instance, down to
  four levels below the core, with the number of faults of each status. Start
  here: it tells you which block of your module holds the undetected faults (for
  the divider, for example, its negation units against its step logic).
- `cvw_coverage.sff`: every fault with its status and its location (cell and
  pin). `grep ' ND '` lists the undetected ones; group them by instance.

## A fault counts only if its effect is observed

A fault is detected only when its effect reaches the points that Z01X observes:
the outputs of the core on the bus, at every cycle (`zoix/strobe.sv` of the CVW
flow). An error that stays in a register, or that the routine overwrites, is not
detected. In practice an error is observed when it changes a store: the
signature that the scheduler stores at the end of the test, or a store of the
routine itself. Two consequences:

- **fold every result into the signature** (or store it): a result computed and
  dropped detects nothing;
- **the quality of the signature matters**: two errors can cancel in a plain XOR;
  the rotation of `SBST_SIG` makes that much rarer.

## Following one fault by hand

As in Part E of Lab 6, inject a fault with a `force` in a gate-level simulation
and compare the stores with those of a clean run:

```console
$ make gate CONFIG=<config> TESTS=<task>/<test>
$ cp <folder of the run>/stores.log good_stores.log
$ echo 'force -freeze {/cvw_tb/dut/<path of the net>} 0' > inject.do
$ make gate CONFIG=<config> TESTS=<task>/<test> DO=inject.do
$ diff good_stores.log <folder of the new run>/stores.log
```

The braces keep Tcl from reading `[n]` as a command. Then `make gate-gui` with
the same `DO=` shows where the error goes and where it stops. It tells you
whether a fault is not excited (the faulty value never differs from the good
one), not propagated (it differs, but the difference never reaches a store), or
masked by the signature.

## Faults that no program can detect

Some faults cannot be detected by any program running on the core: logic that
software cannot control (debug or test circuitry, inputs tied by the
configuration), values that never reach an observed point, combinations the
instruction set cannot produce. Z01X marks some of them as untestable; many
others stay `ND`. When you claim that a group of faults is undetectable, say in
the README of the test:

- which faults (instance, and how many);
- why: which condition no instruction sequence can create, or which path never
  reaches the bus;
- how you checked it: by reading the RTL, by following one of them by hand, by
  trying a program that should have detected them.

A justified "cannot be detected" is a result; an unexplained `ND` is not.

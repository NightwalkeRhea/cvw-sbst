#!/usr/bin/env python3
"""Results of the self-test program, read from a simulation of the CVW flow.

Called by the Makefile:
  sbst.py <options> report   --build build/<config> --run rtl|gate [--record]
  sbst.py <options> golden   --build build/<config>-record
  sbst.py <options> coverage --build build/<config>
with <options> = --config <config> --cvw <CVW checkout> --cvw-config <CVW derivative>.

The testbench of CVW logs every store on the bus in stores.log, with its clock
cycle. main.c and common/sbst_call.S store, for each test, a start mark, an end
mark, the signature and the status: from these stores this script finds what
each test computed and how many cycles it took. Python 3.6+, standard library only.
"""

import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
STORE = re.compile(r"addr=([0-9a-fA-F]+) data=([0-9a-fA-F]+) mask=([0-9a-fA-F]+) cycle=(\d+)")
STATUS_FLAGS = ((1, "wrong signature"), (2, "registers not preserved"), (4, "CSRs not restored"))
TRAP_CAUSES = {0: "instruction address misaligned", 1: "instruction access fault",
               2: "illegal instruction", 3: "breakpoint", 4: "load address misaligned",
               5: "load access fault", 6: "store address misaligned", 7: "store access fault",
               8: "ecall from U-mode", 9: "ecall from S-mode", 11: "ecall from M-mode",
               12: "instruction page fault", 13: "load page fault", 15: "store page fault"}


class Failure(Exception):
    pass


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def name_of(test):
    return test.replace("/", "_")


def read_build(build):
    tests = (build / "tests.txt").read_text().split()
    symbols = {}
    for line in (build / "sbst.symbols").read_text().splitlines():
        fields = line.split()
        if len(fields) == 3:
            symbols[fields[2]] = int(fields[0], 16)
    by_name = {name_of(test): test for test in tests}
    descriptors = sorted((address, name[len("__sbst_desc_"):]) for name, address in symbols.items()
                         if name.startswith("__sbst_desc_"))
    order = []
    for _, name in descriptors:
        if name not in by_name:
            raise Failure(f"{build}/sbst.symbols has test {name}, not in tests.txt: rebuild")
        order.append(by_name[name])
    if sorted(order) != sorted(tests):
        raise Failure(f"{build}: tests.txt and sbst.symbols disagree: rebuild")
    return order, symbols


def test_value(test, pattern, filename):
    path = ROOT / "tests" / test / filename
    if not path.exists():
        return None
    match = re.search(pattern, path.read_text(), re.M)
    return int(match[1], 0) if match else None


def golden_of(test, config):
    return test_value(test, r"^\s*#define\s+SBST_GOLDEN\s+(0x[0-9a-fA-F]+)", f"golden_{config}.inc")


def max_cycles_of(test):
    return test_value(test, r"^\s*MAX_CYCLES\s*[:?]?=\s*(\d+)", "test.mk")


def last_run(args, mode):
    """Folder of the last run (passed or failed) of the CVW flow for this configuration,
    checked against the program in the build folder."""
    sim = os.environ.get("SIM", "questa")
    latest = args.cvw / "run" / args.cvw_config / sim / f"latest_{mode}.json"
    if not latest.exists():
        raise Failure(f"No {mode} run of {args.cvw_config} (or it stopped before simulating): "
                      f"run make {mode} CONFIG={args.config}")
    record = json.loads(latest.read_text())
    hexfile = args.build / "sbst.hex"
    if record.get("firmware_sha256") != sha256(hexfile):
        raise Failure(f"The last {mode} run of {args.cvw_config} used another program than {hexfile}: "
                      f"run make {mode} CONFIG={args.config} with the same TESTS")
    return args.cvw / record["trial"], record


def read_stores(trial):
    stores = []
    for line in (trial / "stores.log").read_text().splitlines():
        match = STORE.search(line)
        if not match:
            raise Failure(f"{trial}/stores.log: unexpected line (is the CVW flow older than this suite?): {line}")
        stores.append((int(match[1], 16), int(match[2], 16), int(match[4])))
    return stores


def results(args, mode):
    order, symbols = read_build(args.build)
    trial, record = last_run(args, mode)
    stores = read_stores(trial)
    mark, base = symbols["sbst_mark"], symbols["sbst_results"]
    rows = []
    for index, test in enumerate(order):
        row = {"test": test, "golden": None if args.record else golden_of(test, args.config),
               "max_cycles": max_cycles_of(test), "signature": None, "status": None,
               "cycles": None}
        start = None
        for address, data, cycle in stores:
            if address == mark and data == index + 1:
                start = cycle
            elif address == mark and data == 0 and start is not None and row["cycles"] is None:
                row["cycles"] = cycle - start
            elif address == base + 8 * index:
                row["signature"] = data
            elif address == base + 8 * index + 4:
                row["status"] = data
        rows.append(row)
    trap = [data for address, data, _ in stores
            if "sbst_trap" in symbols and symbols["sbst_trap"] <= address < symbols["sbst_trap"] + 12]
    if (trial / "PASS").exists():
        outcome = (trial / "PASS").read_text().strip()
    else:  # the testbench's own message: CVW FAIL, CVW TIMEOUT or another fatal error
        log = (trial / "simulation.log").read_text(errors="replace") if (trial / "simulation.log").exists() else ""
        match = re.search(r"(CVW (FAIL|TIMEOUT)[^\n]*|Unknown AHB[^\n]*|Address outside[^\n]*)", log)
        outcome = "FAILED: " + (match[1].strip() if match else "see " + str(trial / "simulation.log"))
    return rows, trap, outcome, trial, record


def problems_of(row):
    problems = []
    if row["cycles"] is None or row["signature"] is None or row["status"] is None:
        return ["did not complete"]
    for flag, text in STATUS_FLAGS:
        if row["status"] & flag:
            problems.append(text)
    if row["golden"] is not None and row["signature"] != row["golden"] and "wrong signature" not in problems:
        problems.append("wrong signature")
    if row["max_cycles"] is not None and row["cycles"] > row["max_cycles"]:
        problems.append(f"longer than MAX_CYCLES ({row['max_cycles']})")
    return problems


def hex_or_dash(value):
    return "-" if value is None else f"0x{value:08x}"


def report(args):
    rows, trap, passed, trial, record = results(args, args.run)
    print(f"\nConfiguration {args.config} ({args.cvw_config}), {args.run} run: {trial}")
    if args.run == "gate":
        print(f"Netlist: {record.get('netlist', 'unknown (CVW flow older than this suite)')}")
    print(f"{'test':<28} {'signature':<11} {'expected':<11} {'cycles':>7} {'max':>7}  result")
    failed = 0
    for row in rows:
        problems = problems_of(row)
        failed += bool(problems)
        cycles = "-" if row["cycles"] is None else row["cycles"]
        print(f"{row['test']:<28} {hex_or_dash(row['signature']):<11} "
              f"{'(recording)' if args.record else hex_or_dash(row['golden']):<11} "
              f"{cycles:>7} {row['max_cycles']:>7}  {'; '.join(problems) or 'ok'}")
    if trap:
        cause = trap[0] & 0x7fffffff
        print(f"Unexpected trap: mcause 0x{trap[0]:08x} ({TRAP_CAUSES.get(cause, 'unknown')})"
              + (f", mepc 0x{trap[1]:08x}" if len(trap) > 1 else ""))
    print(f"Whole program: {passed}. "
          "Cycles of a test: between its start and end marks (sbst_call.S).")
    (args.build / f"results_{args.run}.json").write_text(json.dumps(
        {"config": args.config, "cvw_config": args.cvw_config, "run": args.run,
         "netlist": record.get("netlist"),
         "trial": str(trial), "program": passed, "tests": rows}, indent=2) + "\n")
    if failed or not passed.startswith("CVW PASS"):
        raise Failure(f"{failed} test(s) with problems" if failed else "the program did not pass")


GOLDEN_TEXT = """/* Expected signature of tests/{test} on configuration {config}.
 * Written by scripts/sbst.py from an RTL simulation (make golden): do not edit. */
#define SBST_GOLDEN 0x{value:08x}
"""


def golden(args):
    args.record = True
    rows, trap, outcome, trial, _ = results(args, "rtl")
    bad = [row["test"] + ": " + "; ".join(problems_of(row)) for row in rows if problems_of(row)]
    if trap or bad or not outcome.startswith("CVW PASS"):
        raise Failure("Signatures not recorded; fix these first:\n  "
                      + "\n  ".join(bad or ["unexpected trap" if trap else outcome]))
    for row in rows:
        path = ROOT / "tests" / row["test"] / f"golden_{args.config}.inc"
        text = GOLDEN_TEXT.format(test=row["test"], config=args.config, value=row["signature"])
        old = path.read_text() if path.exists() else None
        path.write_text(text)
        state = "new" if old is None else ("unchanged" if old == text else "CHANGED")
        print(f"{path.relative_to(ROOT)}: 0x{row['signature']:08x} ({state})")


def coverage(args):
    sim_latest = args.cvw / "run" / args.cvw_config / "zoix" / "latest.json"
    if not sim_latest.exists():
        raise Failure(f"No Z01X run of {args.cvw_config} yet: run make fault CONFIG={args.config}")
    record = json.loads(sim_latest.read_text())
    folder = args.cvw / record["run"]
    # The log repeats its summary: keep the last line of each kind, in this order.
    last = {}
    for line in (folder / "fault_simulation.log").read_text(errors="replace").splitlines():
        match = re.match(r"#\s*(Total Faults|Test Coverage|Fault Coverage)\s*:", line.strip())
        if match:
            last[match[1]] = " ".join(line.split())
    lines = [last[key] for key in ("Total Faults", "Test Coverage", "Fault Coverage") if key in last]
    current = (args.build / "sbst.hex").exists() and record.get("firmware_sha256") == sha256(args.build / "sbst.hex")
    print(f"\nZ01X on {args.cvw_config}, faults {record['faults']}: {folder}")
    print(f"Netlist: {record.get('netlist', 'unknown (CVW flow older than this suite)')}")
    print(f"Program: {'the one in ' + str(args.build) if current else 'NOT the one in ' + str(args.build)}")
    for line in lines:
        print(line)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--config", required=True)
    parser.add_argument("--cvw", type=Path, required=True)
    parser.add_argument("--cvw-config", required=True)
    sub = parser.add_subparsers(dest="command")
    for name in ("report", "golden", "coverage"):
        command = sub.add_parser(name)
        command.add_argument("--build", type=Path, required=True)
        if name == "report":
            command.add_argument("--run", choices=("rtl", "gate"), default="rtl")
            command.add_argument("--record", action="store_true")
    args = parser.parse_args()
    if args.command is None:
        parser.error("a command is required: report, golden, coverage")
    args.cvw = args.cvw.resolve()
    args.build = args.build.resolve()
    try:
        {"report": report, "golden": golden, "coverage": coverage}[args.command](args)
    except (Failure, OSError, KeyError, ValueError) as error:
        print(f"\nERROR: {error}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()

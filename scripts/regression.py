#!/usr/bin/env python3

import json
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
SEED = 506989
JOBS = 3
CASES = (
    "reset_hw", "reset_sw", "reset_input", "reset_heap", "reset_build", "reset_codes",
    "reset_input_sw", "reset_build_sw", "busy_start", "input_backpressure",
    "table_single", "table_tree", "table_multibeat",
    "single", "single_b", "boundary", "equal", "unequal", "unequal_tree",
    "partial", "example", "multi", "full_beats", "repeated_beats", "ties_four",
    "tie_leaf_internal", "tie_internal_internal", "input_late", "read_reverse", "read_interleaved", "read_delayed",
    "all_symbols", "reset_repeat", "random", "random_12345", "random_314159",
) + tuple(f"len_{length}" for length in range(1, 18))
CASE_SEEDS = {"random_12345": 12345, "random_314159": 314159}
RESULT_FILES = ("compile.log", "run.log", "metadata.json", "coverage.dat", "table.vcd")
STATUS = {0: "PASS", 1: "FAIL"}


def run_case(name, seed, jobs, output):
    case_dir = output / name
    case_dir.mkdir(parents=True, exist_ok=True)
    for filename in (*RESULT_FILES, "console.log"):
        (case_dir / filename).unlink(missing_ok=True)

    command = [
        sys.executable, "scripts/run_uvm.py",
        "--seed", str(seed),
        "--case", name,
        "--jobs", str(jobs),
    ]
    print(f"Running {name}, seed={seed}", flush=True)
    with (case_dir / "console.log").open("w", encoding="utf-8") as log:
        completed = subprocess.run(command, cwd=ROOT, stdout=log, stderr=subprocess.STDOUT)

    for filename in RESULT_FILES:
        source = ROOT / "build" / "uvm" / filename
        if source.is_file() and (filename in ("compile.log", "run.log") or completed.returncode in (0, 1)):
            shutil.copy2(source, case_dir / filename)

    status = STATUS.get(completed.returncode, "ERROR")
    print(f"  {status} (exit {completed.returncode})", flush=True)
    return {"case": name, "seed": seed, "exit_code": completed.returncode, "status": status}


def summarize_coverage(output, results):

    bins = {}
    for result in results:
        path = output / result["case"] / "coverage.dat"
        if result["exit_code"] not in (0, 1) or not path.is_file():
            continue
        for line in path.read_text(encoding="utf-8").splitlines():
            if line.startswith("C '"):
                key, count = line.rsplit(" ", 1)
                bins[key] = bins.get(key, 0) + int(count)

    if not bins:
        return False

    coverage = "# SystemC::Coverage-3\n" + "".join(
        f"{key} {count}\n" for key, count in sorted(bins.items())
    )
    (output / "coverage.dat").write_text(coverage, encoding="utf-8")

    lines = []
    for key, count in sorted(bins.items()):
        marker = "\x01h\x02"
        name = key.split(marker, 1)[1].rstrip("'") if marker in key else key
        lines.append(f"| `{name}` | {count} |")
    covered = sum(count > 0 for count in bins.values())
    lines.extend(["", f"Covered bins: {covered}/{len(bins)} ({100 * covered / len(bins):.1f}%).", ""])
    (output / "coverage-summary.md").write_text("\n".join(lines), encoding="utf-8")
    return True


def main():
    output = ROOT / "build" / "regression"
    output.mkdir(parents=True, exist_ok=True)
    (output / "coverage-merge.log").unlink(missing_ok=True)

    results = [run_case(name, CASE_SEEDS.get(name, SEED), JOBS, output) for name in CASES]
    (output / "summary.json").write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")
    if not summarize_coverage(output, results):
        print("No functional coverage data produced", file=sys.stderr)
    return int(any(result["exit_code"] != 0 for result in results))


if __name__ == "__main__":
    sys.exit(main())

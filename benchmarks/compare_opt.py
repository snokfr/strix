#!/usr/bin/env python3
"""Compare Strix builds at gcc -O2 (old default), -O3 (new default), and
-O3 -march=native (--native). Times the built programs, best and median of
repeated runs, and writes benchmarks/results_opt_levels.json.

Usage: python benchmarks/compare_opt.py [--rounds 15] [--out FILE]
"""
import argparse
import json
import statistics
import subprocess
import sys
import tempfile
import time
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parent
NAMES = ["fib", "collatz", "loop", "primes", "dot"]
CONFIGS = [
    ("O2", ["--opt", "2"]),
    ("O3", ["--opt", "3"]),
    ("O3_native", ["--opt", "3", "--native"]),
]


def bench(exe, rounds):
    times = []
    out = ""
    for _ in range(rounds):
        start = time.perf_counter()
        proc = subprocess.run([str(exe)], stdout=subprocess.PIPE, check=True, timeout=120)
        times.append(time.perf_counter() - start)
        out = proc.stdout.decode().strip()
    return out, times


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--rounds", type=int, default=15)
    parser.add_argument("--out", default=str(ROOT / "results_opt_levels.json"))
    args = parser.parse_args()
    strixc = str((ROOT.parent / "strixc.exe").resolve())
    tmp = Path(tempfile.mkdtemp(prefix="strix_opt_"))
    results = {"rounds": args.rounds, "benchmarks": {}}
    try:
        for name in NAMES:
            entry = {}
            expected = None
            for key, flags in CONFIGS:
                exe = tmp / f"{name}_{key}.exe"
                proc = subprocess.run([strixc, str(ROOT / f"{name}.st"), "-o", str(exe)] + flags,
                                      stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=True)
                out, times = bench(exe, args.rounds)
                if expected is None:
                    expected = out
                if out != expected:
                    raise RuntimeError(f"{name}/{key}: output {out!r} != {expected!r}")
                entry[key] = {"best_ms": round(min(times) * 1000, 3),
                              "median_ms": round(statistics.median(times) * 1000, 3)}
            o2 = entry["O2"]["best_ms"]
            o3 = entry["O3"]["best_ms"]
            nat = entry["O3_native"]["best_ms"]
            entry["output"] = expected
            entry["O3_vs_O2_best"] = round(o2 / o3, 3)
            entry["native_vs_O2_best"] = round(o2 / nat, 3)
            results["benchmarks"][name] = entry
            print(f"{name:8s} best ms: O2={o2:7.2f}  O3={o3:7.2f} ({entry['O3_vs_O2_best']:.2f}x)  O3+native={nat:7.2f} ({entry['native_vs_O2_best']:.2f}x)")
            print(f"         median ms: O2={entry['O2']['median_ms']:7.2f}  O3={entry['O3']['median_ms']:7.2f}  O3+native={entry['O3_native']['median_ms']:7.2f}")
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    Path(args.out).write_text(json.dumps(results, indent=2) + "\n")
    print("wrote", args.out)


if __name__ == "__main__":
    main()

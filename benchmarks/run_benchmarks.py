#!/usr/bin/env python3
"""Benchmark Strix programs against equivalent C and Python programs.

Usage:
    python benchmarks/run_benchmarks.py [--strixc PATH] [--label NAME] [--out FILE]
                                        [--rounds N] [--only fib,collatz,loop,primes]

For each benchmark this script:
  1. compiles the Strix program with the given strixc,
  2. compiles the C program with gcc -O2 and with gcc -O3,
  3. runs all programs, checks that outputs match, and times the executable
     (not the compiler) with perf_counter.
It writes a JSON file with best and median times. The Strix compile time is
also measured (wall time of one `strixc file.st -o out` run).
"""
import argparse
import json
import os
import shutil
import statistics
import subprocess
import sys
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent
BENCHMARKS = ["fib", "collatz", "loop", "primes", "dot"]


def run(exe, cwd=None):
    proc = subprocess.run([str(exe)], cwd=cwd, timeout=120, stdout=subprocess.PIPE,
                          stderr=subprocess.PIPE, check=False)
    if proc.returncode != 0:
        raise RuntimeError(f"{exe} failed ({proc.returncode}): {proc.stderr.decode(errors='replace')}")
    return proc.stdout.decode().replace("\r\n", "\n").strip()


def timed(exe, rounds):
    times = []
    out = None
    for _ in range(rounds):
        start = time.perf_counter()
        out = run(exe)
        times.append(time.perf_counter() - start)
    return out, times


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--strixc", default=str(ROOT.parent / "strixc.exe"))
    parser.add_argument("--label", default="run")
    parser.add_argument("--out", default="")
    parser.add_argument("--rounds", type=int, default=0, help="override rounds for all timed binaries")
    parser.add_argument("--python-rounds", type=int, default=1)
    parser.add_argument("--only", default="", help="comma-separated benchmark names")
    args = parser.parse_args()

    strixc = Path(args.strixc).resolve()
    if not strixc.exists():
        sys.exit(f"strixc not found: {strixc}")
    gcc = shutil.which("gcc")
    if not gcc:
        sys.exit("gcc not found on PATH")
    py = sys.executable
    out_dir = Path(tempfile.mkdtemp(prefix="strix_bench_"))
    results = {"label": args.label, "strixc": str(strixc), "gcc": gcc,
               "python": sys.version.split()[0], "benchmarks": {}}
    names = BENCHMARKS
    if args.only:
        names = [n.strip() for n in args.only.split(",") if n.strip()]

    try:
        for name in names:
            st = ROOT / f"{name}.st"
            c = ROOT / f"{name}.c"
            p = ROOT / f"{name}.py"
            st_exe = out_dir / f"{name}_strix.exe"
            c_o2 = out_dir / f"{name}_c_o2.exe"
            c_o3 = out_dir / f"{name}_c_o3.exe"

            t0 = time.perf_counter()
            subprocess.run([str(strixc), str(st), "-o", str(st_exe)], check=True,
                           stdout=subprocess.PIPE, stderr=subprocess.PIPE, cwd=str(ROOT))
            strix_compile_s = time.perf_counter() - t0

            subprocess.run([gcc, "-O2", str(c), "-o", str(c_o2)], check=True)
            subprocess.run([gcc, "-O3", str(c), "-o", str(c_o3)], check=True)

            out_proc = subprocess.run([py, str(p)], stdout=subprocess.PIPE, check=True)
            p_out = out_proc.stdout.decode().strip()
            st_out, st_times = timed(st_exe, args.rounds or 7)
            _, c2_times = timed(c_o2, args.rounds or 7)
            _, c3_times = timed(c_o3, args.rounds or 7)
            _, py_times = timed_python(py, p, args.python_rounds or 2)

            c2_out = run(c_o2)
            c3_out = run(c_o3)
            if not (p_out == st_out == c2_out == c3_out):
                raise RuntimeError(
                    f"{name}: outputs differ: python={p_out!r} strix={st_out!r} "
                    f"c_O2={c2_out!r} c_O3={c3_out!r}")

            def med(xs):
                return statistics.median(xs)

            entry = {
                "output": st_out,
                "strix_compile_s": strix_compile_s,
                "strix": {"best": min(st_times), "median": med(st_times), "rounds": len(st_times)},
                "c_O2": {"best": min(c2_times), "median": med(c2_times), "rounds": len(c2_times)},
                "c_O3": {"best": min(c3_times), "median": med(c3_times), "rounds": len(c3_times)},
                "python": {"best": min(py_times), "median": med(py_times), "rounds": len(py_times)},
            }
            entry["strix_vs_c_O2"] = entry["c_O2"]["median"] / entry["strix"]["median"] if entry["strix"]["median"] else None
            entry["python_vs_strix"] = entry["python"]["median"] / entry["strix"]["median"] if entry["strix"]["median"] else None
            results["benchmarks"][name] = entry
            print(f"{name:8s} output={st_out!r}")
            print(f"  strix  best={entry['strix']['best']*1000:9.2f} ms  median={entry['strix']['median']*1000:9.2f} ms  compile={strix_compile_s*1000:7.1f} ms")
            print(f"  c -O2  best={entry['c_O2']['best']*1000:9.2f} ms  median={entry['c_O2']['median']*1000:9.2f} ms")
            print(f"  c -O3  best={entry['c_O3']['best']*1000:9.2f} ms  median={entry['c_O3']['median']*1000:9.2f} ms")
            print(f"  python best={entry['python']['best']*1000:9.2f} ms  median={entry['python']['median']*1000:9.2f} ms")
    finally:
        shutil.rmtree(out_dir, ignore_errors=True)

    if args.out:
        Path(args.out).write_text(json.dumps(results, indent=2) + "\n")
        print(f"wrote {args.out}")
    return results


def timed_python(py, path, rounds):
    times = []
    out = None
    for _ in range(rounds):
        start = time.perf_counter()
        proc = subprocess.run([py, str(path)], stdout=subprocess.PIPE, check=True)
        times.append(time.perf_counter() - start)
        out = proc.stdout.decode().strip()
    return out, times


if __name__ == "__main__":
    main()

# Strix benchmarks (v7.0.0)

Strix compiles to C, then GCC builds a native program. This page records
measured runtime for equivalent Strix, C, and Python programs, and the
measured effect of the v7.0.0 optimizer changes.

## Machine and tools

| Item | Value |
|------|-------|
| CPU / OS | same Windows machine for every run (x86-64) |
| GCC | 15.2.0 (MinGW-w64 UCRT) |
| Go | 1.27.5 |
| Python | 3.15.0 (CPython) |
| Timing | wall-clock `time.perf_counter()` around each executable run |
| Rounds | 7 runs for Strix and C, 1 run for Python in the full tables; 15 runs per level in the optimizer table |

Nothing was pinned to a CPU core, so single runs have noise. Use the best
and median columns together. Every program prints a result; after the timed
runs, the runner compares the Strix, C, and Python outputs and stops if any
of them differ.

## Programs

All files are in `benchmarks/`: `name.st`, `name.c`, `name.py`.

| Name | Work | Output |
|------|------|--------|
| `fib` | recursive `fib(32)` | `2178309` |
| `collatz` | longest Collatz chain for 1..99,999 (i32-safe range) | `77031 350` |
| `loop` | `sum(i % 1000)` for i in 1..20,000,000 | `9990000000` |
| `primes` | trial-division prime count below 200,000 | `17984` |
| `dot` | dot product of two 1,024-element arrays, 20,000 times | `44639760000` |

`fib` and `primes` are call-heavy and branch-heavy. `loop` and `dot` are
loop-heavy; `dot` can be vectorized by GCC at `-O3`.

## Strix vs C vs Python

### Before: v3.0.0, default GCC `-O2`

Best time in milliseconds (median in parentheses). Source:
`benchmarks/results_before.json`.

| Benchmark | Strix v3.0.0 | C `-O2` | C `-O3` | Python 3.15 |
|-----------|-------------:|--------:|--------:|------------:|
| fib | 18.76 (20.29) | 18.16 (22.90) | 18.65 (19.39) | 343.72 |
| collatz | 33.80 (34.34) | 34.58 (41.41) | 33.94 (35.92) | 832.65 |
| loop | 33.60 (34.34) | 33.44 (34.16) | 32.90 (35.35) | 2569.18 |
| primes | 21.75 (22.02) | 21.53 (24.06) | 21.97 (23.30) | 261.78 |
| dot | 19.71 (21.96) | 20.69 (21.70) | 16.98 (18.33) | 4241.95 |

### After: v7.0.0, default GCC `-O3`

Source: `benchmarks/results_after.json`.

| Benchmark | Strix v7.0.0 | C `-O2` | C `-O3` | Python 3.15 |
|-----------|-------------:|--------:|--------:|------------:|
| fib | 22.02 (22.96) | 21.37 (23.74) | 19.69 (30.61) | 315.90 |
| collatz | 33.41 (33.57) | 33.18 (34.30) | 35.67 (39.07) | 773.64 |
| loop | 38.82 (41.88) | 32.64 (33.16) | 32.35 (32.41) | 2379.96 |
| primes | 21.12 (22.53) | 21.26 (21.66) | 21.39 (25.24) | 347.16 |
| dot | 18.65 (22.28) | 23.57 (24.08) | 16.23 (16.71) | 3837.40 |

Reading the tables:

- On the four scalar benchmarks Strix matches C within run-to-run noise.
  The generated C is the same loop and call structure as the hand-written C.
- Strix is about **14x to 61x faster than CPython** on the scalar programs
  in the after run (fib about 14x, collatz about 23x, loop about 61x, primes
  about 16x). The before run measured about 12x to 76x (loop 76x, primes
  12x). On `dot` it is over 200x faster than CPython in both runs.
- The full-run noise is larger than the optimizer effect on the scalar
  benchmarks, so the cleaner comparison below builds the same benchmark at
  each level, 15 rounds each.

## Optimizer change: measured before / after

v3.0.0 always called GCC with `-O2`. v7.0.0 calls GCC with `-O3` by default,
and adds `--opt <0-3>`, `--native` (`-march=native`), and `--debug` (`-O0 -g`).

Run `python benchmarks/compare_opt.py --rounds 15` to reproduce this table.
Source: `benchmarks/results_opt_levels.json`.

| Benchmark | `-O2` best (median) | `-O3` best (median) | `-O3 --native` best (median) | `-O3` vs `-O2` (best) | `--native` vs `-O2` (best) |
|-----------|--------------------:|--------------------:|-----------------------------:|----------------------:|---------------------------:|
| fib | 18.65 (19.67) | 18.72 (26.69) | 18.31 (18.63) | 1.00x | 1.02x |
| collatz | 33.44 (34.20) | 33.21 (33.96) | 31.33 (31.88) | 1.01x | 1.07x |
| loop | 32.57 (34.71) | 32.36 (32.67) | 19.36 (20.24) | 1.01x | **1.68x** |
| primes | 21.23 (21.82) | 21.11 (21.43) | 21.24 (22.02) | 1.01x | 1.00x |
| dot | 19.59 (21.05) | 16.13 (16.55) | 15.23 (16.18) | **1.21x** | **1.29x** |

What this means:

- Default `-O3` is a real win on vectorizable array loops: `dot` goes from
  19.59 ms to 16.13 ms best (1.21x; 17% less time) and matches the
  hand-written C built with `-O3` (16.23 ms best in the same run). By median
  it is 1.27x (21.05 ms to 16.55 ms).
- Scalar and branch-heavy programs do not change at `-O3` (1.00x to 1.01x).
  That is expected: GCC already optimized those loops at `-O2`.
- `--native` is an opt-in extra. It lets GCC use this CPU's instruction set
  and gave 1.68x on `loop` and 1.29x on `dot` versus the old `-O2` build.
  Binaries built with `--native` may not run on older or different CPUs, so
  it is not the default.
- The binary is portable by default; `--native` is for local builds.

## Compile time

One `strixc file.st -o out` run took about 370-520 ms for these small
programs in the recorded runs. Most of that is GCC starting and compiling
the generated C; Strix's own lex, parse, check, and codegen stages are a
small part. Compile time was not optimized in v7.0.0.

## Known slow spot: string building in a loop

Strings are immutable and are never freed. `s += "ab"` allocates a new
buffer and copies the old text every time, so a loop that appends N times
does O(N^2) copying. A separate check (50,000 appends of `"ab"`, 100,000
characters total) measured:

| Program | Time |
|---------|-----:|
| Strix `s += "ab"` loop | 1478.72 ms |
| Python `s += "ab"` loop | 83.53 ms |

This is **not** improved by `-O3`; it needs a string-builder design change.
It is listed as a known limitation in the changelog and roadmap. Array and
number loops do not have this problem.

## Reproduce

```bash
# Full Strix vs C vs Python suite (writes benchmarks/results_after.json)
python benchmarks/run_benchmarks.py --label after-v7.0.0 --out benchmarks/results_after.json

# Optimizer levels: -O2 vs -O3 vs -O3 --native (15 rounds)
python benchmarks/compare_opt.py --rounds 15
```

Each benchmark also works by hand:

```bash
./strixc.exe benchmarks/dot.st -o dot_test
./dot_test
gcc -O3 benchmarks/dot.c -o dot_c
./dot_c
python benchmarks/dot.py
```

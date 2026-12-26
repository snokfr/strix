# AGENT.md — Strix Project Memory

This file is the living memory of the Strix project. Check it before debugging.
Update it after every feature, architecture change, bug fix, or decision.
**Every change must be committed to git and pushed.** Do not leave work uncommitted.

---

## 1. Project Overview & Current Status

**Strix** is a small, fast programming language with clean, Python-style syntax.
Source files use the `.st` extension.

- **Compiler host language:** Go 1.27.5 (`C:\Program Files\Go\bin\go.exe`)
- **Backend:** Transpile `.st` to readable C, then compile with `gcc` 15.2.0 (MinGW-w64) and `-lm`; Windows builds also link `-lwinhttp -luser32 -lgdi32` (v8.0).
- **Current version:** `v15.0.0` (`strixc --version` prints `strixc 15.0.0`; C header says v15.0)
- **Repository:** `main` branch, public GitHub repo `https://github.com/snokfr/strix`
- **User docs:**
  - `README.md` — short front page with quick start and links.
  - `docs/GUIDE.md` — full language guide (v15.0). Starts with "Reading `fn fib(n: i32) -> i32 {`" and "The letters and numbers in type names"; has Python-style `fn` functions, text tools (`char_at`, `substr`, `ord`, `chr`, `parse_int`, `parse_float`), section 20 "Files, the internet, and windows (v8.0)", section 21 "Time, random numbers, text, arrays, folders, and URLs (v9.0)", and section 23 "Libraries and modules" (with the v10.0 `logging` library, the v11.0 built-ins and upgrades, and the v12.0 expansion of all 261 libraries, the v13.0 built-ins, path/file calls, comments, and number forms, the v14.0 built-ins, `not in`, `++`/`--`, switch range cases, and the v15.0 text indexing, slices, and conditional values). Every runnable example was compiled and run; GUI window interaction is documented as not visually tested.
  - `docs/COMPILING.md` — the compile guide: how `strixc` calls gcc, flow diagram, flags, `run`, `libs`, `--keep-c`, `--emit-c`, libraries and `STRIX_STD`, errors, recipes, troubleshooting, cheat sheet.
  - `docs/LIBRARIES.md` — catalog of all 261 bundled libraries: origin, description, and exported function names for each module (v12.0 expands all 261 libraries to 3,563 public functions; the v11.0 upgraded 16 modules and the v10.0 `logging` toolkit are fuller architectures; v13.0 added 16 compiler built-ins, v14.0 adds 8 more plus syntax, and v15.0 adds text indexing, slices, and conditional values with no library changes, while keeping the 261-library catalog; plus limits and fidelity note). `TestLibraryDocsMatchExports` checks every Functions list against the library exports and rejects duplicates.
  - `docs/BENCHMARKS.md` — benchmark method, Strix/C/Python results, and the measured optimizer before/after table (v7.0.0).
  - `docs/FIDELITY.md` — generated report of the 100-round library fidelity pass (261 libraries, 284 runtime fixture assertions, 611,400 checks, 0 failures, 4m2.398s).
  - `docs/POLISH.md` — generated report of the 100-round polish pass (gofmt, v15 docs/version checks, catalog markers, 21 examples, guide coverage; 100 rounds, 44,200 checks, 0 failures, 21.478s).
  - `tools/polish/` — repeated quality checker and report generator (`go run ./tools/polish -rounds 100 -report docs/POLISH.md`).
  - `CHANGELOG.md` — release history (v15.0.0 at the top; then v14.0.0, v13.0.0, v12.0.0, v11.0.0, v10.0.0, v9.0.0, v8.0.0, v7.0.0, v3.0.0, v1.1.2, v1.1.1, v1.1.0, v1.0.0, v0.9.0).
  - `build.cmd` — one-step Windows build of `strixc.exe`.
- **What works now (v15.0):**
  - **Talk game example:** `examples/talk_game.st` is an endless interactive talking game (Pip the lighthouse sprite) with `help`, `stats`, `mood`, `about`, `riddle`, `joke`, `fact`, `story`, `sing`, `secret`, `echo`, `reverse`, `spell`, `count`, and free conversation; it loops until `quit`, `bye`, `exit`, a blank line, or end of input. `talk_game_test.go` (`TestCLITalkGame`) builds it, runs a scripted conversation, and checks the main commands, riddle round, name memory, and clean exits. Polish covers 21 examples (442 checks per round).
  - **v15.0.0 additions:** language release, no built-ins or library changes. Syntax: text indexing `text[i]` (`IndexExpr`; checker `indexType` allows `TypeStr` and returns `StrType`; E0326 for non-i32; codegen uses existing `strix_char_at`; assigning to a character gives E0306); text slices `text[start:end]` (new `ast.SliceExpr` with optional Start/End; parser handles `[:...]` and `[start:]`; only `str`; E0325 non-str, E0326 non-i32 positions, E0213 step; codegen `strix_slice` helper in its own `slice` group with `has_start`/`has_end` flags for missing sides; negative positions clamp to 0, end clamps to length, `end <= start` gives `""`). Conditional values `a if cond else b` (new `ast.CondExpr`; `parser.parseCond` below all binary operators and right-associative; condition bool E0320; branches must have the same type E0347 with one whole-number literal adapting to `i64`; missing `else` E0259; codegen parenthesized C ternary; typeOf/infer/usedNames handle both new nodes). Tests: `language_v15_test.go` (`TestCLIv15TextIndexSlice`, `TestCLIv15CondExpr`, `TestCLIv15Errors`) with exact-output CLI runs and error cases; fixture 274 -> 284 assertions (10 v15 checks); goldens stay 41 cases (27 `.c` with v15.0 headers). Version 15.0.0, C header v15.0, UA `Strix/15.0`; docs v15.0. Fidelity 100-round pass: 611,400 checks, 0 failures (4m2.398s, 284 fixture assertions); polish 100-round pass: 43,900 checks, 0 failures (9.17s). Reports regenerated after release.
  - **v14.0.0 additions:** language release. Syntax: `not in` (`x not in items` desugars in `parser/expr.go` to unary `!` over `in`, same precedence as `in`; arrays, array literals, text; a variable named `not` still works when not followed by `in`); `++`/`--` prefix and postfix *statements* (`PLUSPLUS`/`MINUSMINUS` tokens; parser lowers `x++`/`++x` to `x += 1` and `x--`/`--x` to `x -= 1` using `IntLitExpr` 1; work on variables, array items, fields; i32/i64 only; constants/loop variables rejected by existing E0301 checks; decimal gives the usual E0314); switch range cases (`SwitchCase.Ranges []CaseRange{Lo, Hi, Inclusive}`; `case lo..hi` exclusive, `case lo..=hi` inclusive; i32/i64 only; mix with comma values; non-whole-number switch is new E0346; mismatched end type E0343). 8 new built-ins in `check/check.go`/`check/infer.go`/`codegen/codegen.go`: `asinh`, `acosh`, `atanh`, `dist(a, b)` (C `hypot`), `logn(x, base)` (inline `log(x)/log(base)`), `parse_long(text)` (i64 `strtoll` helper), `replace_once(text, old, new)` (strings2 helper), `cap_first(text)` (strings2 helper). Names avoid existing library exports (`math.hypot`, `cpp_cmath.log_base`, `cpp_charconv.parse_i64`, `cpp_string.replace_first`/`copy.replace_first`, `cpp_string.capitalize`/`pydash.capitalize` remain callable through their modules). Follow-up v13 fixes included: block comments before code on the same line no longer change indentation (`Token.Indent` logical line indent + parser `col` helper), and `copy_path(p, p)`/`move_path(p, p)` no longer truncate/remove the file. Tests: `language_v14_test.go` (`TestCLIv14NotIn`, `TestCLIv14IncDec`, `TestCLIv14SwitchRanges`, `TestCLIv14Builtins`) runs exact-output CLI programs and error cases; fixture 264 -> 274 assertions (10 v14 checks); golden cases stay 41 (30 clean, 11 error files, 27 `.c` goldens) with v14.0 headers. Version 14.0.0, C header v14.0, UA `Strix/14.0`; docs v14.0. Fidelity 100-round pass: 611,400 checks, 0 failures (4m50.085s, 274 fixture assertions); polish 100-round pass: 43,800 checks, 0 failures (14.602s). Reports regenerated after release.
  - **v13.0.0 additions:** language release. Syntax: block comments `/* ... */` (non-nesting, newline-counting, unterminated → E0108); `_` digit separators in decimal, hex, binary, octal, and decimal-point literals; binary `0b`/`0B` and octal `0o`/`0O` literals; invalid binary/octal digits → E0103 and a BAD token (no second parser error), missing prefix digits → E0103 and BAD. 16 new built-ins in `check/check.go` (arity, type checks, `capBuiltins` for fixed-argument path/file calls), `check/infer.go`, and `codegen/codegen.go` (reserved names, typeOf, call cases, C helpers): decimal math `trunc`, `cbrt`, `log1p`, `expm1`, `fmod`, `fmin`, `fmax`, `copysign`; `random_float(lo, hi)` (seeded `[lo, hi)`, returns `lo` when `hi <= lo`, 32-bit generator); text `last_index_of(text, part)` (last byte position, `-1` missing, empty part → `len`); syntax `last_index_of` helper; paths/files `path_name`, `path_folder`, `path_extension` (same rules as `pathlib.basename`/`dirname`/`extension`; hidden names have no extension), `dir_exists`, `copy_path` (binary-safe bytes copy, removes partial destination on failure), `move_path` (rename, or copy then remove). No new libraries or library exports; catalog stays 261/3,563. New `language_features_test.go` (`TestCLIv13LanguageFeatures` builds/runs all 16 built-ins + syntax + real file copy/move with exact output; `TestV13BuiltinChecks` checks arity/type errors, bad literals, unterminated block comments, untyped inference); `lexer/lexer_test.go` adds block comment/separator/base tests; golden cases `num_bases`, `block_comment_err`, `base_digits_err` (41 cases, 27 `.c` goldens). Follow-up fix: block comments before code on the same line no longer change indentation (`Token.Indent` logical line indent; parser `col` helper), with regression checks in `TestLexBlockCommentIndent` and `TestCLIv13LanguageFeatures`. Follow-up fix: `copy_path(p, p)` and `move_path(p, p)` no longer truncate/remove the file (same-path guard returns true for an existing regular file); `random_float` edge cases tested. Fixture 254 -> 264 assertions (10 new v13 checks). Version 13.0.0, C header v13.0, UA `Strix/13.0`, all 27 `.c` goldens v13.0; docs v13.0. Fidelity 100-round pass: 611,400 checks, 0 failures (4m31.394s, 264 fixture assertions); polish 100-round pass: 42,900 checks, 0 failures (13.076s).
  - **v12.0.0 additions:** library expansion release. 10 parallel subagents added **1,740 new public functions** across all 261 libraries without changing the catalog (201/30/30), growing public exports from 1,823 to **3,563** (every library gained at least 5 new functions; every library has at least 9 public functions). Coverage spans math and number theory (`math.factorial`, `comb`, `is_prime`), regex and text (`re.digits_only`, `normalize_spaces`), CSV/JSON, dates/calendars, fractions, validators, colors, seeded utilities, C++-style algorithms (`cpp_algorithm.clamp_decimal`, `cpp_string.is_palindrome`), C#-style collections/linq (`cs_linq.sum_multiples`), and much more. All exports stay scalar pure Strix (no arrays, globals, printing, or top-level statements); helpers starting with `_` stay private; docs/LIBRARIES.md Functions lists were regenerated for all 261 entries. Fixes found during expansion: `pathvalidate.strip_extension` (no-slash and hidden names), `cs_guid.is_empty_guid` (compact all-zero GUID), `pathlib.is_root("C:/")`, `anytree.rename_node("/", name)`, and a local `step` variable renamed in `cpp_iterator`. New `library_features_test.go` (`TestCLIv12LibraryFeatures`) builds/runs 27 libraries with exact output across all 10 batches; `TestLibraryArchitectureScale` in `tests/modules_test.go` enforces the >= 3,500 total and >= 9 per-library minimum; `TestLibraryDocsMatchExports` also rejects duplicate names. Fixture 228 -> 254 assertions (26 new v12 checks). Version 12.0.0, C header v12.0, UA `Strix/12.0`, all 27 `.c` goldens v12.0; docs v12.0. Fidelity 100-round pass: 611,400 checks, 0 failures (4m29.469s); polish 100-round pass: 41,200 checks, 0 failures (11.985s). Single AuditV12 pass fixes: `math.isqrt` overflow-safe near `2147483647`; `math.comb` gcd-reduced and exact up to the signed 64-bit limit (`comb(66, 33)` works, overflow returns -1); `cs_collections.next_capacity`/`capacity_for_load` use `i64` and return -1 when the capacity exceeds `i32`; `cs_linq.count_multiples_range` is O(1) arithmetic and returns -1 when the count exceeds `i32`; `platform.compiler()` reports `strixc 12.0.0`; GUIDE wording fixed; regression checks added to `TestCLIv12LibraryFeatures`.
  - **v11.0.0 additions:** 11 new compiler built-ins (math `atan`, `asin`, `acos`, `sinh`, `cosh`, `tanh`, `degrees`, `radians`, two-argument `atan2`; text `trim_start`, `trim_end`) added to `check/check.go`, `check/infer.go`, and `codegen/codegen.go` (arity, types, reserved names, helper defs for trim, call/typeOf cases). 16 library architectures expanded without changing the 261-library catalog: `hashlib` (real pure-Strix SHA-256/SHA-1/MD5 hex plus CRC32/Adler32/FNV/djb2/sdbm; 9 exports), `hmac` (real HMAC-SHA256 `hmac_sha256_hex`, case-insensitive `verify_sha256`, plus legacy helpers; 7), `cs_crypto` (use hashlib/hmac wrappers `sha256_hex`, `sha1_hex`, `md5_hex`, `hmac_sha256_hex`; 8), `cmath` (22 real/imag helpers incl. add/sub/div/conjugate/arg/exp/log/sqrt/pow), `statistics` (18; CSV-list mean/fmean/geometric_mean/harmonic_mean/median/mode/variance/pvariance/stdev/pstdev/range_span/quantile/value_count plus old *3), `random` (12; randfloat/randrange/coin_flip/choice/weighted_index/gauss/shuffle_order plus old), `json` (12; \u00XX escaping, unescape_string with UTF-8 \uXXXX, extract_value/extract_float/extract_bool, array_length/array_item), `pathlib` (13; with_suffix/as_posix/is_hidden/part_count/change_folder), `glob` (8; match_folder/count_folder/first_folder via read_dir + fnmatch), `shutil` (10; real copy_file/copy_if_exists/move_file/touch_file/file_bytes), `pyfiglet` (6; 4x5 ASCII block font `banner`/`banner_with`), `tqdm` (10; elapsed_text/eta_text/rate_text_ms/format_progress/format_progress_label), `rich` (10; rule/render_panel/render_table/render_tree/bullet_list), `prettytable` (7; align_cell/render), `terminaltables` (13; markdown_table/render ascii/double/hash/markdown), `tabulate` (8; align_text/format_table plain/pipe/grid). Library helpers that are not public start with `_`. All 261 docs entries have Functions lists equal to public exports; new `TestLibraryDocsMatchExports` in `tests/modules_test.go` enforces this. New `library_architecture_test.go` (`TestCLIv11BuiltinsAndLibraries`) builds and runs a program exercising the new built-ins, real digests/HMAC, and glob/shutil file calls with exact output checks. Fixture grows from 184 to 228 assertions (44 new v11 checks); goldens regenerated for v11.0 headers; docs updated to v11.0. Libraries still take scalars only; CSV text represents lists; SHA/HMAC are one-shot; glob is one folder non-recursive; shutil copies text files; tables use comma cells without quoting; seek/range/streaming and binary compression are not included.
  - **v10.0.0 additions:** full stateless `logging` toolkit (the 201st Python-inspired and 261st bundled library): 48 functions for levels (NOTSET 0, DEBUG 10, INFO 20, WARNING 30, ERROR 40, CRITICAL 50, WARN/FATAL aliases), thresholds and filters, UTC time text, Python-style record templates (`asctime`, `created`, `msecs`, `levelname`, `levelno`, `name`, `message`, `funcName`, `lineno`), `%s`/`%r`/`%d`/`%i`/`%f`/`%%` formatting, escaped JSON lines, stream text, file append handlers (`log_file`, `log_file_named`, `log_now`, `log_at`), and size-based rotating files (`rotate_file`, `log_rotating`, `log_rotating_simple`, backups `.1`..`.N`). The library is stateless (no globals or logger registry; pass the threshold, template, path, and time per call) and calls the v8.0 file built-ins plus the v9.0 `pad_start`/time built-ins. No new built-ins or syntax. Call rules and limits are documented: `format_message` fills only the first placeholder; `format_values` takes `|`-separated values (missing values become empty, extra values are ignored, a value cannot contain `|`); width/precision flags are not supported; `format_record_named` uses `NOTSET` for an unknown level; `rotate_file` refuses `backups < 1` while `log_rotating` turns rotation off; JSON escapes control bytes as `\u00XX` and `%r` as `\xHH`; `created` handles negative times (for example `-0.001`). `logging_test.go` (`TestCLILoggingLibrary`) builds and runs a program that uses every public logging function and checks 64 output lines (including negative times, control-byte escaping, `format_values` edge cases, and rotation-off append), file output, and rotation; side-effect calls run before file reads because `print` evaluates arguments right to left. All 27 `.c` goldens have the v10.0 header; fixture grows to 184 assertions (20 new logging checks); docs updated to v10.0; fidelity/polish reports regenerated.
  - **v9.0.0 additions:** time, random, text, array, folder/path, and URL built-ins. New built-ins: `time_now()`, `time_ms()`, `sleep_ms(ms)`, `random_seed(seed)`, `random()`, `random_int(lo, hi)`, `replace(text, old, new)`, `count(text, part)`, `split_get(text, sep, index)`, `split_count(text, sep)`, `pad_start(text, width, fill)`, `pad_end(text, width, fill)`, `join_text(items, sep)`, `sum(items)`, `sort(items)`, `read_dir(path)`, `file_size(path)`, `current_dir()`, `path_join(folder, name)`, `remove_dir(path)`, `url_escape(text)`, `url_unescape(text)`. Time/random/files/folders/URLs use `capBuiltins`; `replace`, `count`, `split_*`, `pad_*`, `join_text`, `sum`, `sort` have explicit checks in `checkBuiltin` and inference in `inferBuiltinType`. `join_text`/`sum`/`sort` accept local arrays (`[str]`, numeric, or sortable elements) inside built-in calls only; user fn array params/returns are still E0413/E0414. `sort` is in place and returns void; `sum` keeps item type; `join_text` takes the compile-time array length. New C helper groups: `time` (Unix seconds/ms, `Sleep`/`usleep`), `random` (seeded xorshift64*), `strings2` (replace/count/split/pad), `url` (percent encode/decode), `arrays` (join/sum/sort via `qsort`), `dirs` (`read_dir` sorted names). `files` gained `file_size` (`_stat64`/`stat`, -1 for missing/folder), `current_dir`, `path_join`, `remove_dir`. Conditional includes: `<windows.h>` for dirs/time on Windows, `<dirent.h>`/`<unistd.h>`/`<sys/time.h>`/`<time.h>` elsewhere, `<time.h>` for random. Builtin names renamed to avoid existing library exports: `split_get`, `pad_start`, `pad_end`, `join_text`, `url_escape`, `url_unescape` (`count` kept; capabilities test helper renamed to `how_many`). Tests in `toolkit_test.go`: runtime build+run for every v9 built-in (text/pad/join_text/sum/sort on i32/i64/decimal/str, URL, folders, file_size, seeded random repeat/range, time, sleep), 19 type-error cases, inference of new built-ins. 20 examples (new `examples/data_tools.st`), all compile warning-free. 100-round fidelity: 164-assertion fixture (adds v9 checks), report regenerated; 100-round polish: 39,700 checks, 0 failures, report regenerated. Docs v9.0: README, GUIDE (new section 21; old 21/22 -> 22/23), COMPILING, LIBRARIES, CHANGELOG; `f64` grep empty in user docs. Known limits kept honest: random is not secure; no date formatting/calendars/recursive folder walk; strings still not freed; arrays still cannot be passed/returned by user functions; no dynamic lists/maps; `s +=` still O(n^2).
  - **v8.0.0 additions:** real programs can now use files, command-line arguments, environment variables, the internet, and a small window kit. New built-ins: `arg_count()`, `arg_at(i)`, `env(name)`, `read_file(path)`, `write_file(path, text)`, `append_file(path, text)`, `file_exists(path)`, `remove_file(path)`, `make_dir(path)`, `http_get(url)`, `http_post(url, body, content_type)`, `http_status()`, `http_error()`, `gui_open(title, width, height)`, `gui_label(x, y, text)`, `gui_button(x, y, w, h, text)`, `gui_entry(x, y, w, text)`, `gui_set_text(id, text)`, `gui_text(id)`, `gui_wait()`, `gui_close()`. `check.capBuiltins` holds argument types, return types, and usage text; `checkBuiltin`, `inferBuiltinType`, `codegen.typeOf`, and `codegen.call` support them. HTTP/HTTPS uses WinHTTP (timeouts 5s connect/send, 10s receive, 20s total). GUI uses Win32 static/edit/button controls, ids from 100, and blocking `gui_wait()` (clicked button id, 0 on window close, -1 when no window). Both are Windows-only and compile to stubs elsewhere. `gccArgs` adds `-lwinhttp -luser32 -lgdi32` on Windows. Generated `main` is `int main(int argc, char **argv)` with `strix_args_init(argc, argv);`; the args helper is always emitted, and new helper functions are `static __attribute__((unused))` so using only part of a feature group stays warning-free. Tests in `capabilities_test.go`: files/args/env build+run, real HTTP against a local Go `httptest` server (GET, POST with content type, root path, query string, 404, failure), safe GUI fallbacks + warning-free compile of all `gui_*`, built-in type-error checks, untyped-function inference. 19 examples (new `examples/files.st`, `examples/web.st`, `examples/gui.st`), all compile warning-free. HTTP was also checked manually against `https://example.com` (status 200, 577 bytes). GUI window interaction was NOT visually tested (no window was opened); safe no-window calls were run-tested. 100-round fidelity pass: 134-assertion fixture (adds files/args/env, local HTTP on Windows, safe GUI fallbacks), 407,800 checks, 0 failures (~4 min); `docs/FIDELITY.md` regenerated. Docs v8.0 done by DocsV8.
  - **v7.0.0 additions:** 100 more Python-inspired libraries (200 Python-inspired + 30 C++-inspired + 30 C#-inspired = **260 bundled libraries**); new built-in `exit(code)` (whole-number i32 argument, stops the program; `strixc run` returns the program's exit code); new `strixc check <file.st>` command (checks only, prints `ok <file>`, no gcc); new build flags `--opt <0-3>` (default 3), `--native` (`-march=native`, not portable), `--debug` (`-O0 -g`, or `--opt` level + `-g`); default gcc optimization is now **`-O3`** (was `-O2` in v3.0.0); library functions now emit as `static __attribute__((unused))` so gcc can inline used ones and drop unused ones without warnings. Benchmarks in `benchmarks/` (fib, collatz, loop, primes, dot) with `run_benchmarks.py` and `compare_opt.py`; measured results in `benchmarks/results_before.json` (v3.0.0 gcc -O2), `results_after.json` (v7.0.0 gcc -O3), `results_opt_levels.json`; summary in `docs/BENCHMARKS.md`. Scalar benchmarks match C within noise and are ~12x-76x faster than CPython (fib ~17x, collatz ~24x, loop ~76x, primes ~12x; dot >200x). Controlled 15-round optimizer comparison: `dot` 19.59 -> 16.13 ms best with `-O3` (1.21x) and 15.23 ms with `--native` (1.29x); `loop` 32.57 -> 19.36 ms with `--native` (1.68x); scalar programs unchanged (1.00-1.01x). Known slow spot: string `s += ...` in a loop is O(n^2) (50,000 appends 1478.72 ms vs 83.53 ms in Python) - documented, not hidden. No 100x speed claim.
  - **Library fidelity tool:** `tools/fidelity/main.go` + `tools/fidelity/fixture.st`; `go run ./tools/fidelity -rounds 100 -report docs/FIDELITY.md` (100 is both the default and the recommended count) checks every round: catalog counts/names, headers/origin/no tabs/export rules, each library imports alone through the real compiler (lex, parse, load, check, codegen), each library appears exactly once in `docs/LIBRARIES.md`, generated C has `strixm$name$` symbols and no old `strixm_`, and a compiled runtime fixture (274 assertions across old/new libraries plus v8 files/args/env/local HTTP/safe GUI, v9 text/array/folder/time/random checks, v10 logging checks, v11 built-ins and upgraded libraries, v12 expanded-library checks across all 10 batches, v13 syntax and compiler built-in checks, and v14 syntax and compiler built-in checks, v15 syntax checks (text indexing, slices, conditional values)) prints `FIDELITY OK`. Each round gets a fresh temp data folder via `STRIX_FIDELITY_DIR`; on Windows a Go `httptest` server is passed via `STRIX_TEST_URL` (other systems skip those checks because HTTP is a stub). Result: 100 rounds, 261 libraries, 611,400 checks, 0 failures (4m2.398s, 284 fixture assertions). The order of libraries changes each round.
  - Libraries and modules (`use` keyword, new in v3.0): `use math` loads a bundled library; `use "helpers.st"` loads a library file (next to the file that uses it, then library roots). Calls look like `math.gcd(48, 18)`; `mod.fn(args)` parses as a qualified call (`CallExpr.Module`). Library files hold only top-level `fn`, `use`, and `struct` declarations; top-level statements are E0505. Library functions may not use built-in names (E0508). The loader (`loader/loader.go`) parses each library, renames its functions to `strixm$<mod>$<fn>`, rewrites unqualified own-library calls and qualified `mod.fn` calls, and merges structs/functions into the main program before checking. Errors inside a library show the library file, its source line, and caret (`diag.Pos.File` + `diag.List.Sources`). Runtime errors (missing library E0500, not imported E0501, no such function E0502, cycle E0504, top-level statement E0505, `use` not top level E0506, bad path/name E0507, built-in name E0508, unreadable file E0509) are single diagnostics (broken modules become quiet placeholders). Library function errors use the display name (`math.gcd`), never `strixm_...`.
  - Bundled standard library: **261 libraries** under `lib/` — **201 Python-inspired** (`lib/python/`, plain names; Python `struct` port is `pystruct` because `struct` is a keyword), 30 C++-inspired (`lib/cpp/cpp_*.st`), 30 C#-inspired (`lib/cs/cs_*.st`). The 100 libraries added in v7.0.0 are in `lib/python/`: stringcase, inflection, isodate, dateparser, semver, sqlparse, jinja2, chevron, markupsafe, xml, xmltodict, webcolors, uritools, yarl, user_agents, mimetypes, imghdr, quopri, uu, filetype, pathvalidate, configparser, optparse, docopt, tomlkit, textdistance, rapidfuzz, fuzzywuzzy, soundex, radon, mistune, docutils, prettyprinter, tablib, terminaltables, colorhash, termcolor, progressbar, loguru, structlog, schema, cerberus, voluptuous, jsonschema, traitlets, attrs, pydash, boltons, deepdiff, box, anytree, pytrie, networkx, bidict, multidict, heapdict, frozendict, ordered_set, pyrsistent, bitstruct, construct, hashids, base58, base62, shortuuid, ulid, zlib, holidays, business_calendar, geopy, geographiclib, utm, h3, bitmath, quantities, statsmodels, pyfinance, empyrical, ta, finta, mibian, periodictable, chempy, mimesis, loremipsum, textblob, textstat, metaphone, jellyfish, pycountry, iso4217, babel, convertdate, croniter, parsedatetime, aniso8601, pytimeparse, humanfriendly, zxcvbn, locale; v10.0 adds `logging`; v11.0 upgrades 16 modules into fuller architectures (`hashlib` real SHA-256/SHA-1/MD5, `hmac` HMAC-SHA256 + verify_sha256, `cs_crypto` digest wrappers, `cmath` 22 helpers, `statistics` 18, `random` 12, `json` 12, `pathlib` 13, `glob` 8, `shutil` 10, `pyfiglet` 6, `tqdm` 10, `rich` 10, `prettytable` 7, `terminaltables` 13, `tabulate` 8) without changing the 261-file catalog. v12.0 expands all 261 libraries with 1,740 new public functions (1,823 -> 3,563 public exports; every library has at least 9 public functions). All libraries are now expanded pure-Strix ports (typed `fn` exports, no top-level statements, no printing); `logging` is a full stateless logging toolkit (48 functions) that calls the v8 file and v9 time/text built-ins. Modules with `f64` in an export name were renamed (`operator.apply_decimal`, `cpp_compare.cmp_decimal`). `strixc libs [python|cpp|cs]` lists them. Limits: compact subsets, not full copies; zlib = CRC32/adler32/Fletcher checksums only (no deflate); h3 = simplified grid index; convertdate = Gregorian + Julian day only; jinja2/chevron = simple variable substitution; `hashlib`/`hmac`/digest calls in `cs_crypto` are real one-shot SHA-256/SHA-1/MD5/HMAC-SHA256, while legacy checksums, XOR/Caesar, deterministic `secrets`, and `zxcvbn` are teaching tools, not security; v11 libraries take scalars only (comma-separated text for lists), glob one folder non-recursive, shutil text files, tables comma cells, pyfiglet ASCII block font; new modules listed in docs/LIBRARIES.md with limits.
  - New text built-ins (v3.0): `char_at(s, i) -> str` ("" outside), `substr(s, start, count) -> str` (clamped), `ord(s) -> i32` (first byte, 0 for ""), `chr(n) -> str` (1..255; 0 or other numbers gives ""), `parse_int(s) -> i32` (leading whole number, 0 if none, clamped to i32 range), `parse_float(s) -> f64` (decimal number, 0.0 if none). Codegen helpers in `helperDefs`; `strtoll` in `reservedNames`.
  - Codegen fixes: `contains(a, b)` now returns a parenthesized comparison `(strstr(...) != NULL)` so `!contains(...)` and `contains(...) == false` work; comparison children of `==`/`!=`/`<`/`<=`/`>`/`>=` are parenthesized (`(3 < 5) != (5 < 3)` gives no gcc warning); unused parameters get `(void)param;` at the top of the C function (`codegen/names.go` `usedNames`). Library functions (`FnDecl.Display != ""`) emit as `static __attribute__((unused))` since v7.0.0 (v3.0 used plain non-static functions); this lets gcc inline used library functions and drop unused ones with no warnings.
  - CLI: `strixc libs` lists the 261 libraries grouped (Python-inspired (201) / C++-inspired (30) / C#-inspired (30)); `strixc libs python|cpp|cs` shows one group; bad group or extra args exit 2. `strixc check <file.st>` checks without gcc (`ok <file>` exit 0, errors exit 1, bad args exit 2). Build flags `--opt <0-3>` (default 3, bad/missing level exit 2), `--native`, `--debug`; allowed with compile and `strixc run`. Version 15.0.0.
  - Examples (21): includes `examples/data_tools.st` (v9), `examples/files.st`, `examples/web.st`, `examples/gui.st`, `examples/modules.st`, and `examples/talk_game.st` (an endless interactive talking game); all 21 compile warning-free. `talk_game_test.go` (`TestCLITalkGame`) builds and runs `examples/talk_game.st` with a scripted conversation and checks the commands, riddle, name memory, and clean exits. `tools/fidelity/fixture.st` is a 284-assertion runtime check of old and new libraries plus v8/v9 built-ins (files/args/env/local HTTP/safe GUI and text/array/folder/time/random), the v10 logging library, v11 compiler built-ins and upgraded libraries (real SHA/HMAC, cmath, statistics, random, json, pathlib, pyfiglet, table renderers, tqdm), v12 expanded-library checks across all 10 batches, v13 syntax and compiler built-ins (block comments, digit separators, binary/octal literals, 16 new calls, real file copy/move), and v14 syntax and built-ins (`not in`, `++`/`--`, switch ranges, 8 calls), and v15 syntax (text indexing `text[i]`, slices `text[start:end]`, conditional values `a if cond else b`). Golden cases (41): `cases/modules.st`, `cases/text_tools.st`, `cases/num_bases.st`, plus error cases `block_comment_err` (E0108) and `base_digits_err` (E0103); all 27 `.c` goldens have header `Strix v15.0` and the v8 args helper + `int main(int argc, char **argv)`; do not keep `modules.c`/`text_tools.c`/`num_bases.c` (delete them if STRIX_UPDATE creates them). Tests: `tests/modules_test.go` (catalog counts 201/30/30 and headers, loads + compiles + runs all 261 libraries with no gcc warnings, local libraries incl. same function names and nested `use`, library error cases, and `TestLibraryDocsMatchExports` for exact Functions lists plus `TestLibraryArchitectureScale` for the 3,500-function/9-per-library floor), `TestCLILibs`, `TestCLIOptCheckAndBuildFlags` in `main_test.go`, `TestCLIFileArgsEnvBuiltins`, `TestCLIHTTPBuiltins`, `TestCLIGUIBuiltinsCompile`, `TestCLINewBuiltinChecks` in `capabilities_test.go`, `toolkit_test.go` (`TestCLIToolkitRuntime`, `TestCLIToolkitChecks`, `TestCLIToolkitInference`), `logging_test.go` (`TestCLILoggingLibrary`), and `library_architecture_test.go` (`TestCLIv11BuiltinsAndLibraries`), `library_features_test.go` (`TestCLIv12LibraryFeatures`), `language_features_test.go` (`TestCLIv13LanguageFeatures`, `TestV13BuiltinChecks`), and `language_v14_test.go` (`TestCLIv14NotIn`, `TestCLIv14IncDec`, `TestCLIv14SwitchRanges`, `TestCLIv14Builtins`).
  - Python-style variables: `x = 1` (type inferred), `x: i32 = 1` (explicit type), `x = 2` / `x += 1` (change), `const PI = 3.14`. No `let`, no `mut`.
  - Types: `i32`, `i64`, `f64`, `bool`, `str`, fixed-size arrays `[T]`, structs.
  - Functions use only `fn` (the original keyword). Python style: `fn name(params):` with an indented body (or one statement after `:`, or `{ ... }`). No type notes needed: parameter types come from the calls, and a `fn` with no `->` takes its return type from its `return` values (no value returns → void). Annotations still allowed (`fn avg(a: f64, b: f64) -> f64:`), but user docs use only whole-number notes like `fn add(a: i32, b: i32) -> i32:`; docs, examples and error hints never mention `f64` (v1.1.2, decision 58). Classic `fn name(a: i32, b: i32) -> i32 { ... }` unchanged. `def` is NOT Strix: it gives one error E0250 ("`def` is not Strix; functions use `fn`") and still parses the rest of the function so no other errors follow. Inference errors: E0355 (param called with two types), E0357 (param type unknown), E0358 (return type unknown).
  - Indented suites: `if`/`elif`/`else`/`while`/`for`/`switch`/`fn` accept `{ ... }`, `:` + indented block, or `:` + one statement on the same line. `elif cond:` = `else if` (`else if` body lines up with `else`). `switch value:` + indented `case ...:` / `else:` arms. Spaces only for indentation (tab → E0107); top-level at column 1 (E0256); bad indent E0255/E0256; stray `elif` E0257; `else`/`elif` not lined up with its `if` E0258 (column-checked binding: a nested `if` never takes an outer `else`).
  - `if` / `elif` / `else if` / `else`, `while`, `for i in a..b`, `for i in a..=b`, `for ... step n` (positive or negative, sign checked at run time), `for item in array`.
  - `switch value { case 1, 2 { ... } else { ... } }` or `switch value:` with indented `case 1, 2:` / `else:` arms, on `i32`, `i64`, `f64`, `bool`, `str`. No fallthrough. Cases may list several values (any expressions).
  - `break`, `continue` (only inside loops; a `break` in a switch case leaves the enclosing loop, since cases do not fall through).
  - Operators: `+ - * / %`, unary `- ! ~`, comparisons on numbers and text, `in` (`x in array`, `part in text`), `&& ||`, bitwise `& | ^ << >>` (i32/i64 only), compound `+= -= *= /= %= &= |= ^= <<= >>=`.
  - Casts `i32(x)`, `i64(x)`, `f64(x)`. Integer literals (also `-5`) adapt to `i64` where an `i64` is expected.
  - Strings: `{expr}` interpolation in ANY string value, `+` join, `+=`, `== != < <= > >=`, `.len`, `len(s)`; built-ins `str(x)`, `upper`, `lower`, `trim`, `reverse`, `repeat`, `contains`, `starts_with`, `ends_with`, `index_of`; `print("a {x}", y)` and `print()`.
  - Arrays: literals, `.len`/`len(a)`, indexing, item assign, `for x in a`, `x in a`.
  - Structs: `struct Point { x: i32, y: i32 }`, `Point { x: 1, y: 2 }`, field read/write, nested, copied on assign.
  - Math built-ins: `abs`, `min`, `max` (i32/i64/f64), `sqrt`, `floor`, `ceil`, `round`, `sin`, `cos`, `tan`, `log`, `log2`, `log10`, `exp`, `pow` (f64).
  - v13.0 built-ins: decimal `trunc`, `cbrt`, `log1p`, `expm1`, `fmod`, `fmin`, `fmax`, `copysign`, `random_float(lo, hi)`; text `last_index_of(text, part)`; paths/files `path_name`, `path_folder`, `path_extension`, `dir_exists`, `copy_path`, `move_path`. They take and return scalars only and keep the call rules of the v8/v9/v11 built-ins.
  - v14.0 built-ins: decimal `asinh`, `acosh`, `atanh`, `dist(a, b)` (C hypot), `logn(x, base)`; text `replace_once(text, old, new)`, `cap_first(text)`; number parsing `parse_long(text) -> i64` (leading whole number, clamping like `parse_int`).
  - v15.0 syntax: text indexing `text[i]` and slices `text[start:end]` (read-only; helpers `strix_char_at` and `strix_slice`), conditional values `a if cond else b` (lowest precedence, right-associative, C ternary). All take and return scalars only.
  - Input built-ins: `read_line() -> str`, `read_int() -> i32`, `read_f64() -> f64`.
  - Comments: `//` line comments; since v13.0 `/* ... */` block comments (non-nesting, may span lines, unterminated → E0108). Literals: decimal, hex `0x`, binary `0b`/`0B`, octal `0o`/`0O`, float, and `_` digit separators between digits in all of them; invalid base digits → E0103 (BAD token, no second parser error).
  - All errors collected and shown together with file, line, column, source line, `^` marks, `help:` note, count. Colors in a real terminal (Windows consoles get VT processing turned on by `colorSupported`). Build-anyway prompt `[y/N]` for checker-only errors. Colors and prompt are tested in a REAL hidden Windows console (`console_windows_test.go`).
  - Additional built-in (v7.0): `exit(code)` stops the program with exit code `code` (i32; 0 = success). `strixc run` returns that code. `exit` is reserved for libraries like other built-ins.
  - CLI: `strixc file.st`, `-o`, `--keep-c` (saves `<out>.c`), `--emit-c`, `--tokens`, `--opt <0-3>`, `--native`, `--debug`, `strixc run file.st` (compile in temp and run at once, forwards stdin/stdout and exit code), `strixc check file.st`, `strixc libs [python|cpp|cs]`, `--version` (prints `strixc 14.0.0`), `--help` (header `strixc - the Strix compiler (v14.0)`).
  - `strixc` always writes the C to a temp folder, calls gcc (`-Wall -Wextra -O3 <temp>/out.c -o out -lm` by default, plus `-lwinhttp -luser32 -lgdi32` on Windows; with `--native` add `-march=native`, with `--debug` add `-g` and `-O0` unless `--opt` is given), writes `int main(int argc, char **argv)` with `strix_args_init(argc, argv);`, and deletes the temp folder. `--keep-c` saves a copy; `--emit-c` prints C only. `gccArgs(opts, cPath, out)` builds the arguments; `buildOpts{level, native, debug}`.
  - Tests: 41 golden cases (30 clean compiled+run warning-free, 11 error files), `tests/modules_test.go` (catalog counts 201/30/30, all 261 libraries compile+run warning-free, local libraries, library errors), CLI tests (incl. `run`, `--keep-c`, `libs`, `check`, `--opt`/`--native`/`--debug`, piped output has no colors), prompt tests, real-console color+prompt test (`console_windows_test.go`), deep-inference test (`tests/infer_test.go`), lexer and diag tests; `go run ./tools/fidelity -rounds 100` is the separate library fidelity pass (100 is the default).
- **Next step:** see Roadmap. Nothing is in progress.

### Confirmed decisions
Original v0.1 decisions (1–17) still hold unless a later decision changes them:
1. Type inference is on (decision 18); explicit types are optional. 2. No `mut`; mutability is the default, `const` is immutable. 3. No semicolons; a newline ends a statement. 4. `print` adds a newline; now also accepts many values separated by commas (decision 35). 5. Never stop at the first error; show all; ask `Build anyway? [y/N]` when C can still be made. 6. gcc builds the generated C in tests (with `-lm`); skip with a message if gcc is missing. 7. Functions with `fn`; top-level statements run in `main`. 8. `for i in a..b` is `i32`, end exclusive; `..=` inclusive; `step n` added in v1.0. 9. `str` values exist; literals inside `{...}` cannot contain quotes. 10. Structs exist. 11. `i32`, `i64`, `f64`; decimal and hex. 12. Casts `i32(x)`, `i64(x)`, `f64(x)`; no implicit casts, except an integer literal (also `-5`) adapting to `i64`. 13. `//` only. 14. `else if` chains. 15. Prompt default `N`, no `--yes`. 16. Colors only in a terminal. 17. Public repo.

v0.9 decisions (user request, 2026-12-25):
| # | Decision |
|---|----------|
| 18 | **Variables are Python-style.** `x = 1` creates a variable and infers its type. `x = 2` reassigns it. `x: i32 = 1` declares with an explicit type. `let` and `mut` are removed; the parser gives a friendly hint if they are used. |
| 19 | `const NAME = value` (and `const NAME: type = value`) makes a constant. Assigning to a constant is E0301. |
| 20 | Block scope: `x = ...` in an inner block reassigns an outer `x` if one exists. `x: type = ...` always makes a new variable in the current block (shadowing); same-block redeclaration is E0403. |
| 21 | Function parameters are normal mutable variables. `for` loop variables are read-only. |
| 22 | Integer literal rule: a plain integer literal (also `-5`) becomes `i64` when it does not fit `i32`, and it adapts to an expected `i64` target (annotation, assignment, binary op with an i64 side, function arg, return, struct field, array item, min/max, `in` with an i64 array). |
| 23 | `%` works only on `i32`/`i64` (error E0319 on `f64`). `/` on integers cuts off the decimal part. |
| 24 | Str: `+` joins (allocates, never freed — documented), `== !=` by text, `.len`, `+=`. |
| 25 | Arrays are fixed-size, one type per array, no array parameters/returns, no whole-array copy (`b = a` is E0306), no bounds check, index must be `i32`. |
| 26 | Structs: top-level declarations, all fields required in a value, named fields, nested structs allowed, no cycles by value, no arrays as fields, no printing/`==` of structs. Struct literals are not allowed in `if`/`while`/`for` headers (parser `noStructLit` flag) because `{` starts the body. |
| 27 | Built-ins: `abs(x)`, `min(a, b)`, `max(a, b)` on i32/i64/f64; `sqrt(x)` on f64. Built-in names cannot be used for functions or structs. |
| 28 | Compiler version is `0.9.0`; `--version` flag added; gcc is called with `-lm`. |
| 29 | Docs: `docs/GUIDE.md`, `README.md`, and `build.cmd` for one-step Windows builds. |

v1.0 decisions (user request, 2026-12-25):
| # | Decision |
|---|----------|
| 30 | Version `1.0.0`; codegen header v1.0. C header includes `<stdarg.h>` and `<ctype.h>` for new helpers. |
| 31 | `strixc run <file.st>` compiles in a temp folder and runs the program at once: program stdin/stdout/stderr are passed through, the program's exit code is returned. `run` rejects `-o`, `--keep-c`, `--emit-c`, `--tokens`. |
| 32 | `--keep-c` saves the generated C next to the output as `<out>.c` and prints `kept C in <out>.c`. Default still uses a temp C file that is deleted. |
| 33 | `switch` statement: `switch v { case a, b { ... } else { ... } }`. No fallthrough, optional `else`, several values per case (any expressions), empty switch allowed, value evaluated once (temp var in C), works on i32/i64/f64/bool/str (f64 compares with `==`). Emitted as an if/else-if chain. `break`/`continue` in a case belong to the enclosing loop. `switch` with `else` where all arms return counts as always returning. No `default` keyword (E0247). |
| 34 | `for i in a..b step n` (and `..=`): optional i32 step expression; positive counts up, negative counts down, decided at run time with a temp step variable; default step 1. Literal `step 0` is E0345; non-i32 step E0344. Runtime step 0 would loop forever (documented). |
| 35 | `print(a, b, ...)`: values separated by one space, newline at end. `print()` and `print("")` each print one empty line. In `print`, a plain string argument (a `StringLitExpr` that is the whole argument) is printed as text with `{expr}` parts filled in; other arguments are expressions. A string used inside a bigger expression (`"a" + b`, `"x" in s`) is a normal str value. |
| 36 | `{expr}` interpolation works in ANY string value, not only print. Such a `StringLitExpr` has `HasInterp` and `Parts`; codegen builds it with `strix_str_format` / `strix_str_concat`. Plain strings keep `Value`. |
| 37 | `in` operator at comparison precedence (same as `<`): `x in array` (items i32/i64/f64/bool/str; not arrays of structs), `part in text` (substring). Right side must be array or str. Integer literal (also `-1`) adapts to an i64 array item type. Codegen uses `strix_in_*` helpers or `strstr(...) != NULL`. |
| 38 | Bitwise `& | ^ << >>` and unary `~` only on i32/i64, same type on both sides. Precedence matches C exactly (low to high): `||`, `&&`, `|`, `^`, `&`, `== !=`, `< <= > >=` and `in`, `<< >>`, `+ -`, `* / %`, unary `- ! ~`, postfix. Compound `&= |= ^= <<= >>=` supported. Codegen wraps mixed bitwise/shift children in parentheses to keep gcc `-Wparentheses` quiet. |
| 39 | `str` comparisons: `== != < <= > >=` via `strcmp`. |
| 40 | String built-ins: `upper(s)`, `lower(s)`, `trim(s)`, `reverse(s)` -> str; `repeat(s, count: i32)` -> str (count <= 0 gives ""); `contains`, `starts_with`, `ends_with` -> bool; `index_of(s, part)` -> i32 (-1 when missing). `str(x)` turns i32/i64/f64/bool/str into text (`%d`/`%lld`/`%g`/"true"/"false"). `len(x)` for arrays and str -> i32. Wrong argument types are E0353. |
| 41 | Math built-ins on f64 only: `sqrt`, `floor`, `ceil`, `round`, `sin`, `cos`, `tan`, `log`, `log2`, `log10`, `exp`, `pow(a, b)`. They map straight to C `<math.h>` (or a helper for min/max). |
| 42 | Input built-ins: `read_line()` reads one line with `fgets` into a 4096-byte buffer, removes `\n`/`\r`, returns a new string; at EOF or error returns `""`. `read_int()` / `read_f64()` read one line and parse with `strtol`/`strtod`; return 0 / 0.0 when there is no number or at EOF. All take 0 arguments. |
| 43 | Codegen `reservedNames` now also lists all built-in names (`pow`, `log`, `min`, `len`, `str`, `read_line`, ...) and libc functions used by helpers (`fgets`, `strstr`, `strtol`, `exit`, ...), so a user variable named `pow` becomes `pow_st` in C and does not hide the C function. |
| 44 | Docs: new `docs/COMPILING.md`; `docs/GUIDE.md` starts with a line-by-line reading of `fn fib(n: i32) -> i32 {` and a table of type-name letters and numbers; `README.md` updated. |
| 45 | `for` range start and end (and step, when present) are ALWAYS stored once in temp variables before the loop starts, with or without `step`. Changing a bound variable inside the loop does not change the bounds. |
| 46 | The checker's scope stack is strict: `pop()` always sets `scope = scope.parent` (nil after a top-level pop). Functions and top-level code never share a scope. |
| 47 | Argument evaluation order inside one `print(a, b)` or one `{a} {b}` string is C's order (gcc evaluates right to left in practice). Documented as a limitation; write calls in separate statements when the order matters. A real fix (temps in source order) is on the roadmap. |

v1.1 decisions (user request, 2026-12-25: simpler Python-style input/types/return, test colors and build-anyway prompt):
| # | Decision |
|---|----------|
| 48 | (Changed by decision 57: `def` is removed; only `fn` is used.) New keyword `elif`. `fn name(params):` + indented body is the Python-style function. Types may be left out. Annotations still accepted. A `fn` with no `->` infers its return type from its `return` values; no value return → void. Untyped params infer from calls. |
| 49 | Suites: `fn`, `if`, `elif`, `else`, `while`, `for`, `switch`/`case` accept `{ ... }`, `:` + indented block, or `:` + one statement on the same line. Indentation is measured with token columns (spaces only). `elif` = `else if`; for `else if`, the body lines up with `else` (the whole `else if` is one statement). `switch v:` + indented `case ...:` / `else:` arms added; the brace form still works. |
| 50 | Indentation errors: lexer E0107 tab in indentation (help: use spaces, 4 per level); parser E0255 missing indented body after `:`; parser E0256 unexpected indent (top-level col > 1, or line more indented than the block, help shows the block column); E0257 `elif` with no `if`; E0258 `else`/`elif` not lined up with its `if` or no matching `if`; E0220 changed to `expected ':' and an indented body for 'if', or '{', found ...`; `fn` inside a block is E0221; a `def` statement gets the E0250 hint. |
| 51 | Type inference (`check/infer.go`): a light walk repeats over the whole program (stops when no type changes; round limit `4*slots + 20` so long call chains resolve) before the normal check, then writes the results into the AST (`FnDecl.Params[i].Type`, `FnDecl.RetType`). Untyped param: type of the call arguments; all small int literal calls → i32 (`paramLit`); a big literal (> maxI32) → i64; if any argument in a call is i64, small integer literals in that same call also count as i64 (`add(big, 1)`), but a small literal in an i64 call becomes a *flexible* i64 (`paramFlex`) only while the parameter is unknown or literal-only: a later real i32 value drops it back to i32 (`show(1, big)` + `show(n, 2)` → a i32, b i64), and a big literal settles it as i64; a real i32 param never follows a literal sibling; literal-only i32 promotes to i64 when a later call passes i64; two real types → E0355 at the parameter; still unknown → E0357 at the parameter in `checkFn` (only for functions inference ran on). Inferred return (any `fn` with no `-> type`, decision 57): first typed return value sets the type; literal i32 return promotes to i64 when another return is i64; a conflicting return keeps the first type and the checker reports the wrong return with E0333; no value return → void; returns exist but type unknown → E0358 at the end of `checkFn`, only when all params resolved and the body added no errors. Recursion, mutual recursion and 300+ call chains converge. Top-level calls before the `fn` work. |
| 52 | `resolveType` keeps `t.Len` for an array type when > 0 (inferred array types carry their length; annotations have 0 and take the length from the value). Array params/returns are still E0413/E0414. |
| 53 | Checker cascade guards: `checkBinaryTypes` returns InvalidType silently when either side has InvalidType; `checkReturn` skips E0333 when the value type is InvalidType. Unknown inferred types no longer print errors that say `invalid`. |
| 54 | Windows colors: `colorSupported(f)` in `tty_windows.go` turns on `ENABLE_PROCESSED_OUTPUT | ENABLE_VIRTUAL_TERMINAL_PROCESSING` (0x1 | 0x4) with `SetConsoleMode` (kernel32 proc; `syscall` has no wrapper) for a real console; `printErrors` uses `colorSupported` instead of `isTerminal`. `tty_unix.go` has `colorSupported` = `isTerminal`. Real-console test `console_windows_test.go`: the parent test starts a copy of the test exe with `CREATE_NEW_CONSOLE` + `HideWindow` (hidden console; `AllocConsole` fails with Access denied when `go test` runs from Git Bash), the child opens `CONOUT$`, runs `run(...)` with `n` then `y`, reads the screen buffer (`ReadConsoleOutputCharacterW` / `ReadConsoleOutputAttribute`) and checks the exact cell colors (red error code, bold message, cyan `-->`, blue line numbers/`|`, red carets, green `help:`, red summary word, plain rest), no raw escape text, prompt text, and never/always build + debug program output. `screen.clear()` wipes the screen between runs. |
| 55 | Version `1.1.0`; usage says v1.1; codegen header v1.1; all `tests/cases/*.c` goldens updated (only the header line changed). New example `examples/python_style.st`. New golden cases: `py_def`, `infer` (with `.c` goldens), `errors_py`, `errors_tab`; `errors_parse.err` regenerated (new E0220 text + top-level E0256). |
| 56 | Audit fixes (post-audit pass). `parseIfAt` remembers whether the then-body was `{ ... }` (`braced`): a keyword with column < headerCol always belongs to an outer `if`/switch arm, so it is left alone; an indented body attaches `else`/`elif` only when the column equals headerCol and reports E0258 when it is larger (then parses it); a braced body keeps the C rule for columns >= headerCol. Stray `else` in a statement position is E0258 "`else` has no matching `if`". `parseSuite` no longer has the unreachable dead dedent branch. Inference adds `paramFlex` (see decision 51), a slot-derived round limit, and `Checker.inferred` so skipped duplicates/builtin clashes get no E0357/E0358; E0358 is emitted at the end of `checkFn` only when `unresolved == 0` and the body added no errors. `console_windows_test.go` skips when gcc is missing, runs the child with a 90s timeout, and reads the 40 rows above the cursor instead of only the visible window. New case `nested_if`, new `tests/infer_test.go` (320-deep chain), `infer.st` + `errors_py.st` extended, docs/AGENT updated (E0258, flex rule). |
| 57 | User request (2026-12-25): keep `fn` because it is the original keyword; do not use `def`. `def` is removed as a function keyword. The lexer still has a `DEF` token only so the parser can give one clear error: E0250 "`def` is not Strix; functions use `fn`" with help "write `fn name(...)` instead of `def name(...)`"; `parseFn` reports it and still parses the rest of the function (body, params) so no follow-up errors appear. `fn` now covers both styles: `fn fib(n):` + indented body (or one line, or `{ ... }`) and the classic `fn fib(n: i32) -> i32 { ... }`. A `fn` with no `-> type` now infers its return type from its `return` values (no value return → void), same rules as decision 51 used to describe for `def`; `-> type` is still accepted. `fn` inside a block is E0221; `def` inside a block gets the E0250 hint. Version `1.1.1`; test case `py_def` renamed to `py_fn`; new error case `errors_def`; all goldens regenerated; `examples/python_style.st`, docs/README/GUIDE/COMPILING and AGENT use `fn`; docs say `def` gives E0250. |
| 58 | User request (2026-12-25): "remove the f64 shit... too complicated" (after asking what `f64` is). User chose: hide `f64` from docs and examples, keep decimals working. README, GUIDE and COMPILING contain no `f64` substring: decimals are shown as literals (`2.5`), type notes use only whole numbers (`price: i32 = 10`, `fn add(a: i32, b: i32) -> i32:`), decimal math says "write the decimal point" (`sqrt(16.0)`), `read_f64` and `f64(x)` are not documented, struct examples use `price: i32`. `examples/fib.st` and `examples/math.st` have no `f64`. Error messages/hints in check.go, parser/expr.go and parser/parser.go dropped `f64`: valueHint says `write a decimal number, like 2.5`; castHint says `both sides must be the same kind of number: two whole numbers, or two decimal numbers (write 2.0)`; math builtins say `needs a decimal number` / `write the value with a decimal point, like 2.0`; switch says whole numbers/decimal numbers; type list note omits `f64`; E0310 says `not a valid decimal number`. Language rules did not change (`2.5 + 1` is still an error). Version `1.1.2`. Goldens `errors_more.err`, `errors_semantic.err` regenerated. |

### Open questions (asked 2026-12-25, waiting for answers)
- **Q1. Functions in v0.1?** Addressed: functions exist.
- **Q2. `for` loop?** Addressed: `..`, `..=`, `step n`, `for item in array` exist.
- **Q3. String variables?** Addressed: `str` values exist. Open: automatic string memory management in a later version?
- **Q4. Structs?** Addressed: exist.
- **Q5. Type size/literals:** `i32`, `i64`, `f64` now; open: `u32`/`u64`/`f32`?
- **Q6. Casting:** `f64(x)`, `i32(x)`, `i64(x)` exist.
- **Q7. Comments:** `//` only; open: add `/* ... */`?
- **Q8. `else if`:** works.
- **Q9. Constants:** `const` exists.
- **Q10. Build-anyway prompt:** default `N`, no `--yes` flag; open: keep or add `--yes` for CI?
- **Q11. Install Go now?** Addressed: Go 1.27.5 is installed.
- **Q12. GitHub:** public.
- **Q13. Terminal output:** ANSI colors in a real terminal only; open: add `--color=always|never|auto`?
- **Q14.** Should `break`/`continue` also work with labels for nested loops? (Not yet.)
- **Q15 (new).** Dynamic lists/maps, string split/join, array params/returns, freeing strings, nested arrays (for example `[[i32]]`)? Wait for the user.
| 59 | Module system (v3.0.0). User asked for libraries + ports of 100 Python, 30 C++, 30 C# libraries, v3+, and a polished release. Design: `use name` (bundled) and `use "file.st"` (local path); calls via `mod.fn(...)`; library functions renamed `strixm$<mod>$<fn>` (non-static in C to avoid unused-function warnings); loader rewrites qualified calls and own-library calls; structs merge globally (unique names); library files hold functions/structs/use only. Library functions cannot share a builtin name (E0508). |
| 60 | Library search: `LibraryBases` = dir of compiled file, cwd, cwd/.., `$STRIX_STD`, exe dir; `LibraryRoots` puts all `lib`, `lib/python`, `lib/cpp`, `lib/cs` roots first across all bases, then base dirs. Reason: a local `examples/math.st` hijacked `use math` and broke the bundled library. Bundled libs always win for plain names; local paths still work relative to the file. |
| 61 | Bundled library scope: 160 compact working modules (4-9 typed pure functions each, no printing, no top-level statements), honest as "ported subsets" not full library rewrites. Python `struct` port renamed `pystruct` because `struct` is a Strix keyword. Exports named with `f64` were renamed `apply_decimal` (operator) and `cmp_decimal` (cpp_compare) so docs can keep hiding the type name. hashlib/hmac/secrets and cipher modules are non-cryptographic teaching subsets. |
| 62 | New builtins: `char_at`, `substr`, `ord`, `chr`, `parse_int`, `parse_float`; codegen fixes: `contains(...)` wrapped in parens `(strstr(...) != NULL)` so `!contains` works; comparison operands that are comparisons wrapped (gcc `-Wparentheses`); unused params get `(void)p;` via `usedNames` walker (`codegen/names.go`); library funcs (`fn.Display != ""`) non-static. |
| 63 | Version `3.0.0` (`strixc 3.0.0`), `codegen.Version = "3.0"` (C header v3.0); CLI `strixc libs [python|cpp|cs]`; docs updated (README, GUIDE section 21, COMPILING, new LIBRARIES.md catalog, new CHANGELOG.md); `f64` stays out of all user docs and `plan-v0.1.md`. |
| 64 | Benchmarks (v7.0.0): equivalent Strix/C/Python programs in `benchmarks/` (`fib(32)`, `collatz` 1..99,999 (must stay in i32 range; 300k overflows i32 and loops forever), `loop` 20M, `primes` <200k, `dot` 1024 ints x 20000). Baseline `results_before.json` = v3.0.0 gcc `-O2`; `results_after.json` = v7.0.0 gcc `-O3`; `results_opt_levels.json` = controlled 15-round `--opt 2` / `--opt 3` / `--opt 3 --native`. Scalar benchmarks match C within noise; in the after run they are ~14x-61x faster than CPython (fib ~14x, collatz ~23x, loop ~61x, primes ~16x; before run 12x-76x; dot >200x in both). Controlled best times: `dot` 19.59 -> 16.13 ms at `-O3` (1.21x) and 15.23 ms with `--native` (1.29x); `loop` 32.57 -> 19.36 ms with `--native` (1.68x); scalar 1.00-1.01x. No 100x claim. |
| 65 | v7.0.0 compiler changes: default gcc `-O3` (was `-O2`); new `--opt <0-3>`, `--native` (`-march=native`, opt-in, not portable), `--debug` (`-O0 -g`, or `--opt` level + `-g`); `gccArgs(opts, cPath, out)` + `buildOpts{level, native, debug}`; flags allowed with compile and `strixc run`; bad `--opt` value/missing value exit 2. New built-in `exit(code)` (i32 arg, returns void; codegen `exit((int)(code))`; reserved library name). New `strixc check <file.st>` (runCheck: driver.Run only, `ok <file>` exit 0, errors exit 1, bad args/extension exit 2). Library functions now emit `static __attribute__((unused))` (gcc inlines used ones and drops unused ones; no warnings). |
| 66 | 100 new Python-inspired libraries in `lib/python/` (total 200 Python-inspired + 30 C++ + 30 C# = 260): stringcase ... locale (full list in overview and docs/LIBRARIES.md). Each compact subset, 4-10 typed fns, headers `// name - desc` and `// Ported subset of ...`, no tabs, no top-level statements, no builtin/f64 export names. Known limits documented: zlib checksums only, h3 simplified grid, convertdate Gregorian/JD only, jinja2/chevron variable substitution only, geopy spherical model, zxcvbn heuristic not security, hashing/cipher modules teaching subsets. |
| 67 | Fidelity pass: `tools/fidelity/main.go` + `fixture.st` (106 runtime assertions, covering 41 of the 100 new modules). Each round validates catalog (200/30/30), headers/origin/no tabs/export rules, imports every library alone through driver.Run (check+codegen), checks `strixm$name$` symbols and no `strixm_`, checks each module appears once as `**`name`**` in docs/LIBRARIES.md, runs compiled fixture expecting `FIDELITY OK`; order shuffled each round. Run 35 rounds: 142,730 checks, 0 failures, 7.694s; report in docs/FIDELITY.md. |
| 68 | Docs v7.0.0 done by DocsV7: README, GUIDE, COMPILING, LIBRARIES (all 260 entries regenerated from real headers/exports), CHANGELOG v7.0.0. New docs/BENCHMARKS.md and docs/FIDELITY.md. `f64` stays out of README/GUIDE/COMPILING/LIBRARIES/CHANGELOG/plan-v0.1/BENCHMARKS/FIDELITY. |
| 69 | Version `7.0.0` (`strixc 7.0.0`), `codegen.Version = "7.0"`, usage v7.0; all 27 `.c` goldens header v7.0; tests updated: `TestLibraryCatalog` 200/30/30, `TestCLILibs` 200/30/30/260, new `TestCLIOptCheckAndBuildFlags` (check clean/bad/args, --opt 2/9/missing, --debug, --native). Known slow spot kept honest: string `s +=` loop is O(n^2) (50k appends 1478.72 ms vs Python 83.53 ms) - documented in BENCHMARKS/CHANGELOG/roadmap, not hidden. |
| 70 | v8.0.0 (user: add GUI/internet/files and keep refining): new built-ins in `check.builtins` + `check.capBuiltins` table (args + return type + usage): `arg_count() -> i32` user args count, `arg_at(i: i32) -> str` 0-based user arg, `""` out of range; `env(name: str) -> str`; `read_file(path) -> str` ("" missing/empty; malloc'd, never freed), `write_file(path, text) -> bool`, `append_file(path, text) -> bool`, `file_exists(path) -> bool` (files only via fopen; false for folders), `remove_file(path) -> bool`, `make_dir(path) -> bool` (\_mkdir/mkdir; false if exists); `http_get(url) -> str`, `http_post(url, body, content_type) -> str`, `http_status() -> i32`, `http_error() -> str` (WinHTTP on Windows; timeouts 5/5/10/20s; 0 status on failure; https and http; non-Windows stubs); `gui_open(title, w, h) -> bool`, `gui_label(x, y, text) -> i32`, `gui_button(x, y, w, h, text) -> i32`, `gui_entry(x, y, w, text) -> i32`, `gui_set_text(id, text) -> bool`, `gui_text(id) -> str`, `gui_wait() -> i32` (clicked button id, 0 window closed, -1 no window), `gui_close() -> void` (Win32 controls, ids from 100; non-Windows stubs). `codegen` helpers groups `args`, `files`, `http`, `gui`; feature helpers marked `static __attribute__((unused))` to avoid unused warnings; includes conditional (`direct.h`/`sys/stat.h`, `windows.h`, `winhttp.h`, `wchar.h`). `main` takes args; args helper always emitted. `gccArgs` links `-lwinhttp -luser32 -lgdi32` on Windows. |
| 71 | v8.0.0 safety choices: GUI window interaction was NOT visually tested (no window opened during checks); safe fallbacks (invalid id -> ""/false, `gui_wait()` no window -> -1) are run-tested and `examples/gui.st` compiles warning-free. HTTP was tested against a local Go `httptest` server (GET, POST content type, root, query, 404, failure) and manually against `https://example.com` (200, 577 bytes). Docs state HTTP/GUI are Windows-only, GUI console stays open, and evaluation order means `http_get` and `http_status()` must be in separate statements. |
| 72 | v8.0.0 tests/examples/docs: `capabilities_test.go` adds four tests (files/args/env, HTTP local server, GUI safe/compile, new builtin checks+inference); 19 examples (new files/web/gui); 27 existing `.c` goldens regenerated for v8.0 header + args helper/main signature (delete untracked modules.c/text_tools.c if created by STRIX_UPDATE). Fidelity tool defaults to 100 rounds, uses fresh `STRIX_FIDELITY_DIR` per round and Go `httptest` `STRIX_TEST_URL` on Windows; fixture 134 assertions; run result 100 rounds, 407,800 checks, 0 failures, ~4 min, report `docs/FIDELITY.md`. Docs v8.0 by DocsV8 (README, GUIDE section 20 new + old 20/21 renumbered to 21/22, COMPILING, LIBRARIES, CHANGELOG); `f64` grep empty in user docs. |
| 73 | v8.0.0 audit fixes (single AuditV8 pass) and polish pass: `arg_at` guard rewritten (`strix_argc_value < 2 || i < 0 || i >= strix_argc_value - 1`) so `arg_at(2147483647)` no longer overflows `i + 1` and segfaults; regression checks added (`arg_at(2147483647)`, `arg_at(2147483646)`, `arg_at(-1)`). GUI WndProc no longer calls `PostQuitMessage` in `WM_COMMAND`/`WM_DESTROY` (it left a stale `WM_QUIT` so the next `gui_wait()` returned -1 after any click/close); `gui_close` still drains leftover messages; emit-C test asserts no `PostQuitMessage` and presence of `PeekMessageA`. `file_exists` uses `stat` + `S_IFREG` (regular files only; folders false on POSIX too, matching docs); files helper includes `sys/stat.h` on all systems and `stat` is reserved. New `check/builtins_test.go` keeps `capBuiltins` arity/usage/return in step with `builtins`. New `tools/polish/main.go` + `docs/POLISH.md`: 100 rounds, 37,100 checks, 0 failures (~6–8s) covering gofmt, docs/version markers, hidden-name absence, 260 catalog markers, 19 examples type-check+codegen, 19 v8 built-in names in GUIDE. Not done: full builtin metadata unification, embedded C helper extraction from codegen.go, gcc/build of examples inside polish (polish checks/type-generates only; full tests/gcc cover compile), GUI visual test. |
| 74 | v9.0.0 toolkit release: new built-ins time/random (`time_now`, `time_ms`, `sleep_ms`, `random_seed`, `random`, `random_int`), text (`replace`, `count`, `split_get`, `split_count`, `pad_start`, `pad_end`), arrays (`join_text`, `sum`, `sort`), folders/paths (`read_dir`, `file_size`, `current_dir`, `path_join`, `remove_dir`), URL (`url_escape`, `url_unescape`). Renamed away from existing library exports: `split_part`->`split_get` (cpp_sstream), `pad_left`/`pad_right`->`pad_start`/`pad_end` (cpp_format, cs_string, pydash, tabulate, wcwidth), `join`->`join_text` (pathlib), `url_encode`/`url_decode`->`url_escape`/`url_unescape` (markupsafe); `count` kept and capabilities-test helper renamed `how_many`. `capBuiltins` entries for time/random/folder/path/URL; explicit checker cases for text/array built-ins; `inferBuiltinType` cases for all non-cap built-ins; `sort`/`sum`/`join_text` check array argument types (local arrays only), `sort` returns void. C helper groups: `time`, `random` (xorshift64*), `strings2`, `url`, `arrays`, `dirs`; files helper gained `file_size` (`_stat64`/`stat`, -1 for missing/folder), `current_dir`, `path_join`, `remove_dir`; conditional includes for time/dirs/unistd/sys/time/dirent/windows. Version `9.0.0`, C header v9.0, usage v9.0, UA `Strix/9.0`; all 27 `.c` goldens header v9.0. `toolkit_test.go` (runtime, 19 type-error cases, inference); new `examples/data_tools.st` (20 total); fidelity fixture 164 assertions; polish `guideBuiltins` now 44 names and 20 examples. Docs updated to v9.0 (README, GUIDE new section 21, old 21/22 -> 22/23, COMPILING, LIBRARIES, CHANGELOG). |
| 75 | v10.0.0 (user: look at popular Python libraries and add the last missing one with full functionality): chose `logging`, a major missing Python standard-library module (the final v10 addition), as the 201st Python-inspired and 261st bundled library. Full stateless toolkit (48 public functions): levels (NOTSET 0, DEBUG 10, INFO 20, WARNING 30, ERROR 40, CRITICAL 50, WARN/FATAL aliases), thresholds/filters, UTC time text, Python-style record templates (`asctime`, `created`, `msecs`, `levelname`, `levelno`, `name`, `message`, `funcName`, `lineno`), `%s`/`%r`/`%d`/`%i`/`%f`/`%%` formatting, escaped JSON lines, stream text, file append handlers, size-based rotating files (`.1`..`.N`). No new built-ins/syntax; library calls v8 file builtins and v9 time/`pad_start` builtins. `log` is a built-in (natural log), so logger calls are `log_line`/`debug`/`info`/etc. New `logging_test.go` (64 output lines including negative times, control-byte escapes, `format_values` edge cases, and rotation-off append); fixture 184 assertions (20 new logging checks); version `10.0.0`, C header v10.0, UA `Strix/10.0`; all 27 `.c` goldens header v10.0; docs/catalog 261 (201 Python-inspired); fidelity/polish reports regenerated. Single AuditV10 pass fixed negative `created` timestamps (`-0.001` not `-1.999`), stale COMPILING/GUIDE version text, lossy JSON/`%r` control escapes, stale fidelity report scope text, and documented `%`-format conventions. Limits: stateless (no global logger registry), UTC only, size rotation only (no timed/email/network handlers), tested on Windows only; `%`-formatting has no width/precision flags, `format_message` fills only the first placeholder, and `format_values` values cannot contain `|`. |

| 76 | v11.0.0 (user: complete every library architecture, add/improve language features, do not stop): 11 new compiler built-ins (math `atan`, `asin`, `acos`, `sinh`, `cosh`, `tanh`, `degrees`, `radians`, two-arg `atan2`; text `trim_start`, `trim_end`) in check/check.go, check/infer.go, codegen/codegen.go (`atan2` and `pow` share two-decimal checks; trim helpers in helperDefs; reserved names). Catalog stays 261; 16 libraries upgraded in place: hashlib (SHA-256/SHA-1/MD5, 9 exports), hmac (HMAC-SHA256 + verify_sha256, 7), cs_crypto (digest wrappers, 8), cmath (22), statistics (18), random (12), json (12), pathlib (13), glob (8), shutil (10), pyfiglet (6), tqdm (10), rich (10), prettytable (7), terminaltables (13), tabulate (8). List-style library input remains scalar-only CSV text; SHA/HMAC are one-shot whole-string; glob one folder non-recursive; shutil text files; tables comma cells; pyfiglet ASCII block font; rich/tqdm plain text. Non-public helpers start with `_`. `TestLibraryDocsMatchExports` enforces docs Functions == public exports for all 261; `library_architecture_test.go` builds/runs new built-ins, digest/HMAC, glob/shutil file calls with exact output; fixture 184 -> 228 assertions. Version 11.0.0, C header v11.0, UA `Strix/11.0`, all 27 `.c` goldens v11.0. Docs v11.0 (README, GUIDE, COMPILING, LIBRARIES, CHANGELOG, AGENT); docs `f64` grep clean. Known limits stated (no streaming/binary/recursive glob/true FIGlet). |
| 77 | v12.0.0 (user: "i told oyu dont stop, and use sub agents while you still odoing work i want you to add over 1k new feeatures"): 10 parallel subagents added **1,740 new public functions** across all 261 libraries without changing the catalog (201/30/30), growing public exports 1,823 -> 3,563 (every library gained at least 5 new functions and has at least 9 public functions). Functions span math/number theory, regex/text, CSV/JSON, dates/calendars, fractions, validators, colors, seeded utilities, C++-style algorithms, C#-style collections, and more; all stay scalar pure Strix. docs/LIBRARIES.md Functions lists regenerated for all 261 entries. Fixes during expansion: pathvalidate.strip_extension, cs_guid.is_empty_guid, pathlib.is_root("C:/"), anytree.rename_node("/", name), cpp_iterator local step rename. Three names with hidden decimal type substring renamed: clamp_decimal, json_number_decimal, abs_diff_i64. New library_features_test.go (TestCLIv12LibraryFeatures, 27 libraries across 10 batches); TestLibraryArchitectureScale enforces >= 3,500 public functions and >= 9 per library; docs test rejects duplicate names. Fixture 228 -> 254 assertions. Version 12.0.0, C header v12.0, UA Strix/12.0, all 27 .c goldens v12.0; docs v12.0; reports regenerated. |

| 78 | v13.0.0 (user: keep adding features, improve, bug test, do not stop until 8:30 pm): language release. Lexer: `/* ... */` block comments (non-nesting, newline counting, unterminated E0108), `_` digit separators between digits in decimal/hex/binary/octal/float literals, `0b`/`0B` and `0o`/`0O` literals; invalid or missing base digits give E0103 and a BAD token (no duplicate parser error). Parser strips `_` for values and emits C-safe decimal for binary/octal literals. 16 new built-ins in check/check.go, check/infer.go, codegen/codegen.go (`trunc`, `cbrt`, `log1p`, `expm1`, `fmod`, `fmin`, `fmax`, `copysign`, `random_float`, `last_index_of`, `path_name`, `path_folder`, `path_extension`, `dir_exists`, `copy_path`, `move_path`); new C helpers in files/random/index_of groups; reserved names updated. New language_features_test.go (TestCLIv13LanguageFeatures, TestV13BuiltinChecks), lexer tests, golden case num_bases (39 cases), fixture 254 -> 264 assertions. Version 13.0.0, C header v13.0, UA Strix/13.0, goldens v13.0; docs v13.0; reports regenerated. |

| 80 | v15.0.0 (user: keep adding features, improve, bug test, do not stop until 8:30 pm): language release. Syntax: text indexing `text[i]` (returns one-character `str` via `strix_char_at`; E0326 non-i32; E0306 assign to character), text slices `text[start:end]` (`ast.SliceExpr`; optional sides; `strix_slice` in its own `slice` group with `has_start`/`has_end` flags; negative -> 0, end clamped, `end <= start` -> `""`; E0325 non-str, E0326 non-i32, E0213 step, E0304 assign), and conditional values `a if cond else b` (`ast.CondExpr`; `parseCond` lowest precedence, right-associative; E0320 condition bool, E0347 branch types via shared `ast.CondResultType` with i64 literal adaptation, E0259 missing else/empty else). No new built-ins or library changes. New `language_v15_test.go` (3 CLI tests + error cases); fixture 274 -> 284 assertions; goldens stay 41 (27 `.c` v15.0 headers); version 15.0.0, C header v15.0, UA Strix/15.0; docs v15.0. |
| 79 | v14.0.0 (user: keep adding features, improve, bug test, do not stop until 8:30 pm): language release. Syntax: `not in` in parser/expr.go desugars to unary `!` over `in` (same precedence 7; variable named `not` still works); `++`/`--` prefix/postfix statements (`PLUSPLUS`/`MINUSMINUS` tokens; parser lowers to `+= 1`/`-= 1`, integer values only); switch range cases (`SwitchCase.Ranges []CaseRange{Lo, Hi, Inclusive}`; `..` exclusive, `..=` inclusive; i32/i64 only; E0346 on non-whole-number switch, E0343 on mismatched end). 8 new built-ins (`asinh`, `acosh`, `atanh`, `dist`, `logn`, `parse_long`, `replace_once`, `cap_first`); names avoid existing library exports (`hypot`, `log_base`, `parse_i64`, `replace_first`, `capitalize` stay in their modules because E0508 reserves built-in names). Fixes from v13.0 follow-up: block comments before code no longer change indentation (Token.Indent logical indent), same-path copy/move no longer truncate/remove. New language_v14_test.go (4 CLI tests + error cases); fixture 274 assertions (10 v14 checks); golden cases stay 41 (v14.0 headers); version 14.0.0, C header v14.0, UA Strix/14.0; docs v14.0. |

---

## 2. Directory Map

```
strix/
├── go.mod                 # module strix, go 1.27.5
├── main.go                # CLI: strixc <file.st> | strixc run <file.st> | strixc check <file.st> | strixc libs [python|cpp|cs] | -o | --keep-c | --emit-c | --tokens | --opt <0-3> | --native | --debug | --version | --help (v14.0.0, Windows links -lwinhttp -luser32 -lgdi32)
├── tty_windows.go         # isTerminal + colorSupported (enables VT processing on a real console; NUL is not a tty)
├── tty_unix.go            # isTerminal + colorSupported for other systems
├── main_test.go           # CLI tests: usage, --version, --emit-c, --tokens, run, --keep-c, compile+error cases, piped output has no colors
├── main_prompt_test.go    # build-anyway prompt tests (n, Enter, no, empty, y) with simulated terminal stdin
├── console_windows_test.go # REAL hidden Windows console test: colors cell by cell + prompt n/y + debug build (needs gcc)
├── logging_test.go        # v10.0 logging library build+run test: every public function, formats, JSON, files, rotation
├── library_architecture_test.go # v11.0 build+run test for new built-ins, digests/HMAC, glob/shutil files; built-in arity/type/inference checks
├── library_features_test.go # v12.0 build+run test sampling new library features across all 10 expansion batches
├── language_features_test.go # v13.0 build+run test for block comments, number forms, and 16 built-ins; diagnostics and inference checks
├── language_v14_test.go   # v14.0 build+run tests: not in, ++/--, switch ranges with E0346, 8 built-ins with type errors
├── language_v15_test.go   # v15.0 build+run tests: text indexing, slices, conditional values, error codes
├── talk_game_test.go      # builds/runs examples/talk_game.st with scripted input
├── build.cmd              # Windows one-step build: finds Go, runs go build -o strixc.exe .
├── README.md              # short front page (quick start + links, v15.0.0)
├── CHANGELOG.md           # release history (v15.0.0 at the top, then v14.0.0, v13.0.0, v12.0.0, v11.0.0, v10.0.0, v9.0.0, v8.0.0, v7.0.0, v3.0.0 down to v0.9.0)
├── AGENT.md               # Project memory (this file)
├── .gitignore             # Ignores strixc, *.exe, temp files
├── docs/
│   ├── GUIDE.md           # full v15.0 user guide: syntax, `fn` styles/inference, v11/v13/v14 math/text/path tools, block comments and number forms, not in, ++/--, switch range cases, v15 text indexing/slices/conditional values, section 20 files/internet/windows, section 21 v9.0 toolkit calls, section 23 libraries/modules (v10 logging, v11 math/digest/text libraries, v12 all-library expansion), examples, build system
│   ├── COMPILING.md       # compile guide: how strixc calls gcc (-O3 default, --opt/--native/--debug), check, flags, libraries/STRIX_STD, recipes, troubleshooting
│   ├── LIBRARIES.md       # catalog of all 261 bundled libraries (origin, description, exported functions, limits; logging, 16 v11 libraries, all 261 v12 libraries expanded to 3,563 public functions; v13.0 added 16 compiler built-ins, block comments, digit separators, and binary/octal literals; v14.0 adds 8 built-ins and syntax)
│   ├── BENCHMARKS.md      # benchmark method + Strix/C/Python tables + optimizer before/after (v7.0.0)
│   ├── FIDELITY.md        # generated 100-round library fidelity report (261 libraries, 284 fixture assertions; see the file)
│   └── plan-v0.1.md       # old v0.1 plan (historical)
├── lexer/
│   ├── token.go           # Kind, Token (with logical Indent), keyword table (fn/elif/switch/case/step; DEF token only for the E0250 `def` hint; let/mut are NOT keywords); PLUSPLUS/MINUSMINUS (v14.0)
│   ├── lexer.go           # Lex / LexAt; raw STRING text; operators & | ^ ~ << >> ++ -- and compound forms; block comments; digit separators/bases; atLineStart + logical line indent + E0107 tab in indentation
│   └── lexer_test.go
├── ast/
│   ├── ast.go             # Type, Program, FnDecl, StructDecl, PosOf
│   ├── expr.go            # expression nodes; StringLitExpr{Value, Parts, HasInterp}
│   └── stmt.go            # statement nodes incl. SwitchStmt/SwitchCase (Ranges []CaseRange, v14.0), ForRangeStmt.Step
├── parser/
│   ├── parser.go          # statements, parseSuite (brace / indented / one-line) for fn/if/elif/else/while/for/switch, `def` hint E0250, switch arms with ranges (v14.0), ++/-- lowering (v14.0), print args, structs, interpolation
│   └── expr.go            # Pratt expressions (C precedence), `not in` (v14.0), postfix with slices (v15.0), parseCond conditional values (v15.0), array/struct literals, casts, `in`, number bases/digit separators
├── check/
│   ├── check.go           # all semantic checks, collects every error; builtins table; isIntLitLike; checkFn writes E0357/E0358 for unresolved inference
│   └── infer.go           # inferFuncTypes: fixed-point type inference for untyped params and return types of `fn` with no `->` (before checkFn)
├── diag/
│   ├── diag.go            # Pos, Diag, List, Format, Summary
│   └── diag_test.go
├── codegen/
│   ├── codegen.go         # AST -> readable C, helpers only when used (args/files/http/gui groups in v8.0; time/random/strings2/url/arrays/dirs groups in v9.0; trim helpers in v11.0; v13 math/path/index_of helpers; v14 parse_long + strings2 replace_once/cap_first, v15 slice helper group), v15.0 header, library fns `static __attribute__((unused))`, `(void)param;` for unused params, parens fixes, `exit`, Version "14.0"
│   └── names.go           # usedNames walker for unused-parameter `(void)` suppression
├── loader/
│   └── loader.go          # module loader: find/parse/merge libraries, rename fns strixm$<mod>$<fn>, rewrite calls, E0500-E0509
├── lib/
│   ├── python/            # 201 Python-inspired libraries (plain names; pystruct = Python struct); 100 added in v7.0.0, logging in v10.0.0
│   ├── cpp/               # 30 C++-inspired libraries (cpp_*.st)
│   └── cs/                # 30 C#-inspired libraries (cs_*.st)
├── driver/
│   └── driver.go          # Run(): lex -> parse -> loader.Resolve -> check -> codegen, CanBuild rule
├── benchmarks/            # equivalent .st/.c/.py programs: fib, collatz, loop, primes, dot; run_benchmarks.py, compare_opt.py; results_*.json (before/after/opt levels)
├── tools/fidelity/
│   ├── main.go            # library fidelity pass: catalog, headers, per-library load/check/codegen, docs catalog, C symbols, runtime fixture
│   └── fixture.st         # 284 runtime assertions over old/new libraries + v8/v9 built-ins + v10 logging + v11 built-ins/libraries + v12 expanded-library checks + v13/v14 syntax and built-in checks + v15 syntax checks, prints FIDELITY OK
├── tools/polish/
│   ├── main.go            # polish pass: gofmt, v15 docs/version markers, hidden-name grep, 261 catalog markers, 21 examples check+codegen, v8/v9/v10/v11/v13/v14 built-in docs
│   └── (report: docs/POLISH.md)
├── examples/              # 21 programs: hello, loop, fib, math, strings, arrays, structs, logic,
│                          # break_continue, switch, step, bitwise, word_tools, guess (interactive), python_style, modules, files, web, gui, data_tools
└── tests/
    ├── e2e_test.go        # per tests/cases/*.st: golden C, compile+run (-lm), or golden errors
    ├── infer_test.go      # generated 320-deep `fn` chain: inference must resolve every return type
    ├── modules_test.go    # library catalog (201/30/30), all 261 libraries compile+run warning-free, local libraries, library errors
    └── cases/             # 41 cases: hello, arith, control, fib, print_fmt, break_continue, ranges,
                           # arrays, structs, strings, strings2, builtins, math2, numbers64, compound,
                           # constants, shadow, switch, step, bitwise, in_op, input, scope_fn, range_eval,
                           # py_fn, infer, nested_if, modules, text_tools, num_bases
                           # + error files: errors_semantic, errors_parse, errors_break, errors_structs, block_comment_err, base_digits_err,
                           # errors_more, errors_scope, errors_py, errors_tab, errors_def
```

---

## 3. Language Specification (v15.0)

Keywords: `fn return if elif else while for in step break continue print const struct switch case true false i32 i64 f64 bool str use`
(`let` and `mut` are NOT keywords; using them gives hint E0250. `def` is NOT a function keyword: the lexer still makes a DEF token only so the parser can give the E0250 hint "`def` is not Strix; functions use `fn`" and then parse the function normally. `str(x)` is parsed specially because `str` is a keyword.)

### Variables
```strix
x = 5              // new variable, type i32 (inferred)
x = x + 1          // change it
x += 1             // same thing
price: f64 = 10.0  // explicit type
const PI = 3.14    // constant: PI = 3 is error E0301
big: i64 = 5       // literals adapt: big += 1000, big - -1, max(3, big) work
```
- `name = value` with a new name creates the variable in the current block (type = type of value).
- `name = value` with an existing name reassigns it; the type must stay the same.
- `name: type = value` always declares a new variable in the current block. Same-block duplicate: E0403. Inner blocks may shadow.
- `const NAME [ : type ] = value` declares a constant.
- Types: `i32`, `i64`, `f64`, `bool`, `str`, `[T]` (array annotation; length from value), struct name.
- Integer literal: `i32` if it fits (max 2147483647), else `i64`. A literal (also with unary minus, like `-5`) adapts to `i64` in i64 contexts (`isIntLitLike` / `checkValueExpect`). Casts: `i32(x)`, `i64(x)`, `f64(x)` (numbers only; any numeric direction).
- No mixing i32/i64/f64 in one expression without a cast, except literal adaptation.

### Precedence (low to high, same as C)
1. `||`
2. `&&`
3. `|`
4. `^`
5. `&`
6. `== !=`
7. `< <= > >=`, `in`, and `not in`
8. `<< >>`
9. `+ -`
10. `* / %`
11. unary `- ! ~`
12. postfix `f(x)`, `x[i]`, `x.f`, `x.len`

- `+` on numbers adds; on two `str` joins. `- * /` numbers of the same type. `%` only `i32`/`i64`.
- `& | ^ << >>` only `i32`/`i64`, same type. `~` only `i32`/`i64`.
- `< <= > >=` numbers of the same type, or two `str` (strcmp order) → `bool`. `== !=` need the same primitive type (`str` compares text); structs and arrays cannot be compared.
- `in`: left item in right array (items i32/i64/f64/bool/str; not structs) or `part in text` → `bool`. Right must be array/str. `not in` (v14.0) parses as unary `!` over `in` with the same precedence; a variable named `not` still works when not followed by `in`.
- `&& || !` on `bool`. Note: `flags & 1 != 0` is `flags & (1 != 0)` (type error); write `(flags & 1) != 0`.
- `a if cond else b` (v15.0): conditional value, lowest precedence (below `||`), right-associative; `cond` must be `bool` (E0320); both branches must have the same type (E0347), with one whole-number literal adapting to `i64`; only the chosen side is evaluated; codegen `(cond ? a : b)`.
- Text indexing `text[i]` (v15.0): one-character `str` via `strix_char_at`; `i` must be `i32` (E0326); negative/out-of-range gives `""`; read-only (assign gives E0306). Text slices `text[start:end]` (v15.0): `str` only (E0325 otherwise); either side may be empty (`text[:3]`, `text[2:]`, `text[:]`); positions `i32` (E0326); negative counts as 0, end clamps to length, `end <= start` gives `""`; no step (E0213); read-only (E0304); codegen `strix_slice` in the `slice` group. Text positions count bytes, not Unicode characters (same as `char_at`/`substr`).

### Statements
- `x = v`, `x += v` and also `-= *= /= %= &= |= ^= <<= >>=`; `p.x = v`, `p.x += v`, `a[i] = v`, `a[i] += v`
- `x++`, `++x`, `x--`, `--x` (v14.0): prefix/postfix statements lowered to `x += 1`/`x -= 1`; work on variables, array items, and fields; i32/i64 only; constants/loop variables give E0301; not expressions.
- `name: type = value`, `const NAME = value`
- `if c { } else if c { } else { }` — condition must be `bool`. Also `elif c:` in place of `else if c`, and `:` + indented body (or `:` + one statement) for every branch: `if n < 0: return "negative"`. With `else if`, the body lines up with `else` (the whole `else if` is one statement); `elif` lines up with its `if`.
- `while c { }` — also `while c:` + indented body.
- `for i in a..b { }`, `for i in a..=b { }`, `for i in a..b step n { }` (also `..=` with step). `i`, start, end, step are `i32`. Positive step counts up, negative counts down (runtime sign; literal `step 0` is E0345). `for i in 0..10 step 2` → 0,2,4,6,8. `for i in 5..0 step -1` → 5,4,3,2,1. Also `for i in a..b:` + indented body.
- `for item in arr { }` — `item` is a read-only copy of each array item. Also `for item in arr:` + indented body.
- `switch value { case 1 { ... } case 2, 3 { ... } else { ... } }` — value: i32/i64/f64/bool/str; cases do not fall through; `case` values are expressions of the value's type; at most one `else`; empty switch allowed; value evaluated once. `case lo..hi` / `case lo..=hi` range cases work for i32/i64 switch values only (same boundary rules as `for` ranges; can mix with comma values; non-whole-number switch is E0346; mismatched end type E0343).
- Python-style `switch value:` with indented `case 1, 2:` / `else:` arms. Arm bodies can be `:` + indented, one statement after `:`, or `{ ... }`.
- Suites: `{ ... }`, `:` + indented block, or `:` + one statement on the same line. Indentation uses spaces only (tab in indentation is E0107); the block indent is the column of its first line (4 spaces per level by convention); top-level code starts at column 1 (E0256). A missing indented body is E0255; a line more indented than the block is E0256 (the help shows the block column). Classic `{` blocks and indented blocks can be nested in each other. An indented `if` takes an `else`/`elif` only at its own column: a nested `if` leaves an `else` that is further left for the outer `if` (or switch arm); an `else`/`elif` to the right of its `if` is E0258.
- `break`, `continue` — only inside `while`/`for` (E0335/E0336); `for` variables are read-only (E0301). In a switch case they belong to the enclosing loop.
- `return expr` / `return`
- `print("text {expr} ...")`, `print(value)`, `print(a, b, ...)`, `print()`, expression statement, `{ ... }` block
- `""` keys do not exist; no semicolons; one statement per line (blocks `{ ... }` may be on one line).

### Functions
One keyword: `fn`. Python style (no type notes, indented body):
```strix
fn fib(n):
    if n < 2:
        return n
    return fib(n - 1) + fib(n - 2)
```
- `fn` = function; `fib` = name; `n` = parameter; `:` starts an indented body. No type notes needed.
- Parameter types come from the call arguments: all integer-literal calls → `i32`; a big literal → `i64`; a call with an `i64` value makes the parameter `i64` and small integer literals in that same call fit `i64` too (a small literal in an i64 call is flexible: a later real `i32` value for that parameter turns it back to `i32`, and a parameter that gets a real `i32` value always stays `i32`); literal-only `i32` promotes to `i64` when a later call passes `i64`. Two different real types for one parameter → E0355; never called with a typed value → E0357 (help: call it or write `n: i32`).
- A `fn` with no `-> type` takes its return type from its `return` values. First typed return sets it; an integer-literal `i32` return promotes to `i64` when another return is `i64`; a different return type keeps the first type and the wrong return gets E0333; no value return → void; return values exist but their type stays unknown → E0358. Recursive and mutually recursive functions work; top-level calls may come before the `fn`.
- Type notes are still allowed: `fn avg(a: f64, b: f64) -> f64:`.
- One-line body: `fn double(x): return x * 2`. Brace body: `fn double(x): { return x * 2 }`.
- `def` is not Strix. `def name(...):` gives one error: E0250 "`def` is not Strix; functions use `fn`" (help: write `fn name(...)` instead of `def name(...)`). The rest of the function is still parsed, so no other errors follow.

The classic form is the same `fn`:
```strix
fn fib(n: i32) -> i32 {
    if n < 2 {
        return n
    }
    return fib(n - 1) + fib(n - 2)
}
```
- Meaning of the classic line: `fn` = function; `fib` = name; `n` = parameter name; `: i32` = "has type i32" (`i` = integer, 32 = bits); `-> i32` = returns an i32; `{` starts the body.
- A `fn` with no `->` infers its return type from the `return` values (a `fn` with no `return <value>` returns nothing, `void`). Untyped params infer from calls. `fn fib(n: i32) -> i32:` with an indented body also parses. All annotations are optional except that an unknown param or return type is an error (E0357/E0358).
- Top-level only (`fn` inside a block → E0221; `def` inside a block → E0250 hint). Params are mutable variables.
- Return type needs a return on every path (E0410): last statement is `return`, or `if/else` where both branches always return, or `switch` with `else` where every arm always returns. Loops do not count.
- Functions see only params and locals, not top-level variables. Prototypes are emitted, so call order and recursion work.
- No array params or returns yet (E0414). Struct params/returns work.

### Structs
```strix
struct Point {
    x: i32
    y: i32
}
p = Point { x: 1, y: 2 }
p.x = 10
```
- Top-level only; newline or comma between fields; at least one field (E0412); duplicate field E0407; duplicate struct E0404.
- Fields: scalars or other structs; no arrays yet (E0413); no cycles (E0405).
- Struct value needs every field exactly once (missing E0409, duplicate E0408, unknown field E0327). `q = p` copies.
- No struct literals directly in `if`/`while`/`for` headers. No printing/`==` on structs. No `in` on arrays of structs.

### Arrays
```strix
nums = [10, 20, 30]
nums[1] = 25
nums[2] += 5
print(nums.len)      // 3 (i32)
print(len(nums))     // 3
print(20 in nums)    // true
for n in nums { print(n) }
```
- All items must have the same type (E0330); `[]` is E0329. `nums: [i32] = [1, 2]` checks the item type.
- Index must be `i32` (E0326). No bounds check. No whole-array copy/assign (E0306). No array params/returns.
- `.len` on an array is a constant; on `str` it is `strlen` at run time. `.len` cannot be assigned (E0307).

### Strings
- Raw token text keeps escapes; the parser decodes: `\n \t \r \" \' \\ \{ \}` (E0105 unknown).
- `{expr}` interpolation works in ANY string value and in `print` text. `\{` and `\}` are literal braces; `{}` is E0241; missing `}` is E0240; extra tokens inside `{...}` E0242. Only i32/i64/f64/bool/str values can go inside `{...}` (E0340).
- A string inside `{...}` cannot contain quote marks (the outer string ends at the first quote).
- `print(a, b, ...)` adds one space between values and one newline at the end. A plain string argument in print is text (interpolation filled in); `print(x)` prints a str value; `print("x = " + s)` is not allowed (use `"x = {s}"` or `str(x)`).
- `str` values: `+` join (helper `strix_str_concat`, memory not freed), `+=`, `== != < <= > >=` via `strcmp`, `.len`/`len(s)` via `strlen`. `+` with a number is E0314 (use interpolation or `str(x)`).
- `str(x)`: i32 `%d`, i64 `%lld`, f64 `%g`, bool `"true"`/`"false"`, str unchanged.
- String functions: `upper(s)`, `lower(s)`, `trim(s)`, `reverse(s)` -> str; `repeat(s, n)` -> str; `contains(s, part)`, `starts_with(s, prefix)`, `ends_with(s, suffix)` -> bool; `index_of(s, part)` -> i32 (-1 if not found).

### Libraries and modules (v3.0)
```strix
use math
use base64
use "helpers.st"

print(math.gcd(48, 18))     // 6
print(base64.encode("strix")) // c3RyaXg=
print(helpers.double(5))    // 10
```
- `use` is a keyword and a top-level declaration (in a function/block: E0506). Forms: `use name` (bundled library, identifier not a keyword) or `use "file.st"` (path ending in `.st`; module name is the file's base name and must be a valid identifier, else E0507). Paths are tried relative to the file that has the `use`, then cwd, then library roots. Bundled names are looked up in `lib`, `lib/python`, `lib/cpp`, `lib/cs` under each base (dir of compiled file, cwd, cwd/.., `$STRIX_STD`, exe dir) first, then the base dirs themselves. `STRIX_STD` adds a library folder.
- Calls: `mod.fn(args)` only (qualified). Inside a library, plain calls to its own functions work; main-file plain calls to library functions are E0501 (use `mod.fn`). Calling a fn on an unimported name `x.f()` is E0501. `mod.fn` as a value (not a call) or `mod.field` on a struct variable: struct field access still works because `.field` is not parsed as a module; only `ident.ident(` becomes `CallExpr.Module`; a module used without a call is E0501/E0502 style parser error.
- Library files: top-level `fn`, `struct`, `use` only. Top-level statements are E0505 (functions are checked as normal functions, no implicit `main`). Library fn names cannot be built-in names (E0508). Library functions need explicit parameter/return types unless inference can resolve them from calls made inside the loaded program (calls through `mod.fn` are visible to inference; untyped uncalled exports give E0357/E0358, so all bundled libraries use explicit types).
- Names: each library has its own namespace for functions (`strixm$<mod>$<fn>` in C); main-program functions keep plain names; two libraries may define the same fn name. Structs from libraries share one global type namespace (duplicate struct names across libraries are E0404/E0401).
- Errors: E0500 missing library (help says where it looks: next to the using file, or a `lib` folder / `STRIX_STD`), E0501 not imported / unqualified library call (message names the library and the right `mod.fn(...)` spelling), E0502 no such function (help points at docs/LIBRARIES.md and the library's own functions), E0504 cycle (chain shown), E0505 top-level statement, E0506 `use` not top level, E0507 bad path/file name, E0508 built-in name, E0509 unreadable file. Errors inside a library show the library file path, its source line, and caret; call-site errors show the library function as `mod.fn` (via `FnDecl.Display` / `fnLabel`, e.g. `math.gcd`). One root error produces one diagnostic: a library that fails to load or parse becomes a quiet placeholder.
- Search order detail: `libraryRoots` puts `lib`, `lib/python`, `lib/cpp`, `lib/cs` under every base before the plain base dirs, so `use math` finds the bundled `lib/python/math.st` even when cwd has a local `math.st`. Local libraries should be loaded by relative path (`use "lib/math.st"`) or by a name that is not a bundled library.
- Bundled catalog: 261 libraries — 201 Python-inspired in `lib/python/` (plain names, e.g. `math`, `json`, `base64`, `datetime`, `re`, `numpy`, `pandas`, `requests`, plus the 100 v7.0 modules listed in the overview; Python's `struct` port is `pystruct`), 30 C++-inspired in `lib/cpp/` (`cpp_algorithm`, ..., all `cpp_*`), 30 C#-inspired in `lib/cs/` (`cs_math`, ..., all `cs_*`). Most are compact pure-Strix subsets with typed `fn` exports, no top-level statements, no printing, no `use` inside unless needed; the v10.0 `logging` library is a full stateless logging toolkit (48 functions) that uses the v8 file and v9 time/text built-ins (`lib/python/statistics.st` uses `math`; `geographiclib` uses `geopy`). `hashlib`, `hmac`, `secrets` and cipher-like modules are teaching subsets, not real cryptography. `strixc libs` lists them; `docs/LIBRARIES.md` is the catalog.

### Built-ins
- Numbers: `abs(x)` → same type; `min(a, b)`, `max(a, b)` → same numeric type (literal adapts to i64); `sqrt(x)`, `floor(x)`, `ceil(x)`, `round(x)`, `sin(x)`, `cos(x)`, `tan(x)`, `atan(x)`, `asin(x)`, `acos(x)`, `sinh(x)`, `cosh(x)`, `tanh(x)`, `degrees(x)`, `radians(x)`, `log(x)`, `log2(x)`, `log10(x)`, `exp(x)` → f64 (need f64); `pow(a, b)`, `atan2(y, x)` → f64 (need two f64).
- Text: `len(x)` → i32 (arrays and str); `str(x)` → str; `upper`, `lower`, `trim`, `trim_start`, `trim_end`, `reverse`, `repeat`, `contains`, `starts_with`, `ends_with`, `index_of` (above).
- Text tools (v3.0): `char_at(s, i)` → one-character str (`""` when i < 0 or i >= len; i is i32); `substr(s, start, count)` → str (clamped, `""` when count <= 0 or start out of range; both i32); `ord(s)` → i32 (first byte as unsigned char, 0 for `""`); `chr(n)` → str (one byte for 1..255; 0 or other numbers gives `""`; n is i32); `parse_int(s)` → i32 (optional spaces/sign, leading digits; 0 if none; clamps to i32 limits via `strtoll`); `parse_float(s)` → f64 (scans decimal syntax: optional spaces/sign, digits, one `.`, optional exponent; `0.0` if there are no digits; then `strtod`; so hex/inf/nan give 0.0). Implemented as C helpers in `helperDefs` + `checkBuiltin`/`infer`/`typeOf` cases.
- Input: `read_line()` → str ("" at end of input), `read_int()` → i32 (0 at end of input or bad text), `read_f64()` → f64 (0.0). Each call reads one line.
- Exit (v7.0): `exit(code)` → void; `code` must be i32 (E0353 otherwise); emits `exit((int)(code))`; `strixc run` returns that code; using it as a value is E0341 (void). `exit` is a reserved library function name.
- v11.0 built-ins: `atan`, `asin`, `acos`, `sinh`, `cosh`, `tanh`, `degrees`, `radians` take one decimal and return decimal; `atan2(y, x)` takes two decimals and returns decimal; `trim_start(s)` and `trim_end(s)` take and return `str` (trim one end only). Registered in `check/check.go` arity/checkBuiltin, `check/infer.go`, and `codegen/codegen.go` reservedNames/typeOf/call; trim helpers `trim_start`/`trim_end` in helperDefs; `pow` and `atan2` share the two-argument decimal error text.

### Example program (v1.1, Python style)
```strix
fn fib(n):
    if n < 2:
        return n
    return fib(n - 1) + fib(n - 2)

fn grade(score):
    if score >= 90:
        return "A"
    elif score >= 75:
        return "B"
    else:
        return "F"

fn greet(name):
    print("Hello, {name}!")

greet("Ada")
print("fib(10) =", fib(10))
print("grade 80 =", grade(80))
```
Output: `Hello, Ada!`, `fib(10) = 55`, `grade 80 = B`.

### Example program (v1.0, classic style)
```strix
fn label(n: i32) -> str {
    switch n {
        case 0 { return "zero" }
        case 1, 2 { return "small" }
        else { return "big" }
    }
}

name = "Ada"
total = 0
for i in 0..10 step 2 {
    total += i
    print("{name}: {i} is {label(i)}")
}
print("total =", total, "| name in greeting:", "Ada" in "Hello, Ada!")
print("upper:", upper(trim("  hi  ")))
```
Output lines: `Ada: 0 is zero`, `Ada: 2 is small`, `Ada: 4 is big`, ... `Ada: 8 is big`, `total = 20 | name in greeting: true`, `upper: HI`.

---

## 4. Build, Run & Test Commands

`go` is at `C:\Program Files\Go\bin\go.exe`. In Git Bash, use the full path or
`export PATH="$PATH:/c/Program Files/Go/bin"`. On cmd/PowerShell, `build.cmd` finds Go itself.

```bash
# One-step build on Windows (cmd or PowerShell, in the repo folder)
build.cmd

# Build the compiler manually
"/c/Program Files/Go/bin/go.exe" build -o strixc.exe .

# Version and help
./strixc.exe --version          # strixc 7.0.0
./strixc.exe libs               # list all 261 bundled libraries
./strixc.exe libs python        # also: cpp, cs
./strixc.exe examples/modules.st -o modules_demo && ./modules_demo.exe
./strixc.exe --help

# Compile to hello.exe
./strixc.exe examples/hello.st
./strixc.exe examples/fib.st -o fib_demo
./fib_demo.exe

# Compile and run at once (also passes stdin and the exit code)
./strixc.exe run examples/guess.st
printf '5\n7\n' | ./strixc.exe run examples/guess.st

# Keep or print the generated C
./strixc.exe examples/loop.st --keep-c -o loop_demo   # writes loop_demo.c
./strixc.exe examples/loop.st --emit-c

# Dump tokens
./strixc.exe examples/loop.st --tokens

# All tests (unit + golden C + compiled output + CLI + prompt + 261 library compiles)
"/c/Program Files/Go/bin/go.exe" test ./... -timeout 300s

# Only the library tests (catalog, all libs compile+run, local libs, error cases)
"/c/Program Files/Go/bin/go.exe" test ./tests -run 'TestLibrary|TestAllLibraries|TestLocalLibraries' -v

# Rewrite golden files (tests/cases/*.c) after an intended codegen change
STRIX_UPDATE=1 "/c/Program Files/Go/bin/go.exe" test ./tests/

# Format and vet
"/c/Program Files/Go/bin/gofmt.exe" -w .
"/c/Program Files/Go/bin/go.exe" vet ./...
```

`strixc` runs: `gcc -Wall -Wextra -O2 <temp>/out.c -o <out> -lm`.

---

## 5. Architecture & Coding Conventions

### Pipeline (`driver/driver.go`)
`lexer.Lex` → `parser.Parse` → `loader.Resolve` → `check.Check` → (if `CanBuild`) `codegen.Generate`.
Every stage appends to one `*diag.List`; `diag.Pos` has a `File` field and `diag.List.Sources` maps file → source text so errors in libraries show their own file, line and caret. `Add` fills an empty `Pos.File` with the main file; `AddSource` registers library source. `List.Format` sorts main-file errors first, then by file/line/col. No stage stops at the first error.
`CanBuild` = no lex/parse errors (including parse errors inside libraries) AND at least one struct, function, or statement. `loader.Resolve` runs even when parse errors exist: it is skipped only for invalid main-file parse, and broken library modules add their parse errors to the same list without cascading E0502s.
Checker errors only → C is generated → prompt `Build anyway? [y/N]`.
Any lex/parse error → no C, no prompt, exit 1.
`driver.LexParse` (used by `--tokens`) runs lexer + parser + loader parse of each library so parse errors in libraries show up there too.

### Loader (`loader/loader.go`)
`Resolve(mainFile string, prog *ast.Program, errs *diag.List) bool` runs before checking. Steps:
1. `LibraryBases` = dir of compiled file, cwd, cwd/.., `$STRIX_STD` (if set), exe dir. `LibraryRoots` puts all `lib`, `lib/python`, `lib/cpp`, `lib/cs` roots first across all bases, then the plain base dirs (so bundled libraries win over a local `examples/math.st`; local libs still resolve by file name or `use "file.st"`).
2. For each `UseDecl`: `findFile` (bundled name → roots; path → relative to using file, cwd, roots). Missing → E0500; unreadable → E0509.
3. Parse library once (cache by absolute path); parse errors reported with the library file, module becomes a `broken` placeholder (its functions are not loaded; calls to it do not cascade). Cycles → E0504 with the chain `a -> b -> a`.
4. Recursively resolve libraries' own `use` lines first.
5. Validate library items: only `fn`/`struct`/`use` (top-level statement E0505); library fn names cannot equal a builtin (E0508; `check.IsBuiltin`), operator/non-call fields not allowed. Struct names must not clash across libraries (E0401 from checker after merge). `use` inside a function/block is E0506 in the parser; path module name rules (`.st` suffix, identifier name) E0507.
6. Rename every library fn to `strixm$<mod>$<fn>` and set `Display = "<mod>.<fn>"`; rewrite all statements/expressions in the main program and in libraries: `mod.fn(...)` → renamed call (unknown module: E0501; unknown function: E0502; unqualified main call to an imported library function: E0501 with the `mod.fn` spelling), unqualified call inside a library → that library's own fn if any (else left for builtin/global lookup). Rewriter covers `StringLitExpr.Parts`, nested calls, assignments, returns, conditions, array/struct literals, switch cases, ranges, print args. Main program keeps plain calls for its own functions/builtins; a main-program call to a library function without `mod.` is E0501 ('not imported' hint: write `mod.fn`).
7. Structs from all libraries are appended to `prog.Structs`; functions appended to `prog.Funcs`. Main top-level statements stay in `main`.

### Types (`ast/ast.go`)
`Type{Kind, Elem *Type, Len int, Name string}` with `I32Type`, `I64Type`, `F64Type`, `BoolType`,
`StrType`, `VoidType`, `InvalidType`, `ArrayOf(elem, n)`, `NamedType(name)`.
Array `Len == 0` in an annotation means "take the length from the value". Methods: `String()`,
`IsInt()`, `IsFloat()`, `IsNumber()`, `IsPrimitive()`, `Equal()`. Never compare `Type` with `==`.

### Lexer
- `STRING` tokens keep raw text between quotes (escapes decoded later by the parser).
- `BAD` tokens mark bad characters already reported; the parser skips them silently.
- `Lex` always appends `EOF`. `LexAt` gives interpolation snippets their real columns.
- Operators: `..`, `..=`, `+= -= *= /= %= &= |= ^= <<= >>=`, `.`, `->`, `[ ]`, `&&`, `||`, `& | ^ ~ << >>`.
- Keywords include `switch`, `case`, `step`.

### Parser
- Statements: recursive descent. Expressions: Pratt with precedence 1–10 (C order). Postfix loop handles `.field`, `.len`, `[index]`.
- v1.1 suites: `parseSuite(owner, headerCol)` accepts `{ ... }` (`parseBlock`), `:` + one statement on the same line, or `:` + an indented block whose column (`blockCol`) is the column of its first line. Lines at `col < blockCol` end the block; `col > blockCol` reports E0256 with help showing `blockCol`. `parseFn` handles `fn` (a `def` token gets the E0250 hint and is parsed the same way), optional `: type` per param, optional `-> type`, and sets `InferRet` when there is no `->` (any `fn`). `parseIfAt(ifTok, headerCol)` handles `if`/`elif`/`else if`: it records whether the then-body was braced, looks past newlines for `else`/`elif`, leaves the token for an outer construct when `col < headerCol`, reports E0258 and attaches when an indented body's keyword is at `col > headerCol`, and attaches at `col == headerCol` (braced bodies: any `col >= headerCol`).
- `x = ...` / `x += ...` / `p.x = ...` / `a[i] = ...` parse as `AssignStmt{Target, Op, Value}`.
  `x: type = ...` and `const NAME = ...` parse as `DeclStmt`.
- `noStructLit` flag is true while parsing `if`/`while`/`for`/`switch` header expressions and `case` values.
- `parseSwitch`: `switch` value, `{`, arms: `case expr[, expr...] { block }` or `else { block }`; a bad arm reports E0247 and `skipSwitchArm()` skips a balanced `{...}` block or the rest of the line; missing `}` is E0248; second `else` is E0249.
- `parseFor`: optional `step` expression after the range end.
- `parsePrint`: no longer special-cases a leading string. It parses each comma-separated argument as an expression; a `StringLitExpr` that is the whole argument is expanded into print parts (`HasInterp` parts, or its text), and a `" "` text part is inserted between arguments. `print()` gives no parts (empty line). This is why `print("ell" in "hello")` works.
- `parseStringParts` splits raw string text into text and `{expr}` parts (used by every string literal, via `parsePrimary` → `makeStringExpr`). `makeStringExpr`: no expr parts → plain `Value`; otherwise `HasInterp=true` and `Parts`.
- `parsePrimary` handles `str`: `str(...)` parses as a call named `str` (since `str` is a keyword); a bare `str` is error E0231.
- `x: T = v` etc. as before. `else` may be on the next line after `}`. Stray top-level `}` → E0222 and consume; progress guard.
- `parseUnary` accepts `-`, `!`, `~`.

### Checker (`check/check.go`)
Passes: collect structs → resolve struct fields → struct cycle check → collect functions →
`inferFuncTypes` (check/infer.go: fixed-point inference, fills in untyped param types and return types of `fn` with no `->`) →
check each function → check top-level statements in `main` scope.
`checkValue` rejects `void`. `checkValueExpect(e, want)` lets an integer literal OR `-literal` (`isIntLitLike`) become `i64`. The same helper decides literal items in array literals, binary-op literal adaptation (including `in` with an i64 array), and min/max adaptation. `checkLValue` handles assignment targets. `checkBinaryTypes(pos, op, lt, rt)` is shared by binary expressions, `in`, bitwise ops, and compound assignments (op without `=`).
`checkBuiltin` switches on the built-in name after the argument-count check; the `builtins` map holds `minArgs`/`maxArgs`.

| Code | Meaning |
|------|---------|
| E0300 | undefined name (or a struct name used as a value) |
| E0301 | assign to a constant or a `for` loop variable |
| E0302 | wrong type: declaration, struct field, array item |
| E0303 | wrong type: assignment / compound assignment |
| E0304 | cannot assign to this expression (also a slice target, v15.0) |
| E0306 | whole-array copy/assign, or array shadow without literal, or assigning to a character of `str` (v15.0) |
| E0307 | `.len` cannot be assigned |
| E0310 | number too big for i64 (parser) |
| E0311 / E0312 | bad operand for unary `-` / `!` |
| E0313 / E0314 | bad operand / mixed types in arithmetic, bitwise, `in`, or compound (`+` also joins two str) |
| E0315 / E0316 | bad comparison operand / comparison type mismatch (also `in` errors) |
| E0317 | `&&` or `||` with a non-bool |
| E0318 | cast of a non-number |
| E0319 | `%` with a non-integer (for example f64) |
| E0320 | `if`/`while`/conditional-value condition is not bool |
| E0321 / E0322 | `for` range start / end is not i32 |
| E0323 | `for x in ...` over a non-array |
| E0324 | bitwise op (`& | ^ << >> ~`) with something other than matching i32/i64 |
| E0325 / E0326 | index or slice a value that cannot be indexed or sliced / index or slice position is not i32 |
| E0327 | unknown field (struct, array, str, scalar) |
| E0329 / E0330 | empty array literal / array item type mismatch |
| E0330–E0333 (return) | E0330 return outside fn, E0331 bare return in typed fn, E0332 value in void fn, E0333 wrong return type |
| E0335 / E0336 | break / continue outside a loop |
| E0340 | cannot print an array or struct; value inside `{...}` is not a primitive |
| E0341 | expression has no value (void) |
| E0342 / E0343 / E0346 | `switch` value type not allowed / `case` value type mismatch / range case on a non-whole-number switch |
| E0347 | the two sides of `a if cond else b` have different types (v15.0) |
| E0344 / E0345 | `for` step is not i32 / literal step is 0 |
| E0350–E0354 | unknown function, wrong arg count, wrong arg type, builtin type, builtin mix |
| E0258 | `else`/`elif` not lined up with its `if` (parser `parseIfAt`), or `else` with no matching `if` |
| E0259 | conditional value has no `else`, or no value after `else` (parser, v15.0) |
| E0355 | cannot infer a parameter type: two calls pass different types (reported at the parameter) |
| E0357 | cannot infer a parameter type: no call gave a type (reported at the parameter in `checkFn`) |
| E0358 | cannot infer the return type of a `fn`: return values exist but their type is unknown |
| E0250 | `def` was used for a function (also `let`/`mut` hints): write `fn name(...)` |
| E0401–E0409 | duplicate function/builtin/struct clash, duplicate param, duplicate variable, duplicate struct, cycle, unknown struct, duplicate field, duplicate field in value, missing field |
| E0500 | library named by `use` cannot be found (help says where it was looked up; for file paths it shows the folder it searched from) |
| E0501 | module not imported: `x.f()` where `x` is not a loaded module, or unqualified call to a library function from the main file |
| E0502 | library has no function with that name (help: similar name if close) |
| E0504 | library cycle: `a -> b -> a` |
| E0505 | top-level statement in a library file (only `fn`, `struct`, `use` allowed) |
| E0506 | `use` is not at the top level of a file (inside function/block) |
| E0507 | bad library path or file name: `use "file"` needs `.st`; module name must be an identifier, not a keyword |
| E0508 | library function has a built-in name (loader check; builtins live in one global namespace) |
| E0509 | library file exists but cannot be read |
| E0410 | missing return on some path (switch with else counts if all arms return) |
| E0412–E0414 | struct needs a field, field cannot be an array, no array params/returns |

Lexer: E0101–E0106 (bad char, empty hex, letter after number, unknown escape, unterminated string), E0107 (tab in leading whitespace: `atLineStart` is true at the start of each line; resets on `\n`, so a tab in code is fine).
Parser: E0201–E0254 (statements, let/const/decl syntax, expressions, calls, `for`, `print`, interpolation `{...}`, struct syntax, `let`/`mut` hints, switch E0246–E0249), plus v1.1: E0220 (no `:`/`{` after `if`/`while`/`for`), E0255 (missing indented body after `:`), E0256 (unexpected indent: top level col > 1, or line more indented than the block), E0257 (`elif` without `if`), E0258 (`else`/`elif` not lined up with its `if`, or no matching `if`), E0221 for `fn` inside a block, E0250 `def` hint (also `let`/`mut`).

### Diagnostics (`diag/`)
Deterministic output: main-file errors first, then library errors by file and line/col, exact duplicates removed, caret spans clamped to the line; each error prints its own file (`--> file:line:col`) and source line from `Sources` (loader registers library source via `AddSource`),
gutter width from the biggest line number. `Format(color)` prints `error[CODE]: msg`, `--> file:line:col`,
source line, `^^^ help: ...`. `Summary(n, file, color)`. Colors only when the writer is a real terminal and
`NO_COLOR` is unset.

### Codegen (`codegen/codegen.go`)
- Header comment `// Generated by Strix v15.0 from <file>. Do not edit by hand.`, includes stdint/stdbool/stdarg/stdio/string/stdlib/ctype/math.
- Struct types emitted `typedef struct Name { ... } Name;` in dependency order.
- Helpers are emitted only when used (`g.need("name")`; `helperOrder` + `helperDefs` map, `static`/`static inline`): `concat`, `char_at`, `substr`, `ord`, `chr`, `parse_int`, `parse_float`, `fmt` (`strix_str_format`, vsnprintf into a malloc'd copy), `upper`, `lower`, `trim`, `reverse`, `repeat`, `starts_with`, `ends_with`, `index_of`, `in_i32/i64/f64/bool/str`, `read_line`, `read_int`, `read_f64`, `min_i32/i64/f64`, `max_i32/i64/f64`. Helpers use `fputs`/`exit` on out-of-memory via the shared `oomCheck` text.
- Function prototypes, then `int main(void)` with top-level statements and `return 0;`, then function bodies. 4-space indent.
- Library functions (`FnDecl.Display != ""`, set by the loader) are emitted as `static __attribute__((unused))` (v7.0.0; v3.0 used plain non-static functions) so gcc can inline used library functions and drop unused ones without `-Wunused-function` warnings. Main-program functions stay `static`.
- Unused parameters: `usedNames(fn)` (in `codegen/names.go`) walks the body (all statements/expressions, including interpolation parts) and emits `(void)param;` for each declared parameter never read. This keeps every generated file warning-free under `-Wall -Wextra`.
- `cName` renames anything in `reservedNames` (C keywords, libc names used including `strtoll`/`strtod`, and ALL Strix built-in names) with `_st`. Strix builtins are in one global namespace with main functions; library functions are named `strixm$<mod>$<fn>` so they never clash with C names.
- `x = v` with a new name in codegen's own scope stack emits a declaration (mirrors the checker).
- Struct literals `(Point){ .x = 1, .y = 2 }`; array literals `(int32_t[]){1, 2, 3}` (or `const char *[]` for str), `{...}` in declarations.
- `for i in a..b`: ALWAYS wrapped in `{ ... }` with temps `__startN = a; __endN = b;` captured once. Without step: `for (int32_t i = __startN; i < __endN; i++)`. With `step`: temp `__stepN`, condition `(__stepN > 0 ? i < __endN : i > __endN)` (`<=`/`>=` for inclusive), update `i += __stepN`.
- `for x in arr`: index loop with temp `__iN`.
- `switch`: zero cases → `(void)(expr);` then else block if any. Otherwise `{ T __swN = expr; if (...) { } else if (...) { } else { } }`; conditions `__swN == v` or `strcmp(__swN, v) == 0` joined with `||` for multi-value cases; each case body in its own C block and scope.
- `print`: one `printf`; text parts escaped (C escapes, `%` doubled); expr parts: i32 `%d` (default), i64 `%lld` with `(long long)(x)`, f64 `%g`, bool `%s` with `(x ? "true" : "false")`, str `%s`. Always `\n`.
- Strings with interpolation (`toStrExpr`/`interpString`): text → `quoteCString`; expr → `strix_str_format("%d"/"%lld"/"%g", ...)`, bool → ternary, str → as is; pieces joined left-to-right with `strix_str_concat` (helper flags set as needed).
- `contains(a, b)` → `(strstr(a, b) != NULL)` (outer parens so `!contains(...)` and `contains(...) == false` work).
- Children of a comparison (`== != < <= > >=`) that are themselves comparisons (for example `(3 < 5) != (5 < 3)`) are wrapped in parentheses: gcc `-Wparentheses` warns about comparison chains even though C precedence is correct.
- `in`: `part in text` → `strstr(text, part) != NULL`; array → `strix_in_<kind>(item, arr, len)` with kind from the array's item type; `len` from `typeOf(right).Len`.
- str `== != < <= > >=` → `strcmp(a, b) OP 0`.
- Precedence constants `precOr 4 … precMul 13, precUnary 14, precAtom 15` mirror C. Unary operand gets `precUnary+1`. `&&` inside `||` gets wrapped. Mixed bitwise/shift children (`& | ^ << >>`) of a different op get wrapped (`l.Op != x.Op` → precAtom) to avoid gcc `-Wparentheses`.
- Built-ins (v3.0 additions): `char_at`, `substr`, `ord`, `chr` → `strix_char_at`/`strix_substr`/`strix_ord`/`strix_chr`; `parse_int` → `strix_parse_int` (strtoll, clamped to i32); `parse_float` → `strix_parse_float` (strtod). `contains` keeps its parenthesized `strstr` form.
- Built-ins (older): `abs` → `abs`/`llabs`/`fabs`; f64 math → C function directly; `min/max` → helper with kind i64 if either arg is i64, else f64 if either is f64, else i32; `len` → constant for arrays, `(int32_t)strlen(x)` for str; `str` → `toStrExpr`; string funcs → helper or `strstr(...) != NULL` for `contains`; `read_*` → helpers.
- `typeOf` mirrors the checker on well-typed programs (declarations, printing, helpers, `.len`, built-ins): BinaryExpr boolean ops incl. `in`; StringLitExpr → str; unary `!` bool else operand type; new built-in return types.
- gcc is called with `-Wall -Wextra -O3 <c> -o <out> -lm` by default, plus `-lwinhttp -luser32 -lgdi32` on Windows (v8.0; v7.0.0 used `-O3` with only `-lm`, v3.0 used `-O2`); with `--native` add `-march=native`, with `--debug` add `-g` and `-O0` unless `--opt` is set. `main` is `int main(int argc, char **argv)` with `strix_args_init(argc, argv);` (v8.0). `gccArgs(opts, cPath, out)` builds the arguments.

### CLI (`main.go`)
- `run(args, stdin, stdinTTY, stdout, stderr)` is testable in-process.
- `strixc run` is only recognized as the first argument. In run mode: parse/check → prompt if checker errors and tty → `runBuilt` compiles in temp and runs with `exec.Command`, `Stdin = stdin`, returning `ExitError.ExitCode()`. On Windows the temp exe path gets `.exe`. `runBuilt` receives `buildOpts`.
- `buildC(..., keepC bool, ..., opts buildOpts)`: temp dir + gcc; if `keepC`, also writes `<out>.c` and prints `kept C in <out>.c`; success prints `compiled <in> -> <out>`. `gccArgs` chooses `-O<level>` (default 3), optional `-march=native`, optional `-g`.
- `strixc check <file.st>` → `runCheck`: one `.st` file, `driver.Run`, prints errors and exits 1 if any, else `ok <file>` exit 0; wrong args/extension exit 2. Never calls gcc.
- `--opt <0-3>` (missing/invalid/out of range → error + exit 2), `--native`, `--debug` (sets level 0 when `--opt` was not given). All three work with normal compile and `strixc run`.
- `strixc libs [group]`: `runLibs` reads `lib/python`, `lib/cpp`, `lib/cs` under the repo/exe folder (uses `loader.LibraryBases`/`LibraryRoots`), prints groups (`Python-inspired (201)`, `C++-inspired (30)`, `C#-inspired (30)`), or one filtered group; counts come from the files; unknown group/extra args → error + exit 2. `strixc --version` → `strixc 14.0.0`; usage header `strixc - the Strix compiler (v14.0)`.
- Exit codes: 0 ok, 1 compile/run failure or errors, 2 bad CLI use (unknown flag, missing file, bad `libs` group, bad `--opt`).

### Known limitations (v15.0)
- v15.0 syntax: text indexing and slices are read-only; a negative text index gives `""`, a negative slice position counts as 0, and slices have no step or from-the-end positions; conditional values need a `bool` condition and matching branch types (one integer literal adapts to `i64`).
- v14.0 syntax and built-ins: switch range cases work only on i32/i64 switch values (E0346 otherwise) and `case 5..1` matches nothing; `++`/`--` are statements (not values) for i32/i64 only, so decimals use `+= 1.0`; `not` is still a normal variable name unless followed by `in`; `asinh`/`acosh`/`atanh`/`dist`/`logn` need decimal arguments; `parse_long` clamps overflow to the 64-bit limits and stops at the first non-number byte; `replace_once` copies text and `cap_first` works on bytes with ASCII case rules; the v14 built-in names avoid existing library exports (`hypot`, `log_base`, `parse_i64`, `replace_first`, `capitalize` remain library functions).
- v13.0 syntax and built-ins: block comments do not nest; `random_float` uses the seeded 32-bit generator of `random` (not secure) and returns `lo` when `hi <= lo`; `copy_path`/`move_path` work on files only and return `false` on failure; `path_name`/`path_folder`/`path_extension` treat `/` and `\` as separators on every system (hidden names have no extension); `index_of` and `last_index_of` count bytes; `random_float`, `trunc`, `cbrt`, `log1p`, `expm1`, `fmod`, `fmin`, `fmax`, and `copysign` need decimal arguments written with a decimal point.
- Strings made with `+`, interpolation, `str(x)`, string functions, and `read_line` are never freed (documented). No automatic memory management.
- A string inside `{...}` interpolation cannot contain quote marks.
- `print("..." + x)` is not allowed: use `{x}` or `str(x)`.
- `flags & 1 != 0` needs parentheses: `(flags & 1) != 0` (C precedence).
- Struct literals are not allowed directly in `if`/`while`/`for` headers.
- No array parameters/returns, no whole-array copies, no arrays as struct fields, no nested arrays, no bounds checks, no `in` on arrays of structs.
- No `u32`/`u64`/`f32`; no duplicate-case check in `switch`; no maps, tuples, closures, or generics.
- Libraries (v3.0) are flat: `use name`/`use "file.st"` only, no aliases, no packages, no namespaces/nesting, no `pub`/private (every library `fn` is callable), no top-level variables in libraries, and a library cannot have top-level statements. Structs from all libraries share one global type namespace (duplicate struct names are an error). Library functions cannot take or return arrays (same E0414 limit as all functions).
- Library function names cannot be built-in names (E0508). Untyped library functions need a call from the loaded program to infer types, or explicit type notes (all bundled libraries are fully typed). Internal library names use `strixm$<mod>$<fn>`: `$` cannot appear in a Strix identifier, so user functions can never collide with them (GCC accepts `$` in C identifiers). Two library files with the same base name give E0507 (a name always means one file). A library name used as a value (`print(math.sqrt)`) is a plain E0300 undefined-name error.
- String building in a loop is slow: `s += ...` creates a new immutable string and copies every time, so N appends cost O(N^2); no freeing. Measured: 50,000 appends of `"ab"` = 1478.72 ms Strix vs 83.53 ms Python (docs/BENCHMARKS.md). Do not claim string performance; needs a string-builder design in a future version.
- Most bundled libraries are compact subsets, not complete ports (`logging` is the full stateless logging toolkit; v11.0 gives fuller architectures to 16 modules). Specific limits: `zlib` = CRC32/adler32/Fletcher checksums only (no deflate); `h3` = simplified grid index; `convertdate` = Gregorian + Julian day only; `jinja2`/`chevron` = simple variable substitution only (no loops/conditionals); `configparser`/`tomlkit` = simple scalar/section values; `geopy`/`geographiclib` = spherical Earth approximations; `mimesis`/`loremipsum` = deterministic helpers; `zxcvbn` = heuristic, not security; legacy checksum/XOR/Caesar helpers and deterministic `secrets` = teaching tools; `hashlib`/`hmac` and digest wrappers in `cs_crypto` = real one-shot SHA-256/SHA-1/MD5/HMAC-SHA256, not streaming; library calls take scalars only (CSV text for list-style input); glob one folder non-recursive; shutil text files; tables comma cells without quoting; pyfiglet ASCII block font; rich/tqdm text only. Full caveats in `docs/LIBRARIES.md`.
- `exit(code)` is a built-in name, so a program function or variable cannot use `exit` without `_st` renaming like other built-ins; `exit` returns void and must be an i32.
- Benchmarks are wall-clock on one Windows machine with noise; use best+median and the controlled 15-round `compare_opt.py` table in docs/BENCHMARKS.md. No 100x claim.
- Most bundled libraries are compact pure-Strix subsets, not full ports. The v10.0 `logging` library is a full stateless logging toolkit (48 functions) that calls the v8.0 file built-ins and v9.0 time/text built-ins, so it writes files but has no network access and no global logger registry. v11.0 expands 16 modules into fuller architectures (real SHA-256/SHA-1/MD5 and HMAC-SHA256, cmath, statistics, random, JSON, pathlib, glob, shutil, pyfiglet, rich/tqdm/table renderers) while keeping library calls scalar-only. v9.0 adds time, random, folder, path, and URL calls, but there is still no date formatting/calendar, recursive folder walk, or secure random source. Real digest calls in `hashlib`, `hmac`, and `cs_crypto` give SHA/HMAC hex values; legacy checksum/cipher helpers, deterministic `secrets`, and `zxcvbn` are teaching tools and must not be used for real security. Strings in libraries are byte-based (`char_at`/`ord` work on bytes).
- HTTP/HTTPS and the window kit are Windows-only in v8.0-v11.0 (stubs elsewhere). `http_status()`/`http_error()` must be read in a separate statement after the request because of C's right-to-left print evaluation. A GUI console stays open next to the window (no `-mwindows`), and GUI window interaction was not visually tested; safe no-window calls and compile checks were run.
- v10.0 logging library and v9.0-v11.0 time, random, folder, path, URL, and v11 built-in/library calls: v9.0 through v11.0 were compiled and run on Windows only. The logging library uses the file built-ins; its handlers cover stream text, file append, and size-based rotation (`.1`..`.N`), not timed rotation, email, or network handlers, and it has no global logger registry. Its `%`-formatting has no width/precision flags; `format_message` fills only the first placeholder; `format_values` takes `|`-joined values (no `|` inside a value; missing values are empty; extra values ignored); unknown names use the documented `NOTSET`/`""`/`false` fallbacks; JSON escapes control bytes as `\u00XX` and `%r` as `\xHH`; `created` handles negative times. The POSIX C branches exist but were not compiled or run, so test them on another system before you depend on them there. The new built-in names (`count`, `sum`, `sort`, `random`, `replace`, and the others) are reserved for functions like every built-in (E0401/E0508); variables with those names still work. `random_int(-2147483648, 2147483647)` needs `i32(-2147483648)` or a variable because `-2147483648` is read as `i64`; do not sort decimal arrays that contain NaN; `url_unescape("%00")` makes a zero byte that ends the text.
- Local library files are found relative to the file with `use`, the cwd, or library roots; there is no compiler flag for extra library folders yet (use `STRIX_STD`).
- Loop variables and constants cannot be assigned; everything else (including params) can.
- `while true { return 1 }` still needs a `return` after the loop.
- A variable with the same name as a function hides the function in the C output.
- `-2147483648` becomes `i64` (the literal is checked before unary minus).
- Top-level variables are not visible inside functions.
- Colors and the build prompt need a real console on Windows: cmd, PowerShell, or Windows Terminal. Git Bash pipes count as non-terminals.
- `switch` does not check for duplicate case values. `f64` cases compare with `==`.
- Loop/internal temp names (`__i0`, `__sw0`, `__start0`) live in the same C namespace; a user variable with exactly such a name inside the loop may clash (not guarded).
- Inside ONE `print(a, b, ...)` or ONE string with several `{...}` parts, values are computed in C's order (gcc does right to left in practice), not left to right. If function calls have side effects (for example `read_line()`), do them in separate statements first.
- `for` range start/end/step are computed ONE time, before the loop starts; changing a bound variable inside the loop does not change the count.
- In `switch`, `case` values can be any expression (not only constants); a matched arm is chosen by the first matching `case` in source order.
- Type inference looks at call arguments and return expressions only. It does not solve constraints from the body: `fn add(a, b): return a + b` called as `add(2, 3)` and `add(big_i64, 1)` works (small literals in an i64 call count as i64), but `add(big_i64, x_i32)` is a real mismatch. When two calls really disagree, annotate: `fn f(a: i64, b: i64):`.
- A `fn` whose return values conflict keeps the first return value's type; the other `return` line gets E0333. Same for a bare `return` mixed with value returns (E0331).
- A `fn` that is never called keeps unknown parameter types → E0357 (and E0358 if it returns a value); annotate or call it.
- Inference results are not printed anywhere; the compiler only reports them when they fail. `--emit-c` shows the C types.
- Indentation must use spaces (tabs are E0107), and top-level statements/functions must start at column 1. There is no tab-to-spaces setting.
- Array parameters are still not allowed (E0414), so `fn first(a): return a[0]` called with an array fails with E0414.
- Struct params work by value; inference fills in the struct type from the call (`fn norm(p):` + `norm(pt)`).
- `def` is not a function keyword. Using `def name(...):` gives E0250 with a hint to write `fn`; the rest of the function is still parsed so no other errors appear.

---

## 6. Helpful Tooling & Dev Reference

- **Go:** 1.27.5 at `C:\Program Files\Go\bin\go.exe` (not on Git Bash PATH by default).
- **gcc:** 15.2.0 MinGW-w64 UCRT on PATH; `-lm` works for math functions.
- `gofmt -w .` (`/c/Program Files/Go/bin/gofmt.exe`), `go vet ./...` (watch for self-assignment warnings).
- `build.cmd` = one-step compiler build on Windows (cmd/PowerShell). CRLF line endings.
- Golden tests: `tests/cases/name.st` + `name.out` (compiled with `-lm`, run, output compared; gcc must print no warnings)
  or `name.err` (exact error text, colors off), plus optional `name.c` (exact generated C).
  `STRIX_UPDATE=1 go test ./tests/` rewrites `.c` (and `.err` for error cases) — then read the diff!
- `main_test.go` / `main_prompt_test.go` test the CLI in-process: `run(args, stdin, stdinTTY, stdout, stderr)`.
- Docs: `docs/GUIDE.md`, `docs/COMPILING.md`, `README.md`, and `docs/LIBRARIES.md` examples were all compiled and run with the real `strixc.exe`; keep them true when changing the language. `f64` must not appear in README/GUIDE/COMPILING/LIBRARIES/CHANGELOG or `plan-v0.1.md` (grep after doc edits).
- Library tests: `tests/modules_test.go` checks the catalog (201/30/30) and headers, compiles, links, and runs every library group with gcc warning-free, local library loading (same function names in two modules, nested `use`, struct sharing), and library error cases E0500/E0501/E0502/E0504/E0505/E0506/E0507/E0508/E0314-in-library/parse-error-in-library. `TestAllLibrariesLoad` writes a throwaway main file per group in `t.TempDir()` and calls `strixc` once per group.
- Benchmarks: `python benchmarks/run_benchmarks.py --label after-v7.0.0 --out benchmarks/results_after.json` (5 programs; Strix/C/Python; checks outputs match; takes ~15-20s, Python is the slow part) and `python benchmarks/compare_opt.py --rounds 15` (same program built with `--opt 2`, `--opt 3`, `--opt 3 --native`; writes `results_opt_levels.json`). Use repo-relative or absolute paths in Python subprocesses on Windows (relative `strixc.exe` and Git Bash `/tmp` caused confusion; Python `/tmp` is `C:\tmp`). Benchmark `collatz` must stay in i32 range: limit 100,000 (longest 77031, 350 steps); 300,000 overflows i32 and loops forever.
- Fidelity pass: `go run ./tools/fidelity -rounds 100 -report docs/FIDELITY.md` (100 is the default; ~3s per round, about 5 minutes for 100; 100 rounds, 261 libraries, 611,400 checks, 0 failures, 4m2.398s, 284 fixture assertions). It checks docs/LIBRARIES.md markers `- **`name`**` (exactly one per module) and each library's header/origin/exports; run it after editing the catalog or libraries. The 284-assertion runtime fixture needs `STRIX_FIDELITY_DIR` (fresh temp folder per round) and on Windows `STRIX_TEST_URL` (local Go HTTP test server); without them the file checks fail. `go run ./tools/polish -rounds 100 -report docs/POLISH.md` is the fast 100-round quality pass (~15s; gofmt, docs/version markers, hidden-name absence, 261 catalog markers, 21 examples type-check+codegen, guide coverage of every v8.0/v9.0/v11.0/v13.0/v14.0 built-in; 100 rounds, 44,200 checks, 0 failures, 21.478s).
- Golden C updates in v3.0: `STRIX_UPDATE=1` would create `.c` files for clean cases that have none (`modules`, `text_tools`). Update only cases that already have a `.c`: `names=$(ls tests/cases/*.c | sed 's|tests/cases/||; s|\.c$||' | paste -sd'|' -); STRIX_UPDATE=1 go test ./tests -run "^TestCases/($names)$"`. The v3.0 diff was header v3.0 + `contains` parentheses only.
- Subagents used on 2026-12-25: GuideWriter (v0.9 docs, found the `max(3, big)` bug), DocsV1 (v1.0 docs, found the `-o` with `run` message bug), DocsV11 (v1.1 docs: Python-style functions/inference/indentation/colors), DocsFn (v1.1.1 docs: `fn` only, `def` hint E0250, version 1.1.1; verified every snippet with the real strixc.exe), DocsHide (v1.1.2 docs: removed every `f64` mention from README/GUIDE/COMPILING, version 1.1.2; verified every edited snippet with the real strixc.exe); v3.0.0: LibPy1, LibPy2, LibPy3, LibPy4 (100 Python-inspired libs in four batches of 25, each batch load-tested), LibCpp (30 `cpp_*` libs), LibCs (30 `cs_*` libs), DocsV3 (README/GUIDE/COMPILING v3.0, new LIBRARIES.md + CHANGELOG.md; found the two exported names containing the hidden type name, fixed by renaming `apply_decimal`/`cmp_decimal` in the libs and catalog); v7.0.0: PythonLib1-PythonLib4 (100 new Python-inspired libs in four batches of 25: text/template, validation/text tools, data structures/encoding/geo, science/finance/date; each batch load-tested and fixed its own bugs), DocsV7 (README/GUIDE/COMPILING/LIBRARIES v7.0 with all 260 entries, CHANGELOG v7.0.0; verified snippets and f64 grep); v8.0.0: DocsV8 (README, GUIDE new section 20 + renumber old 20/21 to 21/22, COMPILING, LIBRARIES, CHANGELOG; verified snippets), AuditV8 (found `arg_at` overflow crash, GUI stale `WM_QUIT`, `file_exists` folder mismatch, stale AGENT notes; fixed and re-checked); v10.0.0: AuditV10 (found negative `created` ms bug, stale COMPILING 8.0.0 strings, lossy JSON/`%r` control escapes, stale fidelity report scope, missing docs on `%`-format conventions; all fixed and regression-tested).
- Real console test (Windows): `go test -run TestConsoleColorsAndPrompt .` starts the test exe again with `CREATE_NEW_CONSOLE` + `HideWindow`; the child (`TestConsoleChild`) opens `CONOUT$`, runs `run()` for `n` and `y`, and reads the screen buffer text and per-cell attributes.
- Console test environment facts (2026-12-25, Git Bash + go test): `GetConsoleWindow()` is 0 in the test process and `AllocConsole()` fails with `Access is denied`; `winpty` 0.4.3 aborts with `Assertion failed ... cols > 0 && rows > 0` when stdio is piped; a child process started with `CREATE_NEW_CONSOLE` gets a real console. `ShowWindow` is in `user32.dll` (not kernel32). `syscall` has no `SetConsoleMode`; call the kernel32 proc.
- `STRIX_UPDATE=1 go test ./tests/` rewrites `.c` (all clean cases) and `.err` (error cases), but it does NOT write `.out` files; a new clean case needs a `.out` file (start with an empty one) before the first update run, or the test treats it as an error case.
- git: commit and push every change. Remote `origin` = `https://github.com/snokfr/strix`.

---

## 7. Error Log & Lessons Learned

Format: date | what broke | root cause | rule to prevent it.

| Date | What broke | Root cause | Rule |
|------|------------|------------|------|
| 2026-12-25 | `go: command not found` in Git Bash | Go was not installed, and Git Bash PATH has no Go | Use `"/c/Program Files/Go/bin/go.exe"` in Git Bash |
| 2026-12-25 | `strixc` and tests hung forever on every file (timeout in `parseProgram`) | `LexAt` broke out before appending the `EOF` token; the parser's EOF check never fired | Always append the EOF token in `Lex`. Every parse loop must consume or stop on a token |
| 2026-12-25 | gcc warning `suggest parentheses around '&&' within '||'` failed a golden test | Codegen emitted `a && b || c` without parentheses | Wrap `&&` children of `||` in parentheses in codegen |
| 2026-12-25 | Panic `nil pointer dereference` in `checkIf` on a parse error | `return p.parseIf()` turned a nil `*ast.IfStmt` into a non-nil `ast.Stmt` (typed nil) | Check `ptr != nil` before returning a concrete pointer as an interface; same for `st.Else` |
| 2026-12-25 | `print("literal braces: \{not code\}")` was parsed as interpolation | The lexer decoded `\{` to `{` too early; the parser lost the difference | Keep `STRING` tokens raw; decode escapes in the parser (`parseStringParts`) |
| 2026-12-25 | One `@` in the source gave two errors: E0101 plus `undefined name @` | Bad characters became `IDENT` tokens and reached the checker | Bad characters produce `BAD` tokens; the parser skips them without a new error |
| 2026-12-25 | Build-anyway prompt showed in tests where stdin was `NUL` | On Windows `os.DevNull` has `ModeCharDevice`, so the terminal check passed | Use `syscall.GetConsoleMode` on Windows and treat `NUL` as not a terminal (`tty_windows.go`) |
| 2026-12-25 | (v0.1 latent bug, fixed in v0.9) `f64 % f64` passed the checker but C has no `%` for doubles | Arithmetic rules allowed `%` for all number types | `%` is only for `i32`/`i64` (E0319); every checker rule must be checked against what C accepts |
| 2026-12-25 | Infinite loop in `parseProgram` on `print(Point { x: 1 })` (test timeout) | `recover()` stops before `}`; a stray `}` reached the top-level loop, and the default branch neither consumed it nor moved forward | Top-level loop consumes stray `}` (E0222) and has a "must move forward" guard; parsing must always progress |
| 2026-12-25 | `big += 1000` and `i64(7) * 1000000000` failed with "cannot use `+` between `i64` and `i32`" | Integer literals were strictly `i32`, which makes `i64` painful | Integer literal adapts to expected `i64` (`checkValueExpect`); apply it in declarations, assignments, binary ops, args, returns, fields, array items, min/max |
| 2026-12-25 | `print(max(3, big))` printed `705032704` with gcc warning `%d` vs `int64_t` | Checker adapted the literal to i64 and called `strix_max_i64`, but `codegen.typeOf` for min/max returned the first arg's type (`i32`), so print used `%d` | `codegen.typeOf` for min/max must look at both args (i64 if either is i64, then f64, else first); a golden test covers `max(3, big)` |
| 2026-12-25 | `print(greeting)` was a parse error | `print` only accepted a string literal | `print` accepts a string with `{...}` parts or any value expression |
| 2026-12-25 | `print("ell" in "hello")` failed with E0236 "expected `)`" | `parsePrint` treated any leading STRING token as a literal print argument, so `in "hello"` was left over | `parsePrint` parses each argument as an expression; a `StringLitExpr` that is the whole argument is expanded into print parts. Never branch on a token when an expression can start with it |
| 2026-12-25 | gcc warned `suggest parentheses around '+' inside '<<'` and `around arithmetic in operand of '|'` on `1 + 2 << 1` and `1 | 2 & 0` | Codegen relied on C precedence matching Strix; gcc `-Wparentheses` still warns about mixed bitwise/shift operators | Wrap a binary child of `& | ^ << >>` in parentheses when its operator differs from the parent's |
| 2026-12-25 | A bad `switch` arm (`default { ... }`) gave E0247 plus a false E0222 on the real closing `}` of the switch | `recover()` stopped at the arm's inner `}`, the switch consumed it as its own end, and the real `}` became stray at top level | `skipSwitchArm()` skips a balanced `{...}` block or the rest of the line; error recovery must consume whole nested blocks |
| 2026-12-25 | `[big, -1]`, `big += -1`, `-1 in bigs` failed with i32/i64 mismatch | Literal adaptation only checked plain `IntLitExpr`, not `-literal` (`UnaryExpr` with `-`) | `isIntLitLike`/`intLitValue` cover `-literal`; use them for `checkValueExpect`, array literals, binary/`in` adaptation, min/max |
| 2026-12-25 | `strixc run file.st -o myapp` said "`-o` needs a file name, and it cannot be used with `run`" | One message covered two different mistakes | Report each mistake with its own message (separate `runMode` check from the missing-name check) |
| 2026-12-25 | `go vet` failed: "self-assignment of v" in `switchStmt` | Leftover `v = v; _ = v` lines to silence an unused variable that was never unused | Remove dead workaround code; run `go vet ./...` after codegen edits |
| 2026-12-25 | `examples/bitwise.st` compiled with `unused variable 'write'` | Example declared a variable it did not use (golden tests force warning-free C, examples were only checked by hand) | Run every example with gcc and check stderr for warnings after changing codegen or examples |
| 2026-12-25 | Top-level code saw the last function's parameters: `fn helper(count: i64)` then `count = "text"` gave E0303, and `print(count)` at top level passed the checker but gcc failed with undeclared `count` | `Checker.pop()` kept the scope when `parent == nil`, so `Check` never left the last function's scope; the top-level `push()` became a child of it | `pop()` always sets `scope = scope.parent`; push/pop must be strictly paired. Test top-level names that match function parameters (`scope_fn`, `errors_scope`) |
| 2026-12-25 | `for i in 0..end { end = 2 }` stopped early, but the same loop with `step 1` ran to the old end | No-step codegen put `g.expr(s.Start/s.End)` directly in the C `for` header (re-evaluated every round), while the step path used captured temps | Compute loop bounds into temps ONE time for every range loop, with or without step (`range_eval` test) |
| 2026-12-25 | `step -0` was accepted and made an endless loop | The E0345 zero check looked only for a plain `*ast.IntLitExpr`; `-0` is a `UnaryExpr` | Use `isIntLitLike` + `intLitValue == 0` for every literal zero check |
| 2026-12-25 | `docs/COMPILING.md` quoted the old merged `-o` error message after the CLI was split into two messages | Docs were written before the last message change and not re-grepped | After changing any user-facing message, search `docs/` and `README.md` for the old text and update it |
| 2026-12-25 | v1.1 smoke test: `def add(a, b): return a + b` + `add(2, 3)` + `add(3000000000, 1)` gave E0358 and `cannot use '+' between i64 and i32` in the body | Inference promoted `a` to i64 for the big literal, but `b` only ever saw small literals and stayed literal-i32 | When a call has an i64 argument, small integer literals in that same call also count as i64 during inference (`add(big, 1)`). Test mixed i32/i64 calls |
| 2026-12-25 | Unresolved inferred types printed errors that said `invalid`: E0315 `cannot compare 'invalid' and 'i32'` and E0333 `cannot return a value of type 'invalid'` | After E0357/E0358 the unknown type is `InvalidType`, and later checks kept reporting follow-on errors on it | `checkBinaryTypes` returns InvalidType silently when either side is InvalidType; `checkReturn` skips E0333 for an InvalidType value. Skip follow-on errors on unknown types |
| 2026-12-25 | Indent error message said "this line is more indented than the line above" for `return 0` one level too deep (it is LESS indented than the line above) | One E0256 message covered both "extra indent" and "dedent to a wrong column" | In `parseSuite`, compare with `blockCol`: col > blockCol → "more indented than the block" (help: line up with column blockCol). An inner `if` that ends and a line at a column between headerCol and blockCol is reported against the enclosing block (the only reachable E0256 variant besides top level); a second "dedent" variant was dead code and was removed in the audit pass |
| 2026-12-25 | Audit: a nested `if` stole the `else`/`elif` of an outer `if` (silent wrong output: `f(true, false)` printed `no a`); same for a `case` whose body ended in `if` before the switch `else`; a misaligned `else` at col 3 was silently accepted | `parseIfAt` attached any `else`/`elif` after newlines without looking at its column | Column-checked binding: for an indented body, attach only at `cur.Col == headerCol`; `cur.Col < headerCol` leaves the token for the outer construct (`p.i = save`); `cur.Col > headerCol` reports E0258 and attaches so parsing continues. Braced bodies keep the C rule for `cur.Col >= headerCol`. Case `nested_if` covers nested if/else, elif chains, braced nested if/else, and a switch arm ending in `if` |
| 2026-12-25 | Audit: `show(1, big)` + `show(n, 2)` (n i32) gave E0355 on `a`, though `a` only ever gets i32 values and small literals | Sibling i64 adaptation turned every small literal in an i64 call into i64, even for an unknown param that later gets a real i32 | `paramFlex`: a small literal in an i64 call becomes a flexible i64 only while the param is unknown or literal-only; a later real i32 drops it to i32; a real i32 param never follows a literal sibling. Test in `infer.st` |
| 2026-12-25 | Audit: a chain of 260 `def` functions failed with E0358 for the first ones; duplicate `def`/builtin-clash/wrong-arity functions got extra E0357/E0358 (and `scale(2.5)` got E0358 next to the real E0314) | Flat 200-round inference cap; `checkFn` emitted inference errors for functions inference skipped, and emitted E0358 before checking the body | Round limit `4*slots + 20`; `Checker.inferred[fn]` marks functions inference ran on and gates E0357; E0358 is emitted at the end of `checkFn` only when `unresolved == 0` and the body added no errors. Test `tests/infer_test.go` (320 deep) |
| 2026-12-25 | Audit: the deep-chain test first used names `f0..f320`; parsing broke at `def f64():` with "expected a function name" | `f64` is a keyword (type name), not an identifier | Test names use a `g` prefix; remember keyword type names (`i32`, `i64`, `f64`, `bool`, `str`) cannot be function or variable names |
| 2026-12-25 | Audit: console test had no gcc skip or child timeout, and read only the visible window rows | Test written on one machine; small console windows would scroll the error block off-screen | Skip when gcc is missing; child runs with a 90s context timeout; `lines()` reads the 40 rows above the cursor position |
| 2026-12-25 | User wanted the original `fn` keyword; `def` felt wrong (the docs screenshot showed `def` examples) | v1.1 added a second function keyword `def` and made plain `fn` void-only | One function keyword: `fn`. Python style is `fn fib(n):` with an indented body; `fn` with no `->` infers its return type. `def` only gives the E0250 hint and is parsed so no cascade errors follow. When the user says a keyword is "original", keep that keyword and change the spelling of the new feature, not the language |
| 2026-12-25 | User: "what is this f64 shit" then "remove the f64 shit... if we dont need it then it shouldnt be there too complicated" | Docs, examples, error hints and builtin messages taught the type name `f64` and `f64(x)` casts, but a normal program never needs to write them | Hide type names the user never needs: docs/examples show decimal literals (`2.5`, `sqrt(16.0)`) and whole-number type notes only; error hints say "decimal number" / "like `2.5`" instead of `f64(x)`. If a user calls a type name "too complicated", remove it from the user-facing surface before touching the language rules |
| 2026-12-25 | `strixc` error colors were only tested with a simulated terminal; on an older Windows console ANSI codes would show as raw text | `printErrors` checked `isTerminal` but never turned on virtual terminal processing | `colorSupported(f)` enables `ENABLE_PROCESSED_OUTPUT | ENABLE_VIRTUAL_TERMINAL_PROCESSING` via `SetConsoleMode`; real-console test checks rendered cell attributes and that no ESC codes are on the screen |
| 2026-12-25 | Console test attempts: `winpty` aborted (`cols > 0 && rows > 0` assertion), `AllocConsole` in the test exe returned `Access is denied`, `syscall.SetConsoleMode` did not exist, `ShowWindow` proc not found | `go test` from Git Bash runs without a console; some Windows APIs live in other DLLs or are not wrapped by `syscall` | Start the test exe again with `CREATE_NEW_CONSOLE` + `HideWindow` (hidden real console); use `kernel32.dll` for SetConsoleMode and `user32.dll` for ShowWindow; read the screen buffer with `ReadConsoleOutputCharacterW`/`ReadConsoleOutputAttribute` |
| 2026-12-25 | v3.0: `use math` in a test program next to `examples/` loaded `examples/math.st` (a demo with top-level code) instead of the bundled library, failing with E0505 | Plain base folders (cwd, file dir) were searched before the `lib/python` roots, and the file dir contained `math.st` | `LibraryRoots` puts all `lib`, `lib/python`, `lib/cpp`, `lib/cs` roots first across every base, then the plain base dirs. Bundled names always find bundled libraries; local libraries use relative paths (`use "lib/math.st"`) or non-bundled names |
| 2026-12-25 | v3.0: scripts loading a library printed gcc `defined but not used` warnings for unused library functions, and `-Wunused-parameter` warnings for library parameters the body never reads | Library functions were emitted `static` (unused ones warn), and Strix allows unused parameters | Library functions (`FnDecl.Display != ""`) are non-static; `codegen/names.go` `usedNames` walks the body and emits `(void)param;` for every unread parameter. All 160 libraries compile warning-free with `-Wall -Wextra` |
| 2026-12-25 | v3.0: `!contains(s, part)` / `contains(s, part) == false` could not be used safely, and `(3 < 5) != (5 < 3)` made gcc warn `suggest parentheses around comparison in operand of '!='` | `contains` emitted `strstr(...) != NULL` without outer parens, and comparison operands that are comparisons were emitted bare (C precedence is right, but gcc warns) | Wrap `contains` as `(strstr(...) != NULL)`; wrap any comparison child of a comparison in parens. Covered by `tests/cases/text_tools.st` |
| 2026-12-25 | v3.0: porting Python `struct` was impossible as `struct` is a Strix keyword; library agents also hit `step` and type names (`i32`, `i64`, `f64`, `str`) as function/parameter names | Strix keywords cannot be identifiers | Rename the module `pystruct` (`lib/python/pystruct.st`); library authors pick non-keyword parameter names (`start`, `cnt`, ...); bundled catalog checks reject keyword file names |
| 2026-12-25 | v3.0: small integer literals in library code inferred as `i32` and overflowed large running totals (CRC32, hashes, powers) with i64 math mixed in | Integer literals start as `i32` unless adapted; an accumulator initialized from a small literal stays i32 | Library code uses `i64(...)` on accumulators/hashes and explicit typed parameters/returns. Rule: every bundled library is fully typed and compiled by `TestAllLibrariesLoad` |
| 2026-12-25 | v7.0 benchmark: `collatz` over 1..300,000 never finished (hung until timeout) because a trajectory exceeded i32 and wrapped negative, so the loop never ended | Strix `i32` matches C `int` and wraps; Collatz peaks above i32 for limits above ~113,000 | Keep benchmark ranges i32-safe; `benchmarks/collatz` uses 1..99,999 (max 77031, 350 steps). Check numeric limits when writing perf tests |
| 2026-12-25 | v7.0 benchmark runner: Python subprocess could not find `strixc.exe` and `/tmp` written by Python went to `C:\tmp` while Git Bash `/tmp` was elsewhere | Python on Windows resolves relative exe names from PATH (not cwd) and treats `/tmp` as the current drive root | Use absolute paths for executables (`Path.resolve()`), and repo-relative temp paths (`.bench_tmp/`) or `tempfile`; clean up temp dirs |
| 2026-12-25 | v7.0 benchmark source `dot.c` printed wrong output after generation from a shell heredoc (`printf("%lld\n")` lost its backslash-n) | Shell heredoc quoting removed escapes in C string literals | Write C benchmark files with the file tool (literal backslash-n), and have the runner compare Strix/C/Python output before timing |
| 2026-12-25 | v7.0 benchmarks: full-run timings were noisy (e.g. `loop` 38.82 ms after vs 33.60 ms before; `dot` 18.65 ms in the full run vs 16.13 ms in the controlled run) and could look like a regression/speedup that was not real | Wall-clock runs on an unpinned Windows machine; startup/order noise; scalar optimizer effect is smaller than noise | Report best AND median, run separate controlled 15-round comparison of `-O2`/`-O3`/`-O3 --native` on the same programs (`compare_opt.py`), and never claim a speedup from one noisy run; docs/BENCHMARKS.md explains noise |
| 2026-12-25 | v7.0 new-library agents reported and fixed: stray/extra braces in `holidays`/`business_calendar`/`geopy`, use of keyword `step` as a name, i64 shift/accumulator issues in `bitstruct` and value truncation in `bidict.values` | Library authors wrote code by hand without the compiler; keywords (`step`, type names) cannot be identifiers and small literals infer as i32 | After writing any library: load-test it through the real compiler (`strixc check`/driver.Run), fix compile errors, then run `TestAllLibrariesLoad` and the fidelity fixture. The fidelity pass re-loads every library alone every round |
| 2026-12-25 | v7.0 fidelity pass checks `docs/LIBRARIES.md` catalog markers; a missing/duplicate `- **`name`**` entry fails the round | The catalog is generated separately from the lib files and can drift (e.g. new 100 libs) | Each module must appear exactly once as `- **`name`**` in docs/LIBRARIES.md; `tools/fidelity` counts entries per group (200/30/30) and fails if a module is missing or duplicated |
| 2026-12-25 | v7.0 static library functions: changing libraries from non-static to `static __attribute__((unused))` could have caused `-Wunused-function` or link errors if any library function were referenced across translation units | Only one C file is generated (main + all libraries), so every library function lives in the same translation unit and `static` is safe; `unused` suppresses warnings for uncalled helpers | Verified by full test suite + all examples + fidelity fixture with `-Wall -Wextra`; keep library function prototypes/definitions both prefixed `static __attribute__((unused))` if codegen changes |
| 2026-12-25 | Audit: `mimetypes.extension_of` returned "" for every bare filename (`photo.JPG`, `notes.txt`) and `guess_type`/`strip_extension` failed without a folder slash | Missing slash made `slash = len - 1 - index_of(..., "/")` equal `len(t)`, so `dot < slash` was always true | Only apply the folder-dot check when `index_of(reverse(t), "/") >= 0`; fixture now checks bare and path names (`photo.JPG`, `notes.txt`, `dir.d/file`). Lesson: test libraries with inputs without separators too |
| 2026-12-25 | Audit: `TestCLIExitBuiltin` compared raw stdout `"before\n"`, but on Windows the program printed `"before\r\n"` through the pipe | MinGW UCRT text-mode stdout converts newlines to CRLF; Go pipe does not strip it | Compare `strings.TrimSpace(out) == "before"` in CLI run-output tests (other tests already trim); rerun on Windows after adding pipe-output assertions |
| 2026-12-25 | Audit: docs quoted mixed-run CPython ratios (12x-76x from before run) as the v7 result, an unsupported 16.35 ms C check, and `before timing` for output checks that run after timing | Numbers were copied from different runs; runner code checked outputs at the end, and the mismatch message reprinted C -O2 | Use one run's numbers for each range: after run 14x-61x (before run 12x-76x), C -O3 16.23 ms from the same run; docs say outputs are compared after timed runs; mismatch message shows both C -O2 and C -O3 |
| 2026-12-25 | v3.0: the examples agent wrote JSON strings with bare `{` and got interpolation parse errors | In Strix `{expr}` inside any string is interpolation | Write `\{` and `\}` for literal braces in strings (see `examples/modules.st` JSON line) |
| 2026-12-25 | v3.0 errors inside a library printed the file path with backslashes on Windows, so `--> C:/.../bad.st:2:14` could not be matched reliably | `filepath.Join` returns OS separators; `findFile` returned them unchanged while main-file paths use forward slashes | `findFile` returns `filepath.ToSlash(...)` so every diagnostic path is forward-slash on all systems (test `TestLibraryErrors`) |
| 2026-12-25 | v3.0 docs could not list two exported library functions: their names contained the hidden type name; the docs agent had to write placeholders | Two ports copied Python/C++ names like `apply_<hidden>` and `cmp_<hidden>`; user docs must not contain the hidden type name | Rename public library names that expose hidden/awkward type names (`apply_decimal`, `cmp_decimal`) and grep the docs for the hidden name after every docs pass |
| 2026-12-25 | Audit v3.0: `("a" in "abc") == ("b" in "abc")` and `("x" in "abc") != true` made gcc warn `suggest parentheses around comparison in operand of '=='` | The comparison-child wrapper in `codegen.binary` only checked `isCmp`, and string `in` emits the C comparison `strstr(...) != NULL` | `cmpChild` in `codegen.binary` treats `in` with a str right side as comparison-like and wraps it when it is a child of `==`/`!=`/`<` etc. Lines added to `tests/cases/text_tools.st` |
| 2026-12-25 | Audit v3.0: `fn keep(x: i32, y: i32): x = 1; return y` produced gcc `unused-but-set-parameter` for `x` (`(void)x;` was missing) | `usedNames` marked a plain `AssignStmt` target `IdentExpr` as a read | In `codegen/names.go`, a plain `x = v` on a direct variable does not count as a use; compound assignments (`x += v`) and field/index targets do. Regression line `keep` in `text_tools.st` |
| 2026-12-25 | Audit v3.0: two files named `shared.st` in different folders silently shared one module name, and `a/shared.st` won even when `use "b/shared.st"` was written | `resolver.loaded` is keyed by module name only; the loaded check ran before resolving the path | In `loadUse`, when the name is already loaded and the `use` is a path, resolve the path; if it points at a different file, add one E0507 (`two library files are named ...`) and return a broken placeholder. Test `two library files with the same base name` |
| 2026-12-25 | Audit v3.0: a user function named like an internal symbol could collide (`strixm_m__x__y`), and the clash error leaked `strixm_...` | Library symbols were built as `strixm_<mod>__<fn>`, which a Strix identifier can spell | Internal symbols are `strixm$<mod>$<fn>`; `$` cannot appear in Strix identifiers, so no user function can collide. GCC accepts `$` (checked by compiling and running `use lib` + `fn strixm()`); tests check the new symbol form |
| 2026-12-25 | Audit v3.0: unqualified `gcd(12, 8)` after `use math` gave only the generic E0350 `unknown function` help "declare it with fn gcd(...)" | The loader rewrote qualified calls but did not recognize plain calls to imported library functions | In main-file rewriting, a plain call that matches an exported function of an imported (non-broken) library and is not a main function or builtin adds E0501 naming the library and the right `mod.fn(...)` spelling, and becomes a quiet `BadExpr`. Test `unqualified call to a library function` |
| 2026-12-25 | Audit v3.0: `use 123` / `use struct` reported E0501 (the imported-module code) instead of a `use` syntax code; duplicate struct in a library gave vague help and 3 cascade field errors; `chr(0)` / `parse_float("0x10")` / `parse_float("inf")` did not match the docs | `parseUse` used E0501 for `expect`; `collectStructs` did not name the other file and checked literals against the first struct; `chr`/`strtod` behavior was documented too loosely | `parseUse` uses E0507; duplicate struct help names the other file and `badStructs` suppresses E0409/E0327 cascades for that name; docs say `chr` is 1..255; `parse_float` scans decimal syntax first (hex/inf/nan give 0.0) and docs state it |
| 2026-12-25 | v3.0: `STRIX_UPDATE=1 go test ./tests` would create new `.c` goldens for clean cases that intentionally have none (`modules`, `text_tools`), and after the codegen changes all 27 old `.c` goldens failed on the header | Update mode writes `.c` for every clean case; old goldens still said `Generated by Strix v1.1` (plus `contains` paren changes) | Update only existing `.c` cases: build a `|`-joined name list from `tests/cases/*.c` and run `STRIX_UPDATE=1 go test ./tests -run "^TestCases/($name1|...)$"`; inspect the non-header diff (only `contains` parens expected) |
| 2026-12-25 | v8.0 first feature test printed `append true read hello` and `remove true exists true` | `print(append_file(p, ...), read_file(p))` and `print(remove_file(p), file_exists(p))` evaluate arguments right to left in C, so the read/exists ran before the side effect | Known evaluation-order limitation (documented in GUIDE/COMPILING); tests, fixture, and docs put side-effect calls in their own statements before reading results |
| 2026-12-25 | v8.0 generated C warned `'strix_make_dir' defined but not used`, `'strix_http_post' defined but not used`, etc. when a program used only part of a feature group | Helpers for a feature are emitted as one group, so unused functions in that group trigger `-Wunused-function` | Mark every non-inline helper in the new `files`/`http`/`gui` groups `static __attribute__((unused))`; inline helpers stay `static inline`. Verified all 19 examples and fixture compile with `-Wall -Wextra` with no warnings |
| 2026-12-25 | v8.0 `examples/gui.st` compiled with `warning: unused variable 'title'` | A label id was stored in `title` and never read | Call `gui_label(20, 20, "Your name:")` as a statement; use every id that is stored. Examples must compile warning-free |
| 2026-12-25 | v8.0 `gui_close()` could leave a `WM_QUIT` in the thread queue (posted by `WM_DESTROY`), so opening a second window in the same process made `gui_wait()` return -1 at once | `DestroyWindow` inside `gui_close` was not followed by a message-loop read, leaving the quit message queued | After `DestroyWindow`, `gui_close` drains the queue with `PeekMessageA(..., PM_REMOVE)`. (Not visually tested; code-review fix) |
| 2026-12-25 | v8.0 `STRIX_UPDATE=1 go test ./tests` created new untracked `tests/cases/modules.c` and `text_tools.c` | Update mode writes `.c` goldens for every clean case, including the two that intentionally have no C golden | Delete those two files; per the existing rule, update only existing `.c` goldens. Check `git status` after `STRIX_UPDATE` runs |
| 2026-12-25 | AuditV8: `arg_at(2147483647)` segfaulted (exit 139) | Guard `i + 1 >= strix_argc_value` overflowed signed `int32_t` to `INT32_MIN`, so the out-of-range check passed and `argv[INT32_MIN]` was read | Guard with `strix_argc_value < 2 || i < 0 || i >= strix_argc_value - 1`; regression test covers `arg_at(2147483647)`, `arg_at(2147483646)`, `arg_at(-1)` (manual exit 0 + capabilities test) |
| 2026-12-25 | AuditV8: after any GUI button click, the next `gui_wait()` returned `-1` at once | `WM_COMMAND` and `WM_DESTROY` called `PostQuitMessage(0)`, but `strix_gui_wait` exits on `strix_gui_done` without reading the posted `WM_QUIT`; the next wait consumed it | Do not post `WM_QUIT` for this event loop; `strix_gui_done` + `strix_gui_result` are enough. `gui_close` drains leftover messages. Test asserts generated C has no `PostQuitMessage` (window not opened) |
| 2026-12-25 | AuditV8: docs say `file_exists` returns false for folders, but `fopen(path, "rb")` succeeds on directories on POSIX | Windows `fopen` on a folder usually fails, POSIX allows opening a directory, so behavior differed by system | Use `stat(path, &st)` and `(st.st_mode & S_IFMT) == S_IFREG`; include `<sys/stat.h>` on all systems; test runs `file_exists(dir)` expecting false |
| 2026-12-25 | AuditV8: `capBuiltins` arity was not tied to `builtins`; a mismatch could index `argTypes` out of range | Built-in metadata lives in two tables in `check/check.go` | Added `check/builtins_test.go` (`TestCapBuiltinsMatchBuiltins`) asserting each cap entry exists in `builtins` with matching min/max args, non-empty usage, valid return type, and str/i32 arg kinds. Full one-table refactor still future work |
| 2026-12-25 | v9.0 builtin names collided with existing library functions: E0508 for `pad_left`/`pad_right` (cpp_format, cs_string, pydash, tabulate, wcwidth), `split_part` (cpp_sstream), `join` (pathlib), `url_encode` (markupsafe); `fn count()` in `capabilities_test.go` also clashed | Builtin names are global and cannot be used by library exports; new names were chosen before checking the 260-library catalog | Before adding a builtin, grep `^fn <name>(\` across `lib/`, `tests/`, and `examples/`. Renamed builtins: `split_get`, `pad_start`, `pad_end`, `join_text`, `url_escape`, `url_unescape`; kept `count` and renamed the test helper to `how_many`; all 260 libraries load again |
| 2026-12-25 | v9.0 blind rename of `join(` also changed `path_join(` to `path_join_text(` | A plain text replace matched the tail of another name | Rename with word boundaries or exact identifiers and grep afterward. Fixed all `path_join_text` back to `path_join`; toolkit tests pass |
| 2026-12-25 | v9.0 untyped `fn` using `replace`/`split_get`/`count` gave E0358 | `replace`, `split_get`, `split_count`, `pad_start`, `pad_end` had no `capBuiltins` entry and were missing from the `inferBuiltinType` string/count cases | Every new builtin must be in `capBuiltins` or in explicit `inferBuiltinType` cases. Added the missing cases; inference test passes |
| 2026-12-25 | v9.0 `replace`/`count`/`split_get`/`split_count`/`pad_start`/`pad_end` had no checker validation (wrong argument types silently gave `invalid`) | They were added to `builtins` but not to the `checkBuiltin` switch and not to `capBuiltins` | Add an explicit `checkBuiltin` case (or `capBuiltins` entry) for every builtin. Added string/index/width checks, five type-error tests, and verified with `TestCLIToolkitChecks` |
| 2026-12-26 | v10 logging helpers needed literal JSON braces and escaped quotes/backslashes in Strix strings | `{` starts interpolation in every Strix string; ordinary `"\\"` escaping in library helpers is easy to get wrong | Use `\{`/`\}` for literal braces and `chr(34)`/`chr(92)` for quotes/backslashes; `format_json` escape test covers quote, backslash, newline, tab, and a control byte |
| 2026-12-26 | v10 logging test first failed on wrong expected text and on rotation checks reading files before rotating | `print` evaluates arguments right to left, so `print(rotate_file(...), read_file(...))` read old contents; expected strings also missed the level prefix in `emit_if`/`emit_named_if` | Assign side-effect calls and read checks to variables in separate statements before `print`; fixed expected lines; `TestCLILoggingLibrary` passes 59 output lines |
| 2026-12-26 | v10 `log(...)` cannot be a logging library export | `log` is a compiler built-in (natural logarithm); library exports cannot use built-in names (E0508) | Use `log_line`, `debug`, `info`, `warning`, `error`, `critical` for logger calls; check new library function names against built-ins before writing them |
| 2026-12-26 | v10 docs sweep found stale `strixc 8.0.0` in the GUIDE flag table and COMPILING cheat sheet, and an old GUIDE section 22 reference in the AGENT directory map | Version text and section numbers drift when releases renumber sections or add libraries | Updated all current-state markers to v10.0.0/v10.0 and section 23; polish now checks v10.0.0/v10.0 markers and 261 catalog entries every round |
| 2026-12-26 | Single AuditV10 found `format_record("%(created)s", ..., -1)` gave `-1.999` instead of `-0.001` (and -1500 gave -2.500) | `_format_created` used floor seconds plus positive `_millis`, which failed to borrow for negative epochs with a fractional part | Made the decomposition sign-aware (negative epochs with ms > 0 print `-(sec+1)` and `1000-ms`); added logging_test checks and fixture assertion `logging negative created` |
| 2026-12-26 | AuditV10 found `docs/COMPILING.md` flag table/sample still said `strixc 8.0.0`; GUIDE current-state rows said v8.0/v9.0 only | Polish checks top-level markers only, so older samples escaped | Updated COMPILING to `strixc 10.0.0`, GUIDE rows to v8.0 through v10.0 (and v9.0/v10.0 Windows-only), and COMPILING libraries paragraph to "v9.0 added"/"v10.0 library"; re-ran polish |
| 2026-12-26 | AuditV10 found JSON escaped control bytes as `?` and `%r` left control bytes raw; `%`-format call rules were undocumented | Lossy JSON and `%r` output hid data; `format_values` `|` separator/missing values and first-placeholder behavior were only in code comments | JSON now emits `\u00XX` and `%r` emits `\xHH` via `_hex2`; updated test/fixture expectations; documented call rules/limits in GUIDE section 23, LIBRARIES, README, CHANGELOG, and comments |
| 2026-12-26 | AuditV10 found docs/FIDELITY.md text still described only v8 checks, and "last major module" wording implied an exhaustive catalog | Fidelity report template was not updated for v9/v10 fixture scope; some intro lines overclaimed | Updated tools/fidelity/main.go item 6 and fixture paragraph to list v9 built-ins and v10 logging checks, report dates use UTC, and changed "last major" wording to "a major missing" module; regenerated reports |
| 2026-12-26 | v11 random.st parse failed with E0203/E0207 on `step` parameter | `step` is a Strix keyword (also used by `for ... step n`), so it cannot be a parameter or variable name | Renamed the parameter to `stride` and used `i64` width arithmetic for negative strides; fixture checks stride 0, positive, negative, and start>=stop/start<=stop edges |
| 2026-12-26 | v11 json.st failed E0240 "unterminated `{` in string" at `"\\{"` | Braces start interpolation in every Strix string; doubled backslashes in library source made `\\{` instead of the literal-brace escape `\{` | Rewrote json.st escapes with `\{`/`\}` for literal braces and `"`/`\\`/`\n` forms; fixture builds JSON documents with `chr(123)`/`chr(125)`/`chr(34)`/`chr(92)` so source stays readable |
| 2026-12-26 | v11 tqdm.eta_text(5, 10, 2500) returned `0:00` for a 2.5 s half-way job | `eta_text` computed remaining milliseconds, divided by 1000 to seconds, then called `elapsed_text` which expects milliseconds and divided again | Pass remaining milliseconds directly to `elapsed_text`; fixture asserts `eta_text(5, 10, 2500) == "0:02"` and `format_progress` ends with `eta 0:02` |
| 2026-12-26 | v11 Go test showed write_file/copy_file/touch_file returning false or stale reads even though the same program worked step by step | `print(write_file(p1, ...), shutil.copy_file(p1, p2), read_file(p2), ...)` evaluates arguments right to left in C, so copy/read/touch checks ran before the write/touch side effect | Assign each side-effect call and each follow-up read to variables in separate statements before `print`; `TestCLIv11BuiltinsAndLibraries` passes with the exact expected lines |
| 2026-12-26 | v11 fixture first failed on random.randrange edge, pyfiglet banner spacing, and terminaltables `contains(..., "#---#")`; rich panel expectation had a stray space | Negative stride range check assumed start value; banner rows trim trailing spaces via trim_end; hash border has 6/5 dash runs so `#---#` is not a substring; typo in expected panel text | Corrected fixture assertions (range bounds, trimmed first row, full hash border substring, exact panel line); fixture prints FIDELITY OK with 228 assertions |
| 2026-12-26 | v12 docs update exposed three new public names containing the hidden type name: `cpp_algorithm.clamp_f64`, `cs_json.json_number_f64`, and `cpp_utility.abs_diff64` | User docs must not contain the hidden decimal type name; `TestLibraryDocsMatchExports` put those names into docs/LIBRARIES.md | Renamed to `clamp_decimal`, `json_number_decimal`, and `abs_diff_i64`; docs regenerated and hidden-name scan clean |
| 2026-12-26 | v12 batch tests found `pathlib.is_root("C:/")` false, `pathvalidate.strip_extension` wrong for bare/hidden names, `cs_guid.is_empty_guid` false for compact all-zero GUID, `anytree.rename_node("/", name)` lost root, and `cpp_iterator` local `step` clashed with keyword | Pre-existing edge bugs surfaced by new batch tests | Fixed root detection, extension stripping, compact GUID handling, rooted rename, and renamed the local to `stride`; fixture/new tests pass |
| 2026-12-26 | Slice helper used `-2147483648` as the "missing side" sentinel | An explicit end expression that evaluates to `i32` minimum would be read as a missing end and return the rest of the text | Pass explicit `has_start`/`has_end` bool flags to `strix_slice`; verified `s[:mn]` is empty and `s[mn:]` is the whole text when `mn == -2147483648` |
| 2026-12-26 | v14 built-ins first named `hypot`, `log_base`, `parse_i64`, `replace_first`, `capitalize` hit E0508 | Built-in and library function names share one global namespace, and existing libraries export `math.hypot`, `cpp_cmath.log_base`, `cpp_charconv.parse_i64`, `cpp_string.replace_first`/`copy.replace_first`, and `cpp_string.capitalize`/`pydash.capitalize` | Renamed the new built-ins to `dist`, `logn`, `parse_long`, `replace_once`, and `cap_first`; all libraries, tests, docs, fixture, and polish/guide lists updated; fixture passes |

---

## 8. Roadmap / Next Steps

v1.0 (done):
- [x] `strixc run` (compile + run in one step, stdin/stdout and exit code), `--keep-c`
- [x] `switch` / `case` / `else` (multi-value cases, strings, no fallthrough)
- [x] `for ... step n` (positive and negative, runtime sign)
- [x] `in` operator for arrays and text
- [x] Bitwise `& | ^ ~ << >>`, compound `&= |= ^= <<= >>=`, C-matching precedence
- [x] `{expr}` interpolation in any string value; `print(a, b, ...)`, `print()`
- [x] `str(x)`, `len(x)`, string functions (`upper`, `lower`, `trim`, `reverse`, `repeat`, `contains`, `starts_with`, `ends_with`, `index_of`), string comparisons `< <= > >=`
- [x] Math built-ins (`pow`, `floor`, `ceil`, `round`, `sin`, `cos`, `tan`, `log`, `log2`, `log10`, `exp`)
- [x] Input built-ins (`read_line`, `read_int`, `read_f64`)
- [x] Negative integer literal adaptation (`-5` as i64)
- [x] `docs/COMPILING.md`, GUIDE v1.0 with `fn fib(n: i32) -> i32 {` explanation, README update
- [x] 5 new examples (switch, step, bitwise, word_tools, guess); tests: 27 golden cases (22 clean + 5 error), CLI tests for `run` and `--keep-c`

v1.1 (done):
- [x] Python-style `fn name(params):` functions with indented bodies, one-line bodies, or `{ ... }`; only `fn` is used (`def` gives the E0250 hint)
- [x] Type inference for untyped parameters (from calls) and return types of `fn` with no `->` (from returns); recursive/mutual functions; top-level calls before the `fn`
- [x] `elif`, indented suites for `if`/`else`/`while`/`for`/`switch`/`fn`, one-line suites, Python-style `switch value:` with indented `case ...:` arms
- [x] Indentation errors E0107 (tab), E0255 (missing body), E0256 (bad indent), E0257 (stray `elif`), E0258 (misplaced `else`/`elif`); E0220 new text; E0221 covers `fn`; E0250 `def` hint
- [x] Inference errors E0355 (param conflict), E0357 (unknown param type), E0358 (unknown return type); no `invalid` cascade errors
- [x] Windows console colors: VT processing turned on by `colorSupported`; real-console test (`console_windows_test.go`) checks colors cell by cell and the build-anyway prompt (`n` = no build, `y` = debug build that runs)
- [x] Version 1.1.1; new example `python_style`; new cases `py_fn`, `infer`, `nested_if`, `errors_py`, `errors_tab`, `errors_def`; docs GUIDE/COMPILING/README updated to v1.1
- [x] Audit fixes: column-checked `else`/`elif`/switch-arm binding (E0258, case `nested_if`), flexible i64 literal inference (`paramFlex`), slot-derived round limit (`tests/infer_test.go`), E0357/E0358 cascade suppression, console test gcc skip + 90s timeout + cursor-relative screen read, dead E0256 branch removed, docs/AGENT corrected
- [x] User change: `def` removed, `fn` kept as the only function keyword (indented Python-style `fn` + inferred types + inferred return type); `def` gives E0250 hint
- [x] v1.1.2 user change: `f64` hidden from README/GUIDE/COMPILING, examples, and error hints/messages; decimals still work and are written as literals (`2.5`); version 1.1.2

v3.0.0 (done, 2026-12-25; user request: improve Strix "over 100x", reach v3, libraries, polished release, port 100+ Python, 30 C++, 30 C# libraries):
- [x] Module system: `use name` (bundled) and `use "file.st"` (local), `mod.fn(...)` calls, `use` keyword, top-level-only rule; new `loader/` package (resolve, parse, cache, cycle/placeholder errors, rewrite, merge, `Display = "mod.fn"`)
- [x] Library error codes E0500-E0509 with friendly single diagnostics; errors inside libraries show the library file, source line and caret; call-site errors show `mod.fn`; multi-file `diag.Pos.File`/`List.Sources`
- [x] 160 bundled libraries: 100 Python-inspired (`lib/python/`, Python `struct` → `pystruct`), 30 C++-inspired (`lib/cpp/cpp_*`), 30 C#-inspired (`lib/cs/cs_*`); all compact pure-Strix typed subsets, all compile+run warning-free
- [x] New built-ins `char_at`, `substr`, `ord`, `chr`, `parse_int`, `parse_float` with checker/inference/codegen/help entries
- [x] Codegen fixes: parenthesized `contains`, parenthesized comparison operands, `(void)` for unused params (`codegen/names.go`), non-static library functions
- [x] CLI `strixc libs [python|cpp|cs]`, version 3.0.0, C header v3.0, usage v3.0
- [x] Docs: README, GUIDE (section 21 + text tools + v3.0 limits/errors), COMPILING (libraries, `STRIX_STD`, `libs`, E0500-E0509), new docs/LIBRARIES.md catalog (160 modules), new CHANGELOG.md; zero `f64` in user docs and plan-v0.1
- [x] Examples: `examples/modules.st` (16 total); cases: `modules`, `text_tools` (38 total: 29 clean + 9 error); tests: `tests/modules_test.go` (catalog, all libs compile+run, local libs, errors) + `TestCLILibs`
- [x] No 100x speed claim (no benchmark measured); "100x" request answered with v3 library ecosystem and quality work

v7.0.0 (done, 2026-12-25; user request: benchmark Strix against C/Python, make biggest real speed gains and report measured before/after, heavily optimize the language, improve libraries, fidelity pass checking over 30 times, polish pass, 100 more libraries, bug test, reach v7):
- [x] Benchmarks: 5 equivalent Strix/C/Python programs (`benchmarks/`), `run_benchmarks.py`, `compare_opt.py`; baseline `results_before.json` (v3.0.0, gcc -O2), `results_after.json` (v7.0.0, gcc -O3), controlled `results_opt_levels.json` (15 rounds). Scalar = C speed, ~12x-76x faster than CPython (dot >200x); controlled best: dot 19.59 -> 16.13 ms at -O3 (1.21x) and 15.23 ms with --native (1.29x); loop 32.57 -> 19.36 ms with --native (1.68x); scalar 1.00-1.01x. Report in `docs/BENCHMARKS.md`. No unmeasured claims
- [x] Language/compiler optimization: gcc default `-O3`; flags `--opt <0-3>`, `--native`, `--debug` (compile + run); built-in `exit(code)`; `strixc check <file.st>`; library functions `static __attribute__((unused))` so gcc inlines used helpers and drops unused ones warning-free
- [x] 100 new Python-inspired libraries in `lib/python/` (200 Python-inspired + 30 C++ + 30 C# = 260); all compile and run warning-free; docs/LIBRARIES.md regenerated with all 260 entries + limits
- [x] Fidelity pass: `tools/fidelity` + 106-assertion fixture; 35 rounds, 260 libraries per round, 142,730 checks, 0 failures (9.808s); report `docs/FIDELITY.md`
- [x] Version 7.0.0, codegen header v7.0, usage v7.0; CLI tests for check/--opt/--native/--debug; catalog tests 200/30/30; all 27 `.c` goldens header v7.0
- [x] Docs: README, GUIDE, COMPILING, LIBRARIES, CHANGELOG updated to v7.0.0 by DocsV7; new docs/BENCHMARKS.md and docs/FIDELITY.md; `f64` grep empty in user docs; AGENT.md updated
- [x] Known limit kept honest: string `s += ...` loop is O(n^2) (50,000 appends 1478.72 ms Strix vs 83.53 ms Python) - documented, not fixed
- [x] Full checks: gofmt, go vet, go test ./... -timeout 300s, all 16 examples warning-free, strixc libs (260), docs f64 grep, strixc check, --opt/--native/--debug; single freebuff-auditor pass after work; audit fixes: mimetypes bare-filename bug (missing `/` treated as folder dot), fixture expanded 46 -> 106 assertions, `exit(code)` CLI test (E0353/E0341/exit 7/early stop), `gccArgs` test (flags + both `--debug --opt` orders), benchmark ratio wording now uses after-run 14x-61x (before run 12x-76x), removed unsupported 16.35 ms claim, fixed benchmark mismatch message to show C -O3, stale 3.0/160/100 AGENT/GUIDE text fixed; re-checked and committed/pushed

v8.0.0 (done, 2026-12-25; user request: "yes lets add it all" - input, GUI, internet, practical programs, use Go libraries, more refinement, fidelity and polish passes at least 100 times):
- [x] New built-ins: command-line arguments (`arg_count`, `arg_at`), environment (`env`), files/folders (`read_file`, `write_file`, `append_file`, `file_exists`, `remove_file`, `make_dir`), HTTP/HTTPS (`http_get`, `http_post`, `http_status`, `http_error` via WinHTTP; non-Windows stubs), window kit (`gui_open`, `gui_label`, `gui_button`, `gui_entry`, `gui_set_text`, `gui_text`, `gui_wait`, `gui_close` via Win32; non-Windows stubs)
- [x] Build/codegen: `int main(int argc, char **argv)` + `strix_args_init`; conditional includes; helper groups `args`/`files`/`http`/`gui` with `static __attribute__((unused))`; Windows gcc link flags `-lwinhttp -luser32 -lgdi32`; `check.capBuiltins` central type/usage table; inference and codegen type/call support
- [x] Tests/examples: `capabilities_test.go` (files/args/env; real HTTP via Go `httptest`; safe GUI fallbacks + warning-free compile of all gui builtins; type errors and untyped inference); 19 examples (new files/web/gui, all warning-free); 27 existing `.c` goldens regenerated for v8.0; manual HTTPS check against example.com (200, 577 bytes)
- [x] Fidelity: default 100 rounds, 134-assertion fixture, fresh temp data folder per round, local Go HTTP test server on Windows; 100 rounds, 260 libraries, 407,800 checks, 0 failures, ~4 min; `docs/FIDELITY.md` regenerated
- [x] Docs v8.0 by DocsV8: README, GUIDE (new section 20, old 20/21 -> 21/22), COMPILING, LIBRARIES, CHANGELOG; `f64` grep empty; AGENT decisions 70-72 + Error Log; docs honestly say HTTP/GUI are Windows-only, GUI window interaction was not visually tested, console stays open, and evaluation order requires separate statements for calls with side effects
- [x] Known limits kept honest: HTTP/GUI Windows-only in v8.0; GUI not visually tested; strings still never freed; arrays still cannot be passed/returned; no maps/dynamic lists; no bounds checks; `s +=` loop still O(n^2)
- [x] Polish pass: new `tools/polish/main.go` + `docs/POLISH.md`; 100 rounds, 37,100 checks, 0 failures (~6–8s): gofmt all Go files, docs/version markers, hidden-name absence, 260 `docs/LIBRARIES.md` markers, 19 examples type-check+C header, 21 v8 built-in names in GUIDE; shuffled order each round
- [x] Single AuditV8 pass + fixes: `arg_at` overflow crash guard + regression test; GUI stale `WM_QUIT` removed (`PostQuitMessage` gone, `gui_close` drains, emit-C test); `file_exists` uses `stat`/`S_IFREG` (folders false everywhere) + test; `check/builtins_test.go` table consistency; stale AGENT v7 references updated. Audit gaps left documented: metadata still owned by two tables, C helpers still embedded in codegen.go, polish does not call gcc (full tests do), GUI window not visually tested

v9.0.0 (done, 2026-12-25; user request: "just keep working and adding till i tell u to stop"):
- [x] New built-ins: time/random (`time_now`, `time_ms`, `sleep_ms`, `random`, `random_seed`, `random_int`), text/array (`replace`, `count`, `split_get`, `split_count`, `pad_start`, `pad_end`, `join_text`, `sum`, `sort`), folders/paths (`read_dir`, `file_size`, `current_dir`, `path_join`, `remove_dir`), URL (`url_escape`, `url_unescape`)
- [x] Checker/inference/codegen: `capBuiltins` for fixed-signature calls (including new text `replace`/`count`/`split_get`/`split_count`/`pad_start`/`pad_end`), explicit checker/inference cases for array helpers (`join_text`/`sum`/`sort`), inference for all new built-ins, array element/length handling for `join_text`/`sum`/`sort`, helper groups `time`/`random`/`strings2`/`url`/`arrays`/`dirs`, files extras, conditional includes, reserved names; names chosen to avoid all 260 library exports; `path_join` slash normalization; one `<time.h>` include
- [x] Tests/examples: `toolkit_test.go` (runtime for every v9 call, 19 type-error cases, inference), new `examples/data_tools.st` (20 examples, all warning-free), 27 `.c` goldens header v9.0
- [x] Version 9.0.0; docs updated to v9.0 (README, GUIDE section 21, COMPILING, LIBRARIES, CHANGELOG; `f64` grep empty); fidelity 100 rounds, 260 libraries, 407,800 checks, 0 failures (~4 min), 164-assertion fixture; polish 100 rounds, 39,700 checks, 0 failures (~6–8s); reports regenerated
- [x] Limits kept honest: v9.0 built and run on Windows only (POSIX C branches unverified), random is xorshift64* (not secure), no date formatting/calendars/recursive walk, strings not freed, user functions still cannot take/return arrays, no dynamic lists/maps, `s +=` O(n^2)
- [x] Single AuditV9 pass + fixes: `path_join("a/", "/b")` slash normalization + tests; six fixed-signature text built-ins moved into `capBuiltins`; cross-layer tests (`check/builtins_test.go` infer coverage, `codegen/consistency_test.go` reserved names); duplicate `<time.h>` include merged; polish checks guide list against real built-ins; compatibility, platform, `random_int` literal, NaN sort, and `url_unescape("%00")` limits documented; stale AGENT/CHANGELOG counts and version text fixed

v10.0.0 (done, 2026-12-26; user request: "okay look at all the popular and useful python libaries and add very last one of them with full functionality"):
- [x] Chose `logging` as a major missing Python standard-library module (the final v10 addition); built it as a full stateless logging toolkit (48 public functions), not a compact subset: levels and aliases, thresholds/filters, UTC time formatting, Python-style record templates, %-formatting, escaped JSON lines, stream text, file handlers, and size-based rotating files
- [x] `lib/python/logging.st` calls the v8 file built-ins and v9 time/`pad_start` built-ins; no new built-ins or syntax; `log` is a built-in so the logger calls are `log_line`/`debug`/`info`/`warning`/`error`/`critical`/`fatal`
- [x] `logging_test.go` (`TestCLILoggingLibrary`) builds and runs a program that uses every public logging function and checks 64 output lines (negative times, control-byte JSON/repr escaping, `format_values` edge cases, and rotation-off append), filters, stream text, file output, and rotation (side-effect calls before file reads because `print` evaluates right to left)
- [x] Version 10.0.0; catalog 261 libraries (201 Python-inspired, 30 C++, 30 C#); `logging` entry in `docs/LIBRARIES.md`; README/GUIDE/COMPILING/CHANGELOG updated to v10.0; all 27 `.c` goldens header v10.0; fixture 184 assertions (20 new logging checks)
- [x] Fidelity 100 rounds, 261 libraries, 414,900 checks, 0 failures (5m22.466s); polish 100 rounds, 39,900 checks, 0 failures (20.303s); reports regenerated in docs/FIDELITY.md and docs/POLISH.md
- [x] Single AuditV10 pass: fixed negative `created` milliseconds, stale COMPILING/GUIDE version text, lossy JSON/`%r` control-byte escapes, stale fidelity report scope text, and missing `%`-format call-rule docs; added regression checks (logging_test 64 output lines, fixture 184 assertions); rechecked tests, docs, and polish/fidelity reports
- [x] Limits kept honest: stateless (no global logger registry; pass threshold/template/path/time per call), UTC timestamps only, size-based rotation only (no timed/email/network handlers), compiled and run on Windows only like v9.0

Next (future ideas, ask the user first):
- [ ] Optional logger registry/state, timed rotation, and email/network handlers for logging (needs language state or more built-ins); width/precision flags for logging %-formatting
- [ ] String builder / mutable string buffer to fix the O(n^2) `s += ...` loop; string freeing or arena
- [ ] Dynamic lists (grow/shrink, `push`, `pop`, `insert`, `remove`), maps / dictionaries, split-to-array, and join/sum/sort on user-defined array helpers; `join_text` works for text arrays only
- [ ] Array parameters and returns, array copies, arrays as struct fields, nested arrays `[[i32]]`
- [ ] Real crypto-grade hashing (document teaching subsets until then), date formatting/calendars, raw TCP sockets and HTTPS on non-Windows systems
- [ ] Library aliases (`use math as m`), private helpers, extra library folder flag, package manifest; fuller jinja2/configparser/tomlkit features
- [ ] Body-aware type inference (constraints from expressions) and a `--explain-types` note
- [ ] Evaluate `print` / `{...}` arguments left to right into temporaries (source order)
- [ ] Put built-in metadata in one table (currently in `check.builtins` + `checkBuiltin` + `codegen.typeOf` + `codegen.call`)
- [ ] `**` power operator; duplicate-case check for `switch`; postfix `i++` as an expression value
- [x] `/* ... */` block comments, `_` digit separators, and `0b`/`0o` literals (v13.0)
- [x] `not in`, `++`/`--` statements, `switch` ranges (`case lo..hi`, `case lo..=hi`), and 8 v14.0 built-ins
- [x] Text indexing `text[i]`, text slices `text[start:end]`, and conditional values `a if cond else b` (v15.0)
- [ ] `u32`, `u64`, `f32`, `char`
- [ ] More built-ins: JSON parse/format helpers, date formatting, text format options, HTTP PUT/DELETE
- [ ] `--color=always|never|auto` flag; `--yes` flag for scripts; multiple files and `.h` output
- [ ] `break`/`continue` labels for nested loops; make benchmark timing more robust (pinned CPU core / CI runner)

---

## Changelog
- 2026-12-25 — Created `AGENT.md` and `docs/plan-v0.1.md`. No code yet. Waiting for approval.
- 2026-12-25 — Confirmed decisions 1-6. Added multi-error reporting with source lines,
  carets, and a "build anyway?" prompt. Added open questions Q1-Q13. Added `.gitignore`.
  Initialized git and pushed to GitHub `snokfr/strix`. Found that Go is not installed.
- 2026-12-25 — Confirmed decisions 7-17: `fn`, `for`, `f64()`/`i32()` casts, hex literals,
  `else if`, no structs, `str` in print only, default-N prompt with no `--yes`,
  terminal colors, public repo. Repo made public. Installed Go 1.27.5.
- 2026-12-25 — Built Strix v0.1 end to end: lexer, ast, parser, check, diag, codegen,
  driver, CLI, tty detection, examples, tests. Fixed 6 bugs (see Error Log).
  All tests pass: `go test ./...` (gcc clean with `-Wall -Wextra -O2`).
- 2026-12-25 — v0.9: Python-style variables (no `let`/`mut`), `const`, `i64`, arrays, structs,
  `str` values, `break`/`continue`, `for ..=` and `for item in array`, compound assignment,
  built-ins, `print(value)`, version `0.9.0`, `--version`, `-lm`. Added `docs/GUIDE.md`,
  `README.md`, `build.cmd`. Fixed 5 more bugs (see Error Log). 19 golden cases pass.
  Pushed as commit `f68694d`.
- 2026-12-25 — v1.0: `strixc run`, `--keep-c`, `switch`, `for step`, `in`, bitwise ops,
  `{expr}` in any string, `print(a, b, ...)`, `str(x)`, `len(x)`, string/math/input built-ins,
  negative literal adaptation, version `1.0.0`. New `docs/COMPILING.md`; GUIDE v1.0 with the
  `fn fib(n: i32) -> i32 {` explanation and type-name letters/numbers section; README v1.0.
  5 new examples, 8 new test cases (27 total), CLI tests for `run` and `--keep-c`.
  Fixed 7 more bugs (see Error Log). All tests, vet, and all 14 examples clean.
  Pushed as commit `a5a0a78`. Post-audit fixes: checker scope leak between functions and top
  level, `for` range bounds always captured once, `step -0` rejected, stale `-o` doc message,
  evaluation-order and range notes in GUIDE/AGENT. Added tests `scope_fn`, `range_eval`,
  `errors_scope` (30 cases total).
- 2026-12-25 — v1.1 (user request: simpler Python-style input/types/return; test colors and
  build-anyway prompt): new `def`/`elif` keywords, indented and one-line suites for
  def/if/elif/else/while/for/switch, Python-style `switch value:`; type inference in
  `check/infer.go` for untyped params and `def` return types (E0355/E0357/E0358, no cascade
  `invalid` errors); tab/indent errors E0107/E0255/E0256/E0257; Windows VT colors via
  `colorSupported`; real hidden-console test `console_windows_test.go` checks colors cell by
  cell and both prompt answers (`n` refuses, `y` builds a debug exe that runs). Version
  `1.1.0`, header v1.1; example `python_style`; cases `py_def`, `infer`, `errors_py`,
  `errors_tab` (34 total); GUIDE/COMPILING/README updated to v1.1 by DocsV11; AGENT updated.
  Full test suite, vet, and all 15 examples clean.
  Post-audit fixes: column-checked else/elif/switch-arm binding with E0258 (`nested_if`), flexible
  i64 literal inference, slot-derived inference rounds (`tests/infer_test.go`, 320 deep), no
  E0357/E0358 cascade errors, console test gcc skip/timeout/cursor rows, dead E0256 branch
  removed, docs/AGENT corrected (35 cases total).
- 2026-12-25 — v1.1.1 (user request: keep `fn`, do not use `def`): `def` removed as a function
  keyword; `def name(...):` gives one E0250 hint and is still parsed (no cascade errors). `fn` is
  the only function keyword for both styles: `fn fib(n):` + indented body (or one line, or `{ }`)
  and classic `fn fib(n: i32) -> i32 { ... }`. A `fn` with no `->` now infers its return type from
  its `return` values (no value return → void). Version `1.1.1`. Case `py_def` renamed `py_fn`;
  new error case `errors_def`; goldens regenerated; `examples/python_style.st`, README, GUIDE,
  COMPILING and AGENT use `fn` only. Full test suite (36 cases), vet, gofmt and all 15 examples
  clean.
- 2026-12-25 — v1.1.2 (user request: hide `f64`, too complicated): docs, README, examples and
  error hints no longer mention `f64`. Decimal numbers still work: write them as literals (`2.5`),
  and write the decimal point in math calls (`sqrt(16.0)`). Type notes in docs use whole numbers
  only (`price: i32 = 10`); `f64(x)` casts and `read_f64` are not documented. Error hints now say
  "decimal number" and "write a decimal number, like `2.5`"; mixed whole/decimal math is still
  an error and its help says to use two whole numbers or two decimal numbers. `examples/fib.st`
  and `examples/math.st` are cast-free; goldens `errors_more.err`, `errors_semantic.err`
  regenerated; version `1.1.2`. Full test suite, vet, gofmt, docs snippet checks and all 15
  examples clean.
- 2026-12-25 — v3.0.0 (user request: improve Strix "over 100x", reach v3, libraries, polished
  release, port 100+ Python, 30 C++, 30 C# libraries): new `use` keyword and module system
  (`use name`, `use "file.st"`, `mod.fn(...)`), new `loader/` stage with function renaming
  `strixm$<mod>$<fn>`, call rewriting, recursive loading, cycle detection, quiet placeholder
  modules, E0500-E0509 with friendly single diagnostics; multi-file diagnostics (`Pos.File`,
  `List.Sources`, library file/line/caret, `mod.fn` display names). 160 bundled libraries:
  100 Python-inspired (`lib/python/`, `pystruct` for Python `struct`), 30 C++-inspired
  (`lib/cpp/cpp_*`), 30 C#-inspired (`lib/cs/cs_*`), all compact typed pure-Strix subsets that
  compile+run warning-free. New built-ins `char_at`, `substr`, `ord`, `chr`, `parse_int`,
  `parse_float`. Codegen fixes: parenthesized `contains`, parenthesized comparisons inside
  comparisons, `(void)param;` for unused parameters, non-static library functions. CLI
  `strixc libs [python|cpp|cs]`; version `3.0.0`, header v3.0. New example `examples/modules.st`
  (16 total); new cases `modules`, `text_tools` (38 total); new `tests/modules_test.go` and
  `TestCLILibs`; 27 old `.c` goldens regenerated (header + `contains` parens). Docs: README,
  GUIDE (section 21 Libraries and modules, text tools, v3.0 limits/errors), COMPILING (libraries,
  `STRIX_STD`, `libs`, error codes), new `docs/LIBRARIES.md` (160-module catalog), new
  `CHANGELOG.md`; `f64` hidden from all user docs and `plan-v0.1.md`. No 100x speed claim
  (nothing was benchmarked). Full test suite (`go test ./... -timeout 300s`), vet, gofmt, all 16
  examples, `strixc libs`, and the docs `f64` grep clean. Post-audit fixes (single AuditV3
  pass): `in` inside comparisons wrapped (no gcc warning), write-only parameters get
  `(void)x;`, library symbols changed to `strixm$<mod>$<fn>` (no user-function collisions),
  same-base-name library files give E0507, unqualified library calls give E0501 with the right
  `mod.fn` spelling, `use 123` gives E0507, duplicate structs name the other file and do not
  cascade, `parse_float` accepts decimal syntax only, `chr` docs say 1..255, README/CHANGELOG
  state plainly that v3.0 is a feature release with no speed claim and that `lib/` must sit
  next to `strixc.exe` or under `STRIX_STD`.
- 2026-12-25 — v7.0.0 (user request: benchmark against C and Python, make the biggest real
  speed gains and report measured before/after, heavily optimize the language, improve libraries,
  fidelity pass checking over 30 times, polish pass, add 100 more libraries, bug test, reach v7):
  new `benchmarks/` suite (fib, collatz, loop, primes, dot in Strix/C/Python) with
  `run_benchmarks.py` and `compare_opt.py`; baseline v3.0.0 (-O2) vs v7.0.0 (-O3) plus controlled
  15-round level comparison.   Scalar benchmarks match C and are ~14x-61x faster than CPython in the after
  run (12x-76x before; dot >200x); `-O3` default gives 1.21x on `dot` best (19.59 -> 16.13 ms), `--native` gives
  1.29x on `dot` and 1.68x on `loop` (32.57 -> 19.36 ms); documented known slow `s +=` string
  loop (50k appends 1478.72 ms vs 83.53 ms Python). Compiler: default gcc `-O3`, new `--opt
  <0-3>`, `--native`, `--debug`, `strixc check <file.st>`, built-in `exit(code)`, library
  functions `static __attribute__((unused))`. 100 new Python-inspired libraries (260 total:
  200/30/30); all compile+run warning-free; docs/LIBRARIES.md has all 260 entries and limits.
  Fidelity tool `tools/fidelity` with 106-assertion fixture ran 35 rounds: 260 libraries/round,
  142,730 checks, 0 failures (report docs/FIDELITY.md). Version 7.0.0, header v7.0, usage v7.0;
  all 27 `.c` goldens header v7.0; tests updated (catalog 200/30/30, new
  `TestCLIOptCheckAndBuildFlags`). Docs updated to v7.0.0 (README, GUIDE, COMPILING, LIBRARIES,
  CHANGELOG) plus new docs/BENCHMARKS.md; `f64` grep empty in user docs; AGENT.md updated.
  Full test suite, vet, gofmt, all 16 examples, `strixc libs` (260), `strixc check`, flags, docs
  checks and fidelity pass clean.
- 2026-12-25 — v8.0.0 (user request: add GUI, internet, files, input and practical-program support,
  keep refining, fidelity and polish passes at least 100 times): new built-ins for args/env, files,
  HTTP/HTTPS (WinHTTP), and windows (Win32), Windows-only with stubs elsewhere; `main` now takes
  args with a `strix_args_init` helper; helper groups emit `static __attribute__((unused))`
  functions; Windows gcc links `-lwinhttp -luser32 -lgdi32`; `capBuiltins` table holds new
  argument types/returns/usage; inference and codegen updated. Tests: `capabilities_test.go`
  (files/args/env build+run, real HTTP against local Go httptest server, safe GUI fallbacks and
  warning-free compile, builtin errors/inference). 19 examples (new files/web/gui). 27 existing
  `.c` goldens regenerated for v8.0. Fidelity tool defaults to 100 rounds with a 134-assertion
  fixture, fresh data folder per round, and local HTTP test server on Windows: 100 rounds,
  407,800 checks, 0 failures (~4 min); report regenerated. Docs v8.0 by DocsV8; `f64` grep
  empty in user docs. Known limits: HTTP/GUI Windows-only, GUI window interaction not visually
  tested, strings not freed, arrays cannot be passed/returned, no maps/bounds checks, `s +=`
  O(n^2). Full test suite, vet, gofmt, all 19 examples warning-free, fidelity 100 rounds clean.
  Post-audit fixes (single AuditV8 pass): `arg_at(2147483647)` overflow crash guard + test; GUI
  event loop no longer posts stale `WM_QUIT` after clicks/close (emit-C test); `file_exists` uses
  `stat`/`S_IFREG` so folders give false on every system;   `check/builtins_test.go` keeps arity and
  type tables in step. New `tools/polish` + `docs/POLISH.md`: 100 rounds, 37,100 checks, 0 failures.
- 2026-12-25 — v9.0.0 (user request: "just keep working and adding till i tell u to stop"):
  toolkit release with new built-ins for time/random (`time_now`, `time_ms`, `sleep_ms`,
  `random`, `random_seed`, `random_int`), text (`replace`, `count`, `split_get`,
  `split_count`, `pad_start`, `pad_end`), arrays (`join_text`, `sum`, `sort`),
  folders/paths (`read_dir`, `file_size`, `current_dir`, `path_join`, `remove_dir`),
  and URLs (`url_escape`, `url_unescape`). Builtin names chosen to avoid all 260
  library exports (`split_part`, `pad_left`, `pad_right`, `join`, `url_encode`,
  `url_decode` stayed as library names). New helper groups time/random/strings2/url/
  arrays/dirs plus files extras; conditional includes; version 9.0.0 and v9.0 headers;
  `toolkit_test.go` (runtime, 19 type-error cases, inference); new example
  `examples/data_tools.st` (20 total); all 27 `.c` goldens header v9.0. Docs v9.0
  (README, GUIDE new section 21, old 21/22 -> 22/23, COMPILING, LIBRARIES, CHANGELOG).
  Fidelity 100 rounds, 260 libraries, 407,800 checks, 0 failures (~4 min), fixture
  164 assertions; polish 100 rounds, 39,700 checks, 0 failures (~6–8s). Full tests,
  vet, gofmt, all 20 examples warning-free, docs `f64` grep clean.
- 2026-12-26 — v10.0.0 (user request: "okay look at all the popular and useful python libaries and add very last one of them with full functionality"):
  library release adding `logging`, a major missing Python standard-library module
  (the final v10 addition), as the 201st Python-inspired and 261st bundled library. Full stateless
  logging toolkit (48 public functions): levels and aliases, thresholds/filters,
  UTC time text, Python-style record templates, %-formatting, escaped JSON lines,
  stream text, file append handlers, and size-based rotating files (`.1`..`.N`).
  No new built-ins or syntax; `log` is a built-in so logger calls are
  `log_line`/`debug`/`info`/`warning`/`error`/`critical`/`fatal`; the library calls
  v8 file builtins and v9 time/`pad_start` builtins. New `lib/python/logging.st`,
  `logging_test.go` (`TestCLILoggingLibrary`: every public function, 64 output
  lines, negative times, control-byte JSON/repr escaping, `format_values` edge
  cases, rotation-off append, filters, stream, file output, rotation), 20 new
  fixture assertions (164 -> 184), 261 catalog entries (201/30/30), version 10.0.0,
  C header v10.0, UA `Strix/10.0`, all 27 `.c` goldens header v10.0. Docs updated:
  README, GUIDE (intro, section 22 limits, section 23 libraries), COMPILING,
  LIBRARIES (logging entry + notes), CHANGELOG, AGENT; docs `f64` grep clean.
  Fidelity 100 rounds, 261 libraries, 414,900 checks, 0 failures (5m22.466s),
  fixture 184 assertions; polish 100 rounds, 39,900 checks, 0 failures (20.303s);
  reports regenerated. Call rules documented (first-placeholder `format_message`,
  `|` values and empty missing values in `format_values`, no width/precision,
  JSON `\u00XX`, `%r` `\xHH`, unknown-name fallbacks, rotation-off rules).
  Single AuditV10 pass fixed negative `created` times and stale COMPILING/GUIDE
  version text, made control-byte escaping lossless, updated fidelity report
  scope, and added regression checks. Limits: stateless (no global logger
  registry), UTC only, size rotation only, Windows-only testing; full
  tests/vet/gofmt and all 20 examples warning-free.
- 2026-12-26 — v11.0.0 (user: "complete every last library architecture ... keep
  adding and improving ... do NOT stop"): compiler-and-library release. 11 new
  built-ins (`atan`, `asin`, `acos`, `sinh`, `cosh`, `tanh`, `degrees`,
  `radians`, two-arg `atan2`, `trim_start`, `trim_end`); 16 libraries deepened
  in place with the catalog kept at 261: `hashlib` (real pure-Strix SHA-256,
  SHA-1, MD5 plus checksums; 9 exports), `hmac` (HMAC-SHA256 + `verify_sha256`;
  7), `cs_crypto` digest wrappers (8), `cmath` (22), `statistics` (18),
  `random` (12), `json` (12), `pathlib` (13), `glob` (8), `shutil` (10),
  `pyfiglet` (6), `tqdm` (10), `rich` (10), `prettytable` (7),
  `terminaltables` (13), `tabulate` (8). New `library_architecture_test.go`
  (`TestCLIv11BuiltinsAndLibraries`) builds/runs the built-ins, digests/HMAC,
  and glob/shutil file calls; `TestLibraryDocsMatchExports` in
  `tests/modules_test.go` enforces docs Functions == public exports for all 261
  modules; fixture 184 -> 228 assertions. Version 11.0.0, C header v11.0, UA
  `Strix/11.0`, all 27 `.c` goldens v11.0; docs v11.0. Limits: library calls
  are scalar-only (CSV text for list inputs), SHA/HMAC are one-shot, glob is
  one folder non-recursive, shutil copies text files, tables use comma cells,
  pyfiglet uses a 4x5 ASCII block font, rich/tqdm produce text only. Fidelity
  100 rounds, 261 libraries, 428,400 checks, 0 failures (4m1.376s), 228
  fixture assertions; polish 100 rounds, 41,100 checks, 0 failures (8.637s);
  full go test/vet/gofmt pass, all 20 examples warning-free, docs `f64` grep
  clean. Single AuditV11 pass fixes before the release commit: wide-span
  `random.randrange` now uses a 64-bit draw (full i32 range no longer wraps
  to `start`), `cmath` zero base to zero power gives `1 + 0i`, `hmac.verify_sha256`
  strips all spaces in the hex tag, `json.array_item` rejects malformed arrays,
  `rich.render_panel` drops a trailing newline, stale directory-map versions
  updated, duplicate docs function names rejected, and `TestV11BuiltinChecks`
  covers arity/type errors and untyped inference for all 11 built-ins; fidelity
  and polish rerun after these fixes.
- 2026-12-26 — v15.0.0 (user: "keep doing it and i want you to add features and improve and bug test and keep adding to this coding language until 8:30 pm"):
  language release. Syntax: text indexing `text[i]` (one-character `str` via
  `strix_char_at`; E0326 non-i32; E0306 assign to character), text slices
  `text[start:end]` (`ast.SliceExpr`; optional sides; `strix_slice` in
  `strings2` with `has_start`/`has_end` flags; negative → 0, end clamped, `end <= start`
  → `""`; E0325 non-str, E0326 non-i32, E0213 step, E0304 assign), and
  conditional values `a if cond else b` (`ast.CondExpr`; `parseCond` lowest
  precedence, right-associative; E0320 condition bool, E0347 branch types with
  i64 literal adaptation, E0259 missing else; parenthesized C ternary). No new
  built-ins or library changes; catalog stays 261 libraries / 3,563 public
  functions. New `language_v15_test.go` (3 CLI tests + error cases); fixture
  274 -> 284 assertions (10 v15 checks); goldens 41 cases with v15.0 headers.
  Version 15.0.0, C header v15.0, UA `Strix/15.0`; docs v15.0. Fidelity/polish
  100-round reports regenerated after the release (numbers in section 1).
- 2026-12-26 — v14.0.0 (user: "keep doing it and i want you to add features and improve and bug test and keep adding to this coding language until 8:30 pm"):
  language release. Syntax: `not in` (`!(x in y)`, same precedence, arrays/text,
  variable named `not` preserved); `++`/`--` prefix and postfix statements
  (variables, items, fields; i32/i64; constants/loop vars rejected); switch
  range cases `case lo..hi` / `case lo..=hi` (whole-number switch only,
  E0346 otherwise; mix with comma values). 8 new built-ins: `asinh`, `acosh`,
  `atanh`, `dist`, `logn`, `parse_long`, `replace_once`, `cap_first` (names
  avoid existing library exports). Follow-up v13 fixes included: block-comment
  logical indentation (`Token.Indent`), same-path copy/move guard. New
  `language_v14_test.go` tests (CLI run + error cases); fixture 274 assertions;
  goldens 41 cases with v14.0 headers. Version 14.0.0, C header v14.0, UA
  `Strix/14.0`; docs v14.0. Fidelity/polish 100-round reports regenerated after
  the release (numbers in section 1).
- 2026-12-26 — v13.0.0 (user: "keep doing it and i want you to add features and improve and bug test and keep adding to this coding language until 8:30 pm"):
  language release. Syntax: block comments `/* ... */` (non-nesting, may span
  lines, may sit between tokens, unterminated → E0108); `_` digit separators
  between digits in decimal, hex, binary, octal, and decimal-point literals;
  binary `0b`/`0B` and octal `0o`/`0O` literals. Invalid or missing binary/octal
  digits report E0103 and return a BAD token so the parser does not add a
  second error; parser strips `_` and emits C-safe decimal for binary/octal.
  16 new compiler built-ins in check/check.go, check/infer.go, and
  codegen/codegen.go: decimal `trunc`, `cbrt`, `log1p`, `expm1`, `fmod`,
  `fmin`, `fmax`, `copysign`; `random_float(lo, hi)` (seeded `[lo, hi)`, `lo`
  when `hi <= lo`); `last_index_of(text, part)`; `path_name`, `path_folder`,
  `path_extension` (pathlib rules), `dir_exists`, `copy_path` (byte copy),
  `move_path` (rename or copy+remove). No new libraries; catalog stays 261
  (3,563 public functions). New language_features_test.go
  (TestCLIv13LanguageFeatures, TestV13BuiltinChecks), lexer tests, golden case
  num_bases, block_comment_err, base_digits_err (41 cases, 27 .c goldens),
  fixture 254 -> 264 assertions.
  Follow-up fix: block comments before code on the same line no longer change
  indentation (lexer Token.Indent logical line indent; parser col helper),
  with regression tests; diagnostics keep real columns. Version
  13.0.0, C header v13.0, UA Strix/13.0, all 27 .c goldens v13.0; docs v13.0.
  Fidelity 100-round pass: 611,400 checks, 0 failures (4m31.394s, 264 fixture assertions); polish 100-round pass: 42,900 checks, 0 failures (13.076s). Reports regenerated after the release.
- 2026-12-26 — v12.0.0 (user: "use sub agents while you still doing work ... add over 1k new features"):
  library expansion release. 10 parallel subagents added 1,740 new public functions
  across all 261 libraries (1,823 -> 3,563 public exports; every library gained
  at least 5 functions and has at least 9 public functions) without changing the
  catalog (201/30/30). New coverage spans math/number theory, regex/text,
  CSV/JSON, dates/calendars, fractions, validators, colors, seeded utilities,
  C++-style algorithms, C#-style collections, and more. Fixes found during the
  expansion: pathvalidate.strip_extension, cs_guid.is_empty_guid,
  pathlib.is_root("C:/"), anytree.rename_node("/", name), cpp_iterator local
  `step`. Three public names containing the hidden decimal type substring were
  renamed (`clamp_decimal`, `json_number_decimal`, `abs_diff_i64`).
  docs/LIBRARIES.md Functions lists regenerated for all 261 modules. New
  library_features_test.go (TestCLIv12LibraryFeatures, 27 libraries across all
  10 batches) and TestLibraryArchitectureScale (>= 3,500 public functions and
  >= 9 per library; docs-catalog test rejects duplicates). Fixture 228 -> 254
  assertions (26 new v12 checks). Version 12.0.0, C header v12.0, UA
  Strix/12.0, all 27 .c goldens v12.0; docs v12.0. Fidelity 100-round pass:
  611,400 checks, 0 failures (4m29.469s); polish 100-round pass: 41,200 checks,
  0 failures (11.985s). AuditV12 fixes: math.isqrt and math.comb overflow,
  cs_collections.next_capacity/capacity_for_load i64 bounds, cs_linq
  count_multiples_range O(1) arithmetic, platform.compiler 12.0.0, GUIDE
  wording; regression checks added. Reports rerun after the fixes.


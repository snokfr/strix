# Changelog

All notable changes to Strix are listed here. The newest version is at the top.
Strix uses `MAJOR.MINOR.PATCH`: a new major version can add a keyword, a minor
version adds features, and a patch version fixes bugs.

## v15.0.0 (2026-12-26)

v15.0 is a language release. It adds **3 syntax additions** without changing the
library catalog (261 libraries, 3,563 public functions) or adding compiler
built-ins. Version `15.0.0`; C header `Strix v15.0`; usage says v15.0; WinHTTP
user agent says `Strix/15.0`. Old syntax, examples, tests, and docs keep
working.

**Syntax**

- Text indexing `text[i]`: gives the character at position `i` as one-character
  `str`, using the same rules as `char_at`: a negative or out-of-range index
  gives `""`. Indices must be `i32` (E0326). It works on any `str` value,
  including literals, variables, calls, and `{...}` results. Positions count
  bytes, like `char_at` and `substr`, so non-ASCII text can split a character.
  Text is read-only: `text[0] = "x"` gives E0306.
- Text slices `text[start:end]`: gives the text from `start` up to `end` (`end`
  not included). Either side may be empty (`text[:3]`, `text[2:]`, `text[:]`).
  Positions must be `i32`; a negative position counts as 0, an end past the text
  stops at the end, and `end <= start` gives `""`. Slices are read-only
  (assigning gives E0304); a step (`text[1:5:2]`) is not supported (E0213).
  Slicing a non-`str` value gives E0325. A new `slice` C helper group
  (`strix_slice`) handles clamping with explicit `has_start`/`has_end` flags.
- Conditional value `a if cond else b`: Python-style expression with the lowest
  precedence (below `||`), right-associative (`a if c else b if d else e` is
  `a if c else (b if d else e)`). The condition must be `bool` (E0320); both
  branches must have the same type (E0347), with one whole-number literal
  adapting to `i64` like elsewhere. Only the chosen side is evaluated. It
  lowers to a parenthesized C ternary. A missing `else` gives E0259.
- Implementation: new AST nodes `SliceExpr` and `CondExpr` with checker, type
  inference, codegen, and `usedNames` support; `parser/expr.go` `parsePostfix`
  handles slices and `parseCond` handles conditional values below binary
  operators.

**Tests, fixture, goldens, and reports**

- New `language_v15_test.go` (`TestCLIv15TextIndexSlice`, `TestCLIv15CondExpr`,
  `TestCLIv15Errors`): exact-output CLI programs plus error checks for E0320,
  E0347, E0259, E0306, E0326, E0325, E0213, and E0304.
- `tools/fidelity/fixture.st` gains 10 v15 assertions (284 per round); fixture
  scope text in `tools/fidelity/main.go` lists v15 syntax.
- `tools/polish/main.go` version markers move to v15.0.0/v15.0 and report text
  names text indexing, slices, and conditional values; 442 checks per round
  after adding the talking game example.
- All 27 existing `.c` goldens regenerated for the v15.0 header. Golden case
  count stays 41 (30 clean, 11 error files).
- Reports regenerated after the release: fidelity 100 rounds, 261 libraries,
  **611,400 checks**, 0 failures (4m2.398s, 284 fixture assertions); polish
  100 rounds, **44,200 checks**, 0 failures (21.478s). Reports live in
  [docs/FIDELITY.md](docs/FIDELITY.md) and [docs/POLISH.md](docs/POLISH.md).
- Follow-up example: `examples/talk_game.st` is an endless interactive talking
  game with Pip the lighthouse sprite. It loops until `quit`, `bye`, `exit`,
  a blank line, or end of input, and supports `help`, `stats`, `mood`, `about`,
  `riddle`, `joke`, `fact`, `story`, `sing`, `secret`, `echo`, `reverse`,
  `spell`, `count`, and free conversation. `talk_game_test.go`
  (`TestCLITalkGame`) builds it, runs a scripted conversation, and checks the
  outputs and clean exits. Polish now covers 21 examples (442 checks per
  round).

**Docs**

- README, GUIDE (v15.0 intro, conditional values section 4.1, text indexing and
  slices in sections 6 and 13, E0347/E0259 notes, limitations, tests),
  COMPILING, LIBRARIES (v15.0 syntax note), CHANGELOG, and AGENT updated to
  v15.0.

## v14.0.0 (2026-12-26)

v14.0 is a language release. It adds **3 syntax additions**, **8 new compiler
built-in functions**, and **2 bug fixes from v13.0**, without changing the
library catalog (261 libraries, 3,563 public functions). Version `14.0.0`; C
header `Strix v14.0`; usage says v14.0; WinHTTP user agent says `Strix/14.0`.
Old syntax, examples, tests, and docs keep working.

**Syntax**

- `not in`: `x not in items` is the same as `!(x in items)` and has the same
  precedence as `in`. It works for arrays, array literals, and text. A variable
  named `not` still works when it is not followed by `in`.
- `++` and `--` statements: `x++`, `++x`, `x--`, and `--x` add or subtract 1
  for whole-number variables, array items, and struct fields. They lower to
  `+= 1` / `-= 1`, reject constants and loop variables through the existing
  assignment checks, and are statements, not values. Decimal values use
  `+= 1.0`.
- Switch range cases: `case lo..hi` stops before `hi` and `case lo..=hi`
  includes `hi`, the same boundaries as `for` ranges. Ranges work for `i32` and
  `i64` switch values in brace and Python-style switches, can mix with comma
  values, and work with first-match order. A range on a non-whole-number switch
  gives new error E0346; a mismatched range end gives E0343.
- Bug fix: block comments before code on the same line no longer change the
  statement indentation. Lexer tokens carry a logical line-indent value (block
  comments and tabs count like whitespace) and the parser uses it for
  indentation checks, while diagnostics keep the real source column.
- Bug fix: `copy_path(src, src)` and `move_path(src, src)` no longer truncate
  or remove the file; they return `true` for an existing regular file and leave
  its bytes alone.

**Built-ins (8)**

- Math: `asinh(x)`, `acosh(x)`, `atanh(x)` (inverse hyperbolics), `dist(a, b)`
  (Euclidean length; C `hypot` without overflow), and `logn(x, base)` (log of
  `x` in base `base`).
- Text: `replace_once(text, old, new)` (change only the first match; an empty
  `old` gives a copy) and `cap_first(text)` (first letter capital, rest small).
- Numbers: `parse_long(text)` parses the leading 64-bit whole number as `i64`,
  with the same leading-space/sign/prefix rules and clamping as `parse_int`.
- Names were chosen to avoid existing library exports: libraries already export
  `math.hypot`, `cpp_cmath.log_base`, `cpp_charconv.parse_i64`,
  `cpp_string.replace_first` / `copy.replace_first`, and
  `cpp_string.capitalize` / `pydash.capitalize`, which stay working and are
  reachable through their modules.

**Tests, fixture, goldens, and reports**

- New `language_v14_test.go` tests `not in`, `++`/`--`, switch ranges (with
  E0346 and constant/loop/decimal error cases), and all 8 built-ins with
  exact-output runs and type-error checks.
- `tools/fidelity/fixture.st` gains 10 v14 assertions (274 per round); fixture
  scope text in `tools/fidelity/main.go` lists v14 syntax and built-ins.
- `tools/polish/main.go` guide built-in list adds the 8 new names (437 checks
  per round; 438 checks per round, 43,800 in the 100-round report), version markers move to v14.0.0/v14.0, and report text names the
  v14.0 built-ins.
- All 27 existing `.c` goldens regenerated for the v14.0 header. Golden case
  count stays 41 (30 clean, 11 error files).
- Reports regenerated after the release: fidelity 100 rounds, 261 libraries,
  **611,400 checks**, 0 failures (4m50.085s, 274 fixture assertions); polish
  100 rounds, **43,800 checks**, 0 failures (14.602s). Reports live in
  [docs/FIDELITY.md](docs/FIDELITY.md) and [docs/POLISH.md](docs/POLISH.md).

**Docs**

- README, GUIDE (v14.0 intro, `not in` section 15, `++`/`--` section 5, switch
  range cases section 14, built-in tables and examples, E0346), COMPILING,
  LIBRARIES (v14.0 built-ins and syntax note), CHANGELOG, and AGENT updated to
  v14.0. The stale guide limitations for block comments, `not in`, `++`/`--`,
  and switch range cases were removed.

## v13.0.0 (2026-12-26)

v13.0 is a language release. It adds **3 syntax additions** and **16 new
compiler built-in functions**, without changing the library catalog (261
libraries, 3,563 public functions). Version `13.0.0`; C header `Strix v13.0`;
usage says v13.0; WinHTTP user agent says `Strix/13.0`. Old syntax, examples,
tests, and docs keep working.

**Syntax**

- Block comments `/* ... */`. They may span lines, may sit between tokens, and
  do not nest. An unterminated block comment reports E0108.
- Digit separators: `_` is allowed between digits in decimal, hex, binary,
  octal, and decimal-point literals (`1_000_000`, `0xFF_FF`, `1_234.5_6`).
- Binary literals `0b1010` / `0B1010` and octal literals `0o17` / `0O17`.
  An invalid digit (for example `0b102`) reports E0103; a missing digit after
  `0x`, `0b`, or `0o` reports E0103 and does not cause a second parser error.

**Built-ins (16)**

- Decimal math: `trunc(x)`, `cbrt(x)`, `log1p(x)`, `expm1(x)` (one decimal),
  `fmod(a, b)`, `fmin(a, b)`, `fmax(a, b)`, `copysign(a, b)` (two decimals).
  All need decimal arguments written with a decimal point and return a
  decimal.
- Random: `random_float(lo, hi)` returns a seeded decimal in `[lo, hi)` from
  the same generator as `random`; `hi <= lo` returns `lo`. Not for security.
- Text: `last_index_of(text, part)` returns the last byte position of `part`
  in `text`, `-1` when missing, and `len(text)` for an empty `part`.
- Paths and files: `path_name(path)`, `path_folder(path)`,
  `path_extension(path)` follow the `pathlib` library rules (`basename`,
  `dirname`, `extension`; extension keeps its dot; hidden names have none).
  `dir_exists(path)` tests a folder; `copy_path(src, dst)` copies bytes and
  returns `bool`; `move_path(src, dst)` renames, or copies then removes `src`,
  and returns `bool`.
- All 16 names are in `check/check.go` (arity, type checks, `capBuiltins` for
  the fixed-argument path/file calls), `check/infer.go`, and
  `codegen/codegen.go` (reserved names, type inference, C calls and helper
  definitions). No new libraries or library exports.

**Tests, docs, and reports**

- New `language_features_test.go`: `TestCLIv13LanguageFeatures` builds and runs
  a program with block comments, separators, binary/octal literals, all 16
  built-ins, and real file copy/move checks with exact output;
  `TestV13BuiltinChecks` checks type/arity errors, bad literals, unterminated
  block comments, and untyped inference.
- `lexer/lexer_test.go` adds block comment, separator, base, indentation, and
  unterminated comment tests; new golden case `tests/cases/num_bases.st` +
  `.out` and two error goldens `block_comment_err` (E0108) and
  `base_digits_err` (E0103) (41 golden cases, 27 `.c` goldens).
- Follow-up fix: a block comment before code on the same line no longer changes
  the statement indentation. Lexer tokens now carry a logical line-indent value
  (block comments count as whitespace) and the parser uses it for top-level and
  indented-body checks, while diagnostics keep the real source column. Leading
  `/* ... */` comments now work at top level and inside indented bodies; tab
  diagnostics and all existing goldens stay unchanged. Regression checks added
  to `TestCLIv13LanguageFeatures` and `TestLexBlockCommentIndent`.
- Follow-up fix: `copy_path(src, src)` and `move_path(src, src)` no longer
  truncate the file or remove it; they return `true` for an existing regular
  file and leave its bytes alone. `random_float(lo, hi)` edge cases (`hi <= lo`)
  are covered by tests too. Regression checks added to
  `TestCLIv13LanguageFeatures`.
- Fidelity fixture grows from 254 to **264 assertions** (10 new v13 checks).
  Fidelity 100-round report: 100 rounds, 261 libraries, **611,400 checks**, 0
  failures (4m31.394s, 264 fixture assertions per round). Polish 100-round
  report: 100 rounds, **42,900 checks**, 0 failures (13.076s). Reports live in
  [docs/FIDELITY.md](docs/FIDELITY.md) and [docs/POLISH.md](docs/POLISH.md).
- README, GUIDE (v13.0 intro, number forms, built-in tables, path/file section,
  comments, limits), COMPILING, LIBRARIES, CHANGELOG, and AGENT updated to
  v13.0; all 27 existing `.c` goldens regenerated for the v13.0 header.

## v12.0.0 (2026-12-26)

v12.0 is a library expansion release. Ten parallel subagents added **1,740 new
public functions** across all **261** bundled libraries without changing the
catalog (201 Python-inspired, 30 C++-inspired, 30 C#-inspired). Public exports
grow from 1,823 to **3,563**; every library gained at least 5 new functions,
and every library now has at least 9 public functions. There are no new
libraries, no new syntax, and no new generated built-ins. Version `12.0.0`; C
header `Strix v12.0`; usage says v12.0; WinHTTP user agent says `Strix/12.0`.
Old syntax, examples, tests, and docs keep working.

**Expanded libraries (all 261, +1,740 functions)**

- Python-inspired (201): math and number theory (`factorial`, `comb`, `perm`,
  `fib`, `clamp`, `is_prime`, `sum_digits`, `digital_root`), regex and text
  (`digits_only`, `normalize_spaces`, `count_word`, `find_all_numbers`), CSV
  (`field_index`, `row_sum_numeric`, `last_row`), JSON (`is_object`, `has_key`,
  `minify`, `array_string`), dates and calendars (`datetime.add_months`,
  `calendar.quarter`, `pendulum.weekday_of`, `calendar.days_remaining`),
  statistics (`z_score`, `coefficient_of_variation`, `sum_values`), network
  (`ipaddress.network_address`, `urllib.query_keys`, `validators.is_ipv4`),
  fractions, colors, Roman numerals, encoding, tables, generated data, and
  more.
- C++-inspired (30): algorithm and comparison helpers (`cpp_algorithm.min3`,
  `max3`, `clamp_decimal`, `cpp_compare.median3_i32`),
  strings (`cpp_string.is_palindrome`, `strip_prefix`, `replace_first`),
  tuples, optional values, chronology, numeric/iterator helpers, formatting,
  limits, iomanip, utility, complex, valarray, variant, bitset, locale, and
  streams.
- C#-inspired (30): LINQ and math (`cs_linq.sum_multiples`, `product_to`,
  `cs_math.gcd_i32`, `round_to`, `floor_div`), strings and collections
  (`cs_string.extract_digits`, `cs_collections.load_factor_percent`), chars,
  URIs, JSON, time spans, money/decimal formatting, encodings, bitsets, arrays,
  regex, progress, and more.
- Limits stay scalar: list-style input uses comma-separated text, large
  algorithms are bounded, and public signatures take and return scalar values
  only. Every entry in [docs/LIBRARIES.md](docs/LIBRARIES.md) lists its exact
  public functions; `TestLibraryDocsMatchExports` checks all 261 entries and
  rejects duplicate names.

**Fixes found during the expansion**

- `pathvalidate.strip_extension` now strips extensions from bare names and
  hidden files; `cs_guid.is_empty_guid` accepts compact all-zero GUIDs;
  `pathlib.is_root("C:/")` is true; `anytree.rename_node("/", name)` keeps a
  rooted path. Three new public names that contained the hidden decimal type
  text were renamed to `clamp_decimal`, `json_number_decimal`, and
  `abs_diff_i64` so user docs stay clean.
- Audit fixes: `math.isqrt` no longer overflows near `2147483647`; `math.comb`
  computes exact `i64` values up to the signed 64-bit limit (for example
  `comb(62, 31)` and `comb(66, 33)`) and returns `-1` on overflow;
  `cs_collections.next_capacity` and `capacity_for_load` use `i64` math and
  return `-1` when the capacity does not fit in `i32`; `cs_linq.count_multiples_range`
  uses O(1) arithmetic and returns `-1` when the count does not fit;
  `platform.compiler()` reports `strixc 12.0.0`; GUIDE wording fixed.
  Regression checks added to `TestCLIv12LibraryFeatures`.

**Tests, docs, and reports**

- New `library_features_test.go` (`TestCLIv12LibraryFeatures`) builds and runs
  a program that samples new functions from 27 libraries across all 10 batches
  with exact output checks. New `TestLibraryArchitectureScale` in
  `tests/modules_test.go` enforces at least 9 public functions per library and
  at least 3,500 public functions in total (1,740 over the v11 baseline).
- Fixture grows from 228 to **254 assertions** (26 new v12 checks covering
  regex, colors, CSV, fuzzy matching, collections, validators, algorithm
  helpers, encoding, dates, IP addresses, JSON, math, fractions, Roman
  numerals, money, bit sets, and table sizing).
- `docs/LIBRARIES.md` Functions lists regenerated for all 261 modules; README,
  GUIDE (v12.0 intro, section 22 limits, section 23 expansion and example),
  COMPILING, LIBRARIES, CHANGELOG, and AGENT updated to v12.0; all 27 existing
  `.c` goldens regenerated for the v12.0 header.
- Checks: gofmt, go vet, full Go test suite, warning-free builds of all 20
  examples, and the user-doc hidden-type grep pass.
- Fidelity 100-round report: 100 rounds, 261 libraries, **611,400 checks**,
  0 failures (4m29.469s, 254 fixture assertions per round). Polish 100-round
  report: 100 rounds, **41,200 checks**, 0 failures (11.985s). Reports live in
  [docs/FIDELITY.md](docs/FIDELITY.md) and [docs/POLISH.md](docs/POLISH.md).

## v11.0.0 (2026-12-26)

v11.0 is a compiler-and-library release. It adds **11 built-in functions** and
deepens **16 existing libraries** into fuller working architectures, without
changing the 261-library catalog (201 Python-inspired, 30 C++-inspired, 30
C#-inspired). Version `11.0.0`; C header `Strix v11.0`; usage says v11.0;
WinHTTP user agent says `Strix/11.0`. Old syntax, examples, tests, and docs
keep working.

**New built-ins**

- Math: `atan(x)`, `asin(x)`, `acos(x)`, `sinh(x)`, `cosh(x)`, `tanh(x)`,
  `degrees(x)`, `radians(x)`, and two-argument `atan2(y, x)`. They take
  decimal numbers and give back decimal numbers, like the existing trig
  calls; `atan2` checks two decimal arguments.
- Text: `trim_start(s)` and `trim_end(s)` remove spaces, tabs, and new lines
  from the left or right end only. `trim` stays unchanged.
- They are registered in `check/check.go`, typed in `check/infer.go`, and
  emitted in `codegen/codegen.go` (reserved names, helpers `trim_start`/
  `trim_end`, type inference and C calls). No new syntax or keyword.

**Library architectures (16 modules, same 261 catalog)**

- `hashlib` (9 functions): real pure-Strix **SHA-256**, **SHA-1**, and **MD5**
  hex digests (`sha256_hex`, `sha1_hex`, `md5_hex`) for any text, including
  multi-block messages and high bytes, plus the existing CRC-32, Adler-32,
  FNV-1a, djb2, and sdbm checksums.
- `hmac` (7 functions): real **HMAC-SHA256** (`hmac_sha256_hex`) and
  `verify_sha256` (case-insensitive, ignores spaces in the hex tag), built on
  `hashlib`; legacy `sign`, `verify`, `digest_hex`, `derive_key`, and
  `xor_tag` stay.
- `cs_crypto` (8 functions): adds `sha256_hex`, `sha1_hex`, `md5_hex`, and
  `hmac_sha256_hex` wrappers over `hashlib`/`hmac`; the old djb2, FNV-1a,
  XOR, and Caesar teaching helpers stay.
- `cmath` (22): add/sub/div real-imag pairs, conjugate, `arg` (atan2), exp,
  log, principal sqrt, and pow helpers next to the old polar and multiply
  calls.
- `statistics` (18): comma-list statistics `value_count`, `mean`, `fmean`,
  `geometric_mean`, `harmonic_mean`, `median`, `mode`, sample `variance` and
  `stdev`, population `pvariance` and `pstdev`, `range_span`, and linearly
  interpolated `quantile`, plus the old `*3` helpers.
- `random` (12): seeded `randfloat`, `randrange(seed, start, stop, stride)`,
  `coin_flip`, `choice`, `weighted_index`, `gauss` (Box-Muller), and
  `shuffle_order` next to the old LCG calls; every call stays stateless and
  repeatable.
- `json` (12): `escape_string` now writes control bytes as `\u00XX` and
  escapes backspace/form feed; `unescape_string` decodes escapes and UTF-8
  `\uXXXX` codes; `extract_string` now unescapes; new `extract_value`,
  `extract_float`, `extract_bool`, `array_length`, and `array_item`.
- `pathlib` (13): `with_suffix`, `as_posix`, `is_hidden`, `part_count`, and
  `change_folder` next to the old path text helpers.
- `glob` (8): real folder calls `match_folder`, `count_folder`, and
  `first_folder` through `read_dir` and `fnmatch`, non-recursive.
- `shutil` (10): real file calls `copy_file`, `copy_if_exists`, `move_file`,
  `touch_file`, and `file_bytes` for text files, plus the old name and size
  text helpers.
- `pyfiglet` (6): built-in 4x5 ASCII block font (`banner`, `banner_with`) for
  A-Z, 0-9, space, and common punctuation; old framed banners stay.
- `tqdm` (10): `elapsed_text`, `eta_text`, `rate_text_ms`, `format_progress`,
  and `format_progress_label` next to the old bar helpers.
- `rich` (10): `rule`, `render_panel`, `render_table`, `render_tree`, and
  `bullet_list` next to the old helpers (text only, no printing).
- `prettytable` (7): `align_cell` and a general `render` for CSV rows.
- `terminaltables` (13): `markdown_table` and a general `render` with
  ascii/double/hash/markdown styles.
- `tabulate` (8): `align_text` and `format_table` with plain/pipe/grid styles.
- Limits: library calls still take and return scalars; list input uses
  comma-separated text (spaces trimmed and empty fields skipped where noted);
  SHA/HMAC are one-shot whole-string calls; glob is one folder only; shutil
  copies text files; tables use comma cells with no quoting; rich/tqdm are
  text only; pyfiglet uses its built-in font, not FIGlet `.flf` files.

**Tests, catalog architecture, and docs**

- New `library_architecture_test.go` (`TestCLIv11BuiltinsAndLibraries`) builds
  and runs a program that uses the new built-ins (including untyped helper
  functions), real digests/HMAC, and glob/shutil file operations, with exact
  output checks. `TestV11BuiltinChecks` covers wrong arity and argument types
  plus untyped inference for all 11 built-ins.
- New `TestLibraryDocsMatchExports` in `tests/modules_test.go` enforces that
  every one of the 261 `docs/LIBRARIES.md` entries lists exactly the public
  (non-underscore) functions exported by its library file, and rejects
  duplicate function names in an entry.
- Fixture grows from 184 to **228 assertions** (44 new v11 checks: built-ins,
  SHA-256/SHA-1/MD5 multi-block and high-byte vectors, HMAC vectors, cmath,
  statistics, random, json, pathlib, pyfiglet, rich, prettytable,
  terminaltables, tabulate, tqdm).
- Catalog descriptions and function lists updated for all 16 upgraded
  libraries; README, GUIDE (v11.0 intro, section 13 built-ins, section 22
  limits, section 23 library rules and example), COMPILING, LIBRARIES, and
  CHANGELOG updated to v11.0; all 27 existing `.c` goldens are regenerated
  for the v11.0 header.
- AuditV11 fixes: a full i32 range in `random.randrange` uses a 64-bit draw
  instead of wrapping `count - 1`; `cmath` zero base to zero power gives
  `1 + 0i`; `hmac.verify_sha256` ignores all spaces in the hex tag;
  `json.array_item` rejects malformed arrays; `rich.render_panel` drops a
  trailing newline; stale directory-map versions were updated.
- Checks: gofmt, go vet, full Go test suite, warning-free builds of all 20
  examples, and the user-doc hidden-type grep pass.
- The 100-round fidelity pass reports 100 rounds, 261 libraries, **428,400
  checks**, 0 failures (4m1.376s), with 228 fixture assertions per round. The
  100-round polish pass reports **41,100 checks**, 0 failures (8.637s). Reports:
  [docs/FIDELITY.md](docs/FIDELITY.md) and [docs/POLISH.md](docs/POLISH.md).

## v10.0.0 (2026-12-26)

v10.0 is a library release. It adds **`logging`**, a major Python
standard-library module that was missing from the catalog, as a full stateless
logging toolkit. The catalog now has **261 libraries**: 201 Python-inspired, 30
C++-inspired, and 30 C#-inspired. There is no new syntax or keyword. Version
`10.0.0`; C header `Strix v10.0`; usage says v10.0; WinHTTP user agent says
`Strix/10.0`.

**`logging` (new library, `use logging`)**

- Levels: `NOTSET` 0, `DEBUG` 10, `INFO` 20, `WARNING` 30, `ERROR` 40, and
  `CRITICAL` 50, with the alias names `WARN` and `FATAL`. Calls: `notset_level`,
  `debug_level`, `info_level`, `warning_level`, `error_level`, `critical_level`,
  `level_number`, `level_number_or`, `level_name`, `is_valid_level`,
  `level_values`.
- Thresholds and filters: `is_enabled`, `is_enabled_name`, `emit_if`,
  `emit_named_if`, `filter_record`.
- UTC time text: `format_time` (`YYYY-MM-DD HH:MM:SS`), `format_asctime`
  (`YYYY-MM-DD HH:MM:SS,mmm`), `now_text`, and `now_seconds_text`.
- Record formatting: Python-style templates with `asctime`, `created`,
  `msecs`, `levelname`, `levelno`, `name`, `message`, `funcName`, and `lineno`
  (`basic_format`, `default_format`, `format_record`, `format_record_named`);
  `%s`, `%r`, `%d`, `%i`, `%f`, and `%%` through `format_message` and
  `format_values`; compact escaped JSON lines through `format_json`. `created`
  handles negative times correctly (for example `-0.001` for -1 ms); `%r`
  escapes control bytes as `\xHH`, and JSON escapes control bytes below 32 as
  `\u00XX`.
- Call conventions and limits: `format_message` fills only the first `%`
  placeholder; `format_values` uses `|`-separated values (a value cannot
  contain `|`, missing values become empty, extra values are ignored); width
  and precision flags are not supported; `format_record_named` uses `NOTSET`
  for an unknown level name; `rotate_file` returns `false` for `backups < 1`,
  while `log_rotating` turns rotation off for `max_bytes <= 0` or
  `backups <= 0`. GUIDE section 23 and LIBRARIES.md list all call rules.
- Logger calls: `format_basic`, `log_line`, `debug`, `info`, `warning`, `warn`,
  `error`, `critical`, and `fatal`.
- Handlers: stream text (`stream_simple`, `stream_named`, `stream_record`,
  `stream_json`); file output (`append_line`, `log_file`, `log_file_named`,
  `log_now`, `log_at`); and size-based rotating files (`rotate_file`,
  `log_rotating`, `log_rotating_simple`, keeping `.1` to `.N` backups).
- The library is stateless: pass the threshold, template, path, and time to
  each call. There is no global logger registry. File handlers use the v8.0
  file built-ins, and timestamps use UTC. Like v9.0, it was compiled and run
  on Windows only.
- Tests: new `logging_test.go` builds and runs a program that uses every
  public logging function. It checks levels, templates, `%`-formatting, negative
  times, control-character escaping, JSON, filters, stream text, file output,
  and rotation (64 output lines, including `format_values` edge cases).
- Checks: gofmt, go vet, the full Go test suite (including
  `TestCLILoggingLibrary`), warning-free builds of all 20 examples, and the
  user-doc hidden-type grep all pass.
- Fixture: 20 new logging assertions; the runtime fixture grows from 164 to
  184 assertions.
- Catalog and docs: `docs/LIBRARIES.md` adds the `logging` entry and now lists
  261 libraries (201 Python-inspired); README, GUIDE (v10.0 intro, section 22
  limits, section 23 libraries), COMPILING, and CHANGELOG updated to v10.0;
  all 27 existing `.c` goldens are regenerated for the v10.0 header.
- The 100-round fidelity pass reports 100 rounds, 261 libraries, 414,900
  checks, 0 failures (5m22.466s), with 184 fixture assertions per round. The
  100-round polish pass reports 39,900 checks, 0 failures (20.303s). Reports:
  [docs/FIDELITY.md](docs/FIDELITY.md) and [docs/POLISH.md](docs/POLISH.md).

## v9.0.0 (2026-12-25)

v9.0 is a toolkit release for real programs. It adds time and random calls,
more text and array tools, folder and path calls, and URL text calls. There is
no new syntax or keyword, and the 260 bundled libraries are unchanged. Old
programs keep working, with one rule to know: the new names are reserved for
built-ins, so a user function named `count`, `sum`, `sort`, `random`, `replace`,
or any other new built-in gets the usual built-in-name error. Variables with
those names still work. The new names were chosen so no bundled library export
is affected.

**Time and random numbers**

- `time_now() -> i64` gives Unix time in seconds; `time_ms() -> i64` gives Unix
  time in milliseconds; `sleep_ms(ms: i32)` waits for `ms` milliseconds (0 or
  less returns at once).
- `random_seed(seed: i32)` sets the generator state; `random() -> i32` gives a
  number from 0 to 2147483647; `random_int(lo: i32, hi: i32) -> i32` gives a
  number from `lo` to `hi`, including both ends (`lo` when `lo >= hi`). The
  generator is xorshift64*: repeatable with a seed, seedable from the clock by
  default, and not secure for passwords or keys.

**Text and arrays**

- `replace(text, old, new) -> str` replaces all non-overlapping `old` pieces
  (empty `old` gives a copy); `count(text, part) -> i32` counts non-overlapping
  pieces (empty `part` gives 0); `split_get(text, sep, index) -> str` gives a
  0-based piece or `""`; `split_count(text, sep) -> i32` counts pieces (empty
  `sep` gives 1).
- `pad_start(text, width, fill) -> str` and `pad_end(...)` pad to `width`
  bytes with repeating `fill` (empty `fill` or already wide enough returns a
  copy).
- `join_text(items: [str], sep) -> str` joins text items; `sum(items)` adds an array
  of whole or decimal numbers and keeps the item type; `sort(items)` sorts a
  local array in place (whole numbers, decimal numbers, or `str`) and returns
  nothing. Arrays still cannot be passed to or returned from user functions.

**Folders, paths, and URLs**

- `read_dir(path) -> str` gives sorted names joined by newlines (no `.` or
  `..`; `""` when missing or empty); `file_size(path) -> i64` gives bytes for a
  regular file and `-1` for a missing path or folder; `current_dir() -> str`
  gives the working folder; `path_join(folder, name) -> str` joins with `/`
  without doubling a slash; `remove_dir(path) -> bool` removes an empty folder.
- `url_escape(text) -> str` percent-encodes bytes outside letters, digits,
  `-`, `_`, `.`, `~` (space becomes `%20`); `url_unescape(text) -> str` decodes
  `%XX` and turns `+` into a space.

**Compiler, tests, examples, and docs**

- Version `9.0.0`; C header `Strix v9.0`; usage says v9.0; WinHTTP user agent
  says `Strix/9.0`. New helper groups (`time`, `random`, `strings2`, `url`,
  `arrays`, `dirs`) are emitted only when used and marked unused-safe. New
  headers are added only when needed. All existing helpers and old programs are
  unchanged in behavior.
- New `toolkit_test.go`: builds and runs a program that checks every v9.0
  built-in (text, padding, join/sum/sort on i32/i64/decimal/str, URL, folders,
  paths, file size, seeded random repeat, random range, time, sleep), checks 19
  type-error cases, and checks inference of new built-ins.
- 20 examples now: new `examples/data_tools.st`; the polish pass checks all 20.
  All 27 existing golden C files are regenerated for the v9.0 header.
- The fidelity fixture grows to 164 assertions. The 100-round fidelity pass
  result for v9.0: 260 libraries, 407,800 checks, 0 failures (~4 min). The
  100-round polish pass result: 39,700 checks, 0 failures (about 6–8 s). Reports
  are regenerated in [docs/FIDELITY.md](docs/FIDELITY.md) and
  [docs/POLISH.md](docs/POLISH.md).
- Docs: README, GUIDE (new section 21; old sections 21 and 22 are now 22 and
  23), COMPILING, LIBRARIES, and CHANGELOG updated to v9.0. Limits kept in
  view: v9.0 was compiled and run on Windows only (the C code for other systems
  exists but was not tested), the random generator is not secure, there is no
  date formatting or recursive folder walk, strings are still not freed, arrays
  still cannot be passed or returned, and there are still no dynamic lists or
  maps.

## v8.0.0 (2026-12-25)

v8.0 is a capabilities release for practical programs. It adds files,
command-line arguments, environment variables, internet calls, and a small
window kit. Existing Strix programs keep working; there is no new syntax or
keyword, and the 260 bundled libraries are unchanged.

**Files, arguments, and environment**

- New built-ins: `arg_count() -> i32` and `arg_at(i) -> str` read the program's
  arguments (0-based, without the program name; `""` out of range).
  `env(name) -> str` reads an environment variable (`""` when missing).
- File built-ins: `read_file(path) -> str` (whole file text; `""` when missing
  or empty), `write_file(path, text) -> bool`,
  `append_file(path, text) -> bool`, `file_exists(path) -> bool` (files, not
  folders), `remove_file(path) -> bool`, and `make_dir(path) -> bool`.
  Files are read and written as bytes. String memory is still not freed.

**Internet calls (Windows)**

- New built-ins: `http_get(url) -> str`, `http_post(url, body, content_type) -> str`,
  `http_status() -> i32`, and `http_error() -> str`. They use WinHTTP for
  `http://` and `https://` URLs, with timeouts (5s connect/send, 10s receive,
  20s total) and response bodies of any size. `http_status()` is `0` when the
  request failed; a 404 or other error status still returns its body.
- On other systems these four calls are stubs: requests return `""`, status is
  `0`, and `http_error()` explains that HTTP needs Windows.
- Read `http_status()` or `http_error()` in a separate statement after the
  request. Strix keeps C's right-to-left order for values inside one `print`.

**Window kit (Windows)**

- New built-ins: `gui_open(title, width, height) -> bool`,
  `gui_label(x, y, text) -> i32`, `gui_button(x, y, w, h, text) -> i32`,
  `gui_entry(x, y, w, initial_text) -> i32`, `gui_set_text(id, text) -> bool`,
  `gui_text(id) -> str`, `gui_wait() -> i32`, and `gui_close()`.
  Widget calls return an id (100 or more). `gui_wait()` blocks and returns the
  clicked button's id, `0` when the window is closed, or `-1` when no window is
  open. A console window stays open next to the window; there is no `-mwindows`
  flag.
- On other systems the window calls are stubs (`gui_open` gives `false`,
  `gui_wait()` gives `-1`). The compiler checks and the safe fallback calls
  were run-tested, but window clicks and typing were not visually tested yet.

**Compiler, build, tests, and docs**

- On Windows, gcc now links `-lm -lwinhttp -luser32 -lgdi32`; other systems
  still link only `-lm`. Generated `main` is now
  `int main(int argc, char **argv)` with `strix_args_init(argc, argv);`, and a
  small argument helper is emitted in every C file.
- Helper functions for the new groups are marked
  `__attribute__((unused))`, so unused helpers do not cause gcc warnings.
- 19 examples now: new `examples/files.st`, `examples/web.st`, and
  `examples/gui.st`. Golden C files are regenerated for the v8.0 header and
  `main` signature.
- New `capabilities_test.go` tests file/argument/environment calls, real HTTP
  GET and POST (with content type and query string), 404 and failure handling
  through a local Go test server, safe GUI fallbacks, warning-free compilation
  of every `gui_*` call, new built-in type errors, and type inference of the
  new built-ins.
- The fidelity tool now defaults to 100 rounds. Its runtime fixture also
  checks files, arguments, environment, local HTTP calls on Windows, and safe
  GUI fallbacks. See [docs/FIDELITY.md](docs/FIDELITY.md).
- New `tools/polish` quality tool: 100 rounds check gofmt, docs/version markers,
  hidden type-name absence, all 260 catalog entries, all 19 examples
  (type-check and C header), and guide coverage of every v8.0 built-in. Result:
  100 rounds, 37,100 checks, 0 failures; see [docs/POLISH.md](docs/POLISH.md).
- Audit fixes: `arg_at(2147483647)` could crash from a signed overflow (guard
  and regression test fixed); the GUI event loop no longer posts a stale quit
  message after a click or close (removed `PostQuitMessage`; next `gui_wait()`
  works); `file_exists` now uses `stat` and accepts regular files only, so
  folders give `false` on every system as documented; a check-table test keeps
  new built-in arity and type tables in step.
- Docs: README, GUIDE (new section 20), COMPILING, and LIBRARIES are updated
  for v8.0. Limitations kept in view: HTTP and the window kit are Windows-only
  in this release, window interaction is not visually verified, strings are
  never freed, arrays still cannot be passed or returned, and there are no
  dynamic lists or maps yet.

## v7.0.0 (2026-12-25)

v7.0 is a feature and performance release. Existing Strix programs keep
working. `exit` is a new built-in name.

**Performance: benchmarks and optimization**

- New `benchmarks/` folder with equivalent Strix, C, and Python programs
  (`fib`, `collatz`, `loop`, `primes`, `dot`) and
  `benchmarks/run_benchmarks.py`. Results: `benchmarks/results_before.json`
  (v3.0.0, gcc `-O2`) and `benchmarks/results_after.json` (v7.0.0, gcc `-O3`).
- Strix runs at C speed on the scalar benchmarks (fib, collatz, loop, primes):
  best times are within measurement noise of gcc `-O2` and `-O3`. For example,
  `loop` is about 34 ms for Strix and C, and about 2.57 s for CPython. In the
  after run the scalar benchmarks are about 14x to 61x faster than CPython
  (12x to 76x in the before run).
- Default gcc optimization changed from `-O2` to `-O3`. In a controlled run
  (same benchmark built at each level, 15 rounds each), on the array `dot`
  benchmark (`i64(a[i] * b[i])` in a loop), Strix best time went from
  19.59 ms with `--opt 2` to 16.13 ms with the new default `-O3` (1.21x by
  best time, 17% less time). With `--native` (`-march=native`) it was
  15.23 ms (1.29x by best time). On `loop`, `--native` went from 32.57 ms to
  19.36 ms (1.68x). Scalar benchmarks did not change (1.00x-1.01x). See
  [docs/BENCHMARKS.md](docs/BENCHMARKS.md).
- New `--opt <0-3>`, `--native`, and `--debug` build flags. `--opt` and
  `--debug` work with `strixc run` too.
- Library functions are now emitted as `static __attribute__((unused))` in C,
  so gcc can inline the ones a program calls and drop the rest without
  warnings.
- Known limit: `s += ...` in a long loop is still slow because Strix strings
  are immutable and never freed. 50,000 appends took about 1.48 s in Strix and
  about 0.08 s in Python. This is documented, not hidden.

**100 more libraries (260 total)**

- 100 new Python-inspired libraries in `lib/python/`, for 200 Python-inspired,
  30 C++-inspired, and 30 C#-inspired libraries: **260 bundled libraries**.
- New Python-inspired modules include `stringcase`, `inflection`, `isodate`,
  `dateparser`, `semver`, `sqlparse`, `jinja2`, `chevron`, `markupsafe`, `xml`,
  `xmltodict`, `webcolors`, `uritools`, `yarl`, `user_agents`, `mimetypes`,
  `imghdr`, `quopri`, `uu`, `filetype`, `pathvalidate`, `configparser`,
  `optparse`, `docopt`, `tomlkit`, `textdistance`, `rapidfuzz`, `fuzzywuzzy`,
  `soundex`, `radon`, `mistune`, `docutils`, `prettyprinter`, `tablib`,
  `terminaltables`, `colorhash`, `termcolor`, `progressbar`, `loguru`,
  `structlog`, `schema`, `cerberus`, `voluptuous`, `jsonschema`, `traitlets`,
  `attrs`, `pydash`, `boltons`, `deepdiff`, `box`, `anytree`, `pytrie`,
  `networkx`, `bidict`, `multidict`, `heapdict`, `frozendict`, `ordered_set`,
  `pyrsistent`, `bitstruct`, `construct`, `hashids`, `base58`, `base62`,
  `shortuuid`, `ulid`, `zlib`, `holidays`, `business_calendar`, `geopy`,
  `geographiclib`, `utm`, `h3`, `bitmath`, `quantities`, `statsmodels`,
  `pyfinance`, `empyrical`, `ta`, `finta`, `mibian`, `periodictable`, `chempy`,
  `mimesis`, `loremipsum`, `textblob`, `textstat`, `metaphone`, `jellyfish`,
  `pycountry`, `iso4217`, `babel`, `convertdate`, `croniter`, `parsedatetime`,
  `aniso8601`, `pytimeparse`, `humanfriendly`, `zxcvbn`, and `locale`.
- `docs/LIBRARIES.md` lists all 260 modules with origin, description, and
  functions, plus their limits. These are compact ports, not full copies.
  `zlib` gives checksums only (no deflate); `h3` uses a simplified grid index;
  `convertdate` does Gregorian dates and Julian day numbers only; `jinja2` and
  `chevron` substitute simple variables only; `geopy` and `geographiclib` use a
  spherical Earth model; `zxcvbn` is a strength heuristic, not security.

**Language and tools**

- New `exit(code)` built-in: stops the program at once with a whole-number
  exit code (`i32`). `exit(0)` means success. With `strixc run`, the program's
  code becomes the `strixc run` exit code. `exit` is reserved like every
  built-in name.
- New `strixc check <file.st>` command: runs the checks without calling gcc.
  Prints `ok <file>` and exits 0 on success; shows the normal errors and exits
  1 when the file has errors.
- New `tools/fidelity/` fidelity pass: `go run ./tools/fidelity -rounds 35`
  checks the catalog (200/30/30), every file's header and rules, imports every
  library alone through the real compiler in a new shuffled order each round,
  checks `docs/LIBRARIES.md` entries, checks generated symbols, and runs a
  runtime fixture with real expected results. The 35-round report is in
  [docs/FIDELITY.md](docs/FIDELITY.md).
- Tests: `TestLibraryCatalog` now expects 200 Python-inspired libraries;
  `strixc libs` CLI tests expect 260 total; new CLI tests cover `strixc check`,
  `--opt`, `--native`, and `--debug`. Golden C files now say `Strix v7.0`.
- Bug fixes and tests: `mimetypes.extension_of` failed for bare file names
  (`photo.JPG`, `notes.txt`) because a missing `/` was treated as a folder dot;
  fixed. The fidelity fixture grew from 46 to 106 runtime assertions (covering
  41 of the 100 new libraries), and new tests cover `exit(code)` (exit code 7,
  early stop, E0353/E0341) and `gccArgs` (`-O3`, `-O0 -g`, `-march=native`,
  flag order).
- Docs: README, GUIDE, COMPILING, and LIBRARIES updated to v7.0.0; new
  [docs/BENCHMARKS.md](docs/BENCHMARKS.md) and [docs/FIDELITY.md](docs/FIDELITY.md).
- `strixc --version` prints `strixc 7.0.0`; help says v7.0; generated C header
  says `// Generated by Strix v7.0`.

## v3.0.0 (2026-12-25)

v3.0 is a feature release. It does not claim a measured speedup; nothing was
benchmarked. To use the bundled libraries, keep the `lib/` folder next to
`strixc.exe` (or in the folder you run from, its parent, or under `STRIX_STD`).

**Libraries and modules**

- New keyword `use`, at the top level of a file:
  - `use math` loads a bundled library by name.
  - `use "helpers.st"` loads a library file. The module name is the file name
    without `.st`.
- Library functions are called with the module name in front:
  `math.gcd(48, 18)`, `cs_linq.sum_to(100)`, `helpers.double(5)`.
- Libraries can use other libraries (`use math` inside a library) and can call
  their own functions by plain name. Two libraries can have functions with
  the same name; each library has its own namespace.
- Library files hold only top-level `fn`, `use`, and `struct` declarations.
  Top-level statements are error E0505. A library function cannot be named
  like a built-in (E0508).
- Library errors: E0500 (library not found), E0501 (name not imported), E0502
  (library has no such function), E0504 (library cycle), E0505 (top-level
  statement in a library), E0506 (`use` not at the top level), E0507 (bad
  library path or file name), E0508 (built-in name in a library), E0509
  (library cannot be read).
- Errors inside a library show the library file, source line, and caret.
  Errors about a library call use the module name (`math.gcd`).
- Search order for `use name`: `lib` folders first (next to the compiled file,
  the current folder and its parent, `$STRIX_STD`, and the compiler folder,
  each with `lib`, `lib/python`, `lib/cpp`, `lib/cs`), then the plain folders
  for project libraries kept next to the code.
- New compiler stage (`loader/`) finds library files, loads them, renames
  their functions, and resolves `module.function(...)` calls before checking.

**160 bundled libraries**

- 100 Python-inspired libraries in `lib/python/` (plain names such as `math`,
  `json`, `base64`, `datetime`, `hashlib`, `numpy`, `pandas`, `requests`).
- 30 C++-inspired libraries in `lib/cpp/` (`cpp_algorithm`, `cpp_numeric`,
  `cpp_string`, `cpp_bitset`, `cpp_regex`, ...).
- 30 C#-inspired libraries in `lib/cs/` (`cs_math`, `cs_linq`, `cs_string`,
  `cs_convert`, `cs_json`, `cs_regex`, ...).
- The libraries are compact ports: each gives a small, useful subset of the
  original library in pure Strix, not a full copy. Hashing and cipher modules
  (`hashlib`, `hmac`, `secrets`, `cs_crypto`) are teaching subsets and are not
  safe for real security work.
- Python's `struct` port is named `pystruct` because `struct` is a keyword.

**New text built-ins**

- `char_at(s, i)` (one character as text, or `""` outside the text),
  `substr(s, start, count)` (clamped slice), `ord(s)` (code of the first byte,
  0 for `""`), `chr(n)` (one-character text for 1 to 255, else `""`),
  `parse_int(s)` (leading whole number, 0 if none, clamped to `i32`),
  `parse_float(s)` (leading decimal number, 0.0 if none; decimal syntax only,
  so `0x10`, `inf`, and `nan` give `0.0`).

**Compiler and codegen fixes**

- `!contains(a, b)` and `contains(a, b) == false` now work: the comparison is
  wrapped as one value.
- Comparisons used as operands of `==`/`!=`, such as `(3 < 5) != (5 < 3)`,
  and `"a" in "abc"` inside a comparison, compile correctly and without gcc
  `-Wparentheses` warnings.
- A parameter that is only assigned (`x = 1`) no longer causes an
  unused-parameter warning: watch-only parameters get `(void)x;` too.
- Two library files with the same base name (for example `a/shared.st` and
  `b/shared.st`) give one clear E0507 error instead of silently sharing a
  namespace.
- A plain call to an imported library function (`gcd(12, 8)` after
  `use math`) gives E0501 with the right spelling `math.gcd(12, 8)`.
- A duplicate struct in a library and the main file gives one E0404 error
  whose help names the other file, with no field-error cascade.
- Library functions no longer trigger unused-function or unused-parameter
  warnings under `-Wall -Wextra`: library functions are non-static and unused
  parameters get `(void)param;` in the generated C.
- Generated C header now says `// Generated by Strix v3.0`.

**Command line**

- `strixc libs` lists all bundled libraries grouped in three sections with
  counts and a total. `strixc libs python`, `strixc libs cpp`, and
  `strixc libs cs` show one group. An unknown group exits with code 2.
- `strixc --version` prints `strixc 3.0.0`; help text says v3.0.

**Docs, examples, tests**

- New [docs/LIBRARIES.md](docs/LIBRARIES.md): all 160 libraries with origin,
  description, and functions.
- README, [docs/GUIDE.md](docs/GUIDE.md) (new section 21 on libraries, new
  text tools in section 13, library error codes in section 18), and
  [docs/COMPILING.md](docs/COMPILING.md) (flags, library lookup, `strixc libs`,
  library error codes) updated to v3.0.0.
- New example `examples/modules.st` (16 examples total).
- New golden cases `modules` and `text_tools` (38 golden cases: 29 clean
  programs and 9 error files).
- New `tests/modules_test.go`: library catalog counts and headers, imports and
  compiles all 160 libraries warning-free, local library files, and library
  error messages. New `strixc libs` test in `main_test.go`.
- No breaking changes to existing programs. `use` is a new keyword, so a
  variable or function named `use` must be renamed.

## v1.1.2 (2026-12-25)

- Hid the decimal type name from README, GUIDE, COMPILING, examples, and error
  hints. Decimal numbers still work: write them as literals like `2.5`, and
  write the decimal point in math calls (`sqrt(16.0)`). Type notes in the docs
  use whole numbers only (`price: i32 = 10`). The built-in that reads a
  decimal number and explicit decimal casts are no longer taught in the docs.
  Error hints now say
  "decimal number" or "write a decimal number, like `2.5`".
- Version 1.1.2; two error goldens updated.

## v1.1.1 (2026-12-25)

- `fn` is the only function keyword. `def name(...):` is not Strix; it gives
  one error, E0250, with a hint to write `fn name(...)`, and the rest of the
  function still parses.
- `fn` covers both styles: Python style `fn fib(n):` with an indented, one-line,
  or `{ ... }` body, and classic `fn fib(n: i32) -> i32 { ... }`.
- A `fn` with no `-> type` now works out its return type from its `return`
  values. No value return means `void`.
- Test case `py_def` renamed to `py_fn`; new error case `errors_def`; version
  1.1.1.

## v1.1.0 (2026-12-25)

- Python-style functions (`fn name(params):` with an indented body) and type
  inference for untyped parameters (from calls) and return types (from return
  values), including recursive and mutually recursive functions.
- Indented suites for `if`/`elif`/`else`/`while`/`for`/`switch` and `fn`,
  one-line suites after `:`, and Python-style `switch value:` with indented
  `case ...:` arms.
- New keyword `elif`. Indentation errors E0107, E0255, E0256, E0257, E0258;
  inference errors E0355, E0357, E0358.
- Windows console colors: virtual terminal processing is turned on for a real
  console; a real-console test checks the colors cell by cell and both answers
  to the build-anyway question.
- Version 1.1.0; new example `python_style`; new cases `py_fn`, `infer`,
  `nested_if`, `errors_py`, `errors_tab`.

## v1.0.0 (2026-12-25)

- `strixc run <file.st>`: compile in a temp folder and run at once, passing
  input, output, and the exit code through.
- `--keep-c` saves the generated C next to the output as `<name>.c`.
- `switch value { case ... }` with no fallthrough and several values per case.
- `for i in a..b step n` (positive or negative step, decided at run time).
- `print(a, b, ...)` with one space between values; `{expr}` interpolation
  works in any string value.
- String comparisons, string built-ins (`upper`, `lower`, `trim`, `reverse`,
  `repeat`, `contains`, `starts_with`, `ends_with`, `index_of`), `in` for
  arrays and text, and bitwise operators.
- Version 1.0.0.

## v0.9.0 (2026-12-25)

- Python-style variables: `x = 1` declares and infers the type, `x = 2`
  reassigns, `x: i32 = 1` sets the type; `const` for constants.
- Types `i32`, `i64`, decimals, `bool`, `str`, fixed-size arrays `[T]`, and
  structs with named fields.
- Functions (`fn`), type inference, friendly errors that list every mistake in
  one run with file, line, column, source line, `^` marks, and `help:`.
- Version 0.9.0.

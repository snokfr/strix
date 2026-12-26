# Strix

Strix is a small, fast programming language with clean, Python-style syntax.
A Strix file ends with `.st`. The Strix compiler (`strixc`) turns it into C,
and calls `gcc` to make a normal program (`.exe` on Windows).

Current version: **v15.0.0** (`strixc --version` prints `strixc 15.0.0`).

v15.0 is a language release: text indexing `text[i]`, text slices
`text[start:end]` (either side may be empty, as in `text[:3]` or `text[2:]`),
and Python-style conditional values `a if cond else b`. It keeps all 261
libraries and all old syntax.

v14.0 is a language release: the `not in` operator, `++` and `--` statements,
range cases in `switch` (`case 1..5`, `case 1..=5`), and **8 new built-in
functions**: inverse hyperbolics (`asinh`, `acosh`, `atanh`), `dist(a, b)`,
`logn(x, base)`, 64-bit parsing (`parse_long`), `replace_once`, and
`cap_first`. It keeps all 261 libraries and all old syntax. Fixes from v13.0
(block-comment indentation, same-path copy and move) are included.

v13.0 is a language release: block comments (`/* ... */`), digit separators in
number literals (`1_000_000`), binary (`0b1010`) and octal (`0o17`) literals,
and **16 new built-in functions** for decimal math (`trunc`, `cbrt`, `log1p`,
`expm1`, `fmod`, `fmin`, `fmax`, `copysign`), seeded decimals (`random_float`),
text (`last_index_of`), and paths/files (`path_name`, `path_folder`,
`path_extension`, `dir_exists`, `copy_path`, `move_path`). It keeps all 261
libraries and all old syntax.

v12.0 expanded the standard library: every one of the 261 bundled
libraries gained new working functions, **1,740 new public functions** in total
(1,823 before, 3,563 now). New calls cover math and number theory, text and
regex helpers, CSV and JSON tools, dates and calendars, fractions, colors,
validators, seeded utilities, C++-style algorithms, C#-style collections, and
more. Every library entry in [docs/LIBRARIES.md](docs/LIBRARIES.md) lists its
exact function set, and `TestLibraryDocsMatchExports` checks it.

v11.0 deepened the standard library and the compiler: 11 new built-ins
(`atan`, `asin`, `acos`, `sinh`, `cosh`, `tanh`, `atan2`, `degrees`, `radians`,
`trim_start`, `trim_end`) and a major library architecture pass. `hashlib` now
gives real SHA-256, SHA-1, and MD5 digests; `hmac` gives real HMAC-SHA256 with
`verify_sha256`; `cs_crypto` wraps those digests; `cmath`, `statistics`,
`random`, `json`, `pathlib`, `glob`, `shutil`, `pyfiglet`, `rich`, `tqdm`,
`prettytable`, `terminaltables`, and `tabulate` grew from tiny helper sets into
fuller working modules. Every library entry's function list is checked against
its exports. It still comes with 261 bundled libraries (201 inspired by
Python). v10.0 added the `logging` library: a full stateless logging toolkit
with levels, filters, UTC time text, record templates, `%`-style formatting,
JSON lines, stream and file handlers, and size-based rotating files. Pass the
settings to each call; there is no global logger registry. v9.0 added
more built-ins for real programs: time and sleep, pseudo-random numbers, text
replace/count/split/pad helpers, `join_text`, `sum`, in-place `sort`, folder
listing, file size, current folder, path joining, folder removal, and URL
encoding/decoding. v8.0 added command-line arguments, environment variables,
file read/write, HTTP/HTTPS requests (Windows), and a small window kit
(Windows). v7.0 added 100 more libraries, the `exit(code)` built-in, the
`strixc check` command, and the build flags (`--opt`, `--native`, `--debug`).
Programs build with gcc `-O3` by default. Benchmarks against C and Python are
in [docs/BENCHMARKS.md](docs/BENCHMARKS.md): Strix runs at C speed on scalar
loops and about 14x to 61x faster than CPython on them in the v7 run (12x to 76x in the older run); the array benchmark is
about 1.2x faster (17% less time) than the old `-O2` build. Keep the `lib/` folder next to
`strixc.exe` (or in the folder you run from, its parent, or under `STRIX_STD`)
so the bundled libraries are found.

## Features

- **Libraries since v3.0:** write `use math` at the top of a file and call
  `math.gcd(48, 18)`. `strixc` comes with **261 ready-made libraries**: 201
  inspired by Python (100 new in v7.0, plus `logging` in v10.0), 30 by the C++
  standard library, and 30 by C# / .NET. Use `strixc libs` to list them. See
  [docs/LIBRARIES.md](docs/LIBRARIES.md). You can also load your own library
  file with `use "helpers.st"` and call `helpers.my_fn(...)`. Library code is
  checked with the same friendly errors; an error in a library points at the
  library file and line. Most libraries are compact ports, not full copies;
  `logging` (v10.0) is a full stateless logging toolkit. v11.0 upgraded 16
  libraries: real SHA-256/SHA-1/MD5 and HMAC-SHA256 digests, complex-number
  arithmetic, order statistics, seeded random choices, JSON unescape and typed
  extractors, path suffix helpers, folder globbing, real text-file copy and
  move, a block-font banner, and general table/progress text renderers. v12.0
  expanded all 261 libraries with 1,740 new public functions; every library
  now has at least 9 public functions.
- **Language additions since v15.0:** text indexing `text[i]` (one-character
  text; `""` when the position is outside the text), slices `text[start:end]`
  (`end` not included; either side may be empty), and conditional values
  `a if cond else b` (equivalent to a C ternary; the condition must be
  `bool`, both sides must have the same type, and only the chosen side is
  evaluated). Text indexing and slices are read-only; positions count bytes
  (like `char_at` and `substr`).
- **Language additions since v14.0:** `not in` (`x not in items` is
  `!(x in items)`), prefix and postfix `++` and `--` statements for whole
  numbers, range cases in `switch` (`case 1..5` stops before 5, `case 1..=5`
  includes 5; whole numbers only), and 8 new built-ins: `asinh`, `acosh`,
  `atanh`, `dist(a, b)`, `logn(x, base)`, `parse_long(text)`,
  `replace_once(text, old, new)`, and `cap_first(text)`.
- **Language additions since v13.0:** block comments with `/* ... */` (they do
  not nest), underscores between digits in number literals, binary `0b` and
  octal `0o` prefixes, and 16 new built-ins: decimal math (`trunc`, `cbrt`,
  `log1p`, `expm1`, `fmod`, `fmin`, `fmax`, `copysign`), `random_float(lo, hi)`,
  `last_index_of(text, part)`, and path/file calls (`path_name`, `path_folder`,
  `path_extension`, `dir_exists`, `copy_path`, `move_path`).
  `zxcvbn`, deterministic `secrets`, and the legacy checksum/cipher helpers are
  teaching tools, not security tools; the digests in `hashlib`, `hmac`, and
  `cs_crypto` are real one-shot SHA/HMAC values.
- **Python-style functions since v1.1:** `fn fib(n):` with an indented body
  and no type notes. Strix works out the parameter types from the calls and the
  return type from the `return` values. You can still write the types when you
  want, like `fn add(a: i32, b: i32) -> i32:`. The classic
  `fn fib(n: i32) -> i32 { ... }` style still works. There is one function
  keyword: `fn`. (`def` is not Strix; it gives a hint to write `fn`.)
- **Indented blocks and `elif` since v1.1:** `if` / `elif` / `else`, `while`,
  `for`, `switch`, and `fn` take `:` and an indented body, a one-line body
  (`if n < 0: return "negative"`), or the classic `{ ... }`. Both styles can be
  mixed in one program.
- **Variables without keywords:** `x = 5`, change it with `x += 1`. Types are
  picked from the value: whole numbers (`i32`, `i64`), decimal numbers like
  `2.5`, text (`str`), `true`/`false`, arrays, structs. Add a type note when you
  want: `price: i32 = 10`. Constants use `const`.
- **Functions and structs:** `fn` (with or without type notes), `return`,
  recursion, structs with named fields, nested structs.
- **Control flow:** `if` / `elif` / `else if` / `else`, `while`,
  `for i in 0..5`, `for i in 0..=5`, `for i in 0..10 step 2` (also a negative
  step), `for item in array`, `switch` with `case` and `else` (also in Python
  style), `break`, `continue`.
- **Operators:** `+ - * / %`, comparisons on numbers and text, `&& || !`,
  bitwise `& | ^ ~ << >>`, compound assignment `+= -= *= /= %= &= |= ^= <<= >>=`.
- **Strings:** `{expr}` inside any string (`msg = "Hello, {name}!"`), `+` join,
  `+=`, `== != < <= > >=`, `.len`, and built-ins `str(x)`, `len(x)`, `upper`,
  `lower`, `trim`, `reverse`, `repeat`, `contains`, `starts_with`, `ends_with`,
  `index_of`.
- **Text tools since v3.0:** `char_at(s, i)` (one character as text),
  `substr(s, start, count)`, `ord(s)` (character code), `chr(n)` (text for a
  code), `parse_int(s)` (whole number from text), and `parse_float(s)`
  (decimal number from text).
- **Arrays and search:** literals `[1, 2, 3]`, `.len`, indexing, `for item in
  array`, and `x in items` / `part in text`.
- **Built-in math (v11.0 adds the inverse, hyperbolic, and angle helpers):**
  `abs`, `min`, `max`, `sqrt`, `pow`, `floor`, `ceil`, `round`, `sin`, `cos`,
  `tan`, `atan`, `atan2`, `asin`, `acos`, `sinh`, `cosh`, `tanh`, `degrees`,
  `radians`, `log`, `log2`, `log10`, `exp`. Text adds `trim_start` and
  `trim_end`.
- **Keyboard input:** `read_line()`, `read_int()`.
- **Files, arguments, and environment (v8.0):** `arg_count()` and
  `arg_at(i)` read command-line arguments; `env(name)` reads an environment
  variable; `read_file(path)`, `write_file(path, text)`,
  `append_file(path, text)`, `file_exists(path)`, `remove_file(path)`, and
  `make_dir(path)` work with files and folders. `read_file` gives `""` when a
  file is missing. Strings made by these calls are not freed, like other
  Strix strings.
- **Internet calls (v8.0, Windows):** `http_get(url)` and
  `http_post(url, body, content_type)` return the response text over HTTP or
  HTTPS. `http_status()` gives the last status code (0 on failure) and
  `http_error()` gives the last error text. Read `http_status()` or
  `http_error()` in their own statements after the request, not inside the
  same `print`, because Strix keeps C's right-to-left argument order. On other
  systems these calls are stubs that return `""`.
- **Windows and buttons (v8.0, Windows):** `gui_open`, `gui_label`,
  `gui_button`, `gui_entry`, `gui_set_text`, `gui_text`, `gui_wait`, and
  `gui_close` make a small window app. `gui_wait()` blocks and returns the
  clicked button's id, `0` when the window is closed, or `-1` when no window is
  open. A console window stays open next to the window. The GUI is
  compile-tested and its safe fallback behavior is tested, but window clicks
  and typing were not visually tested yet. Other systems get stubs.
- **Time, random, text, arrays, folders, and URLs (v9.0):** `time_now()` and
  `time_ms()` give Unix time in seconds and milliseconds; `sleep_ms(ms)` waits;
  `random()`, `random_seed(seed)`, and `random_int(lo, hi)` make pseudo-random
  numbers. Text calls `replace`, `count`, `split_get`, `split_count`,
  `pad_start`, and `pad_end` work on strings. `join_text(items, sep)` joins an
  array of text; `sum(items)` adds an array of numbers; `sort(items)` sorts an
  array in place. Folder and path calls are `read_dir`, `file_size`,
  `current_dir`, `path_join`, and `remove_dir`. `url_escape` and `url_unescape`
  handle URL text. These names are reserved like other built-ins: user
  functions cannot reuse them, but variables with those names still work.
- **Logging library (v10.0):** `use logging` gives a full stateless logging
  toolkit: levels and thresholds, UTC timestamps, Python-style record
  templates, `%`-formatting, JSON lines, filters, stream text, file handlers,
  and size-based rotating log files. Pass the settings to each call; there is
  no global logger registry. `format_message` fills only the first `%`
  placeholder; `format_values` takes `|`-joined values (a value cannot contain
  `|`); width and precision flags are not supported. See
  [docs/LIBRARIES.md](docs/LIBRARIES.md) and section 23 of the guide for all
  call rules.
- **Early exit:** `exit(code)` stops the program at once with a whole-number
  exit code (`exit(0)` means success). `strixc run` returns that code.
- **`print`:** `print("x = {x}")`, `print(value)`, and `print(a, b, ...)` with
  one space between values.
- **All errors at once,** with the source line, `^` marks, and a `help:` note.
  Colors show in a real terminal (cmd, PowerShell, Windows Terminal). When
  only the types are wrong, `strixc` asks `Errors were found. Build anyway?
  [y/N]`; Enter means no.
- **Command line:** `strixc file.st`, `strixc run file.st`, `strixc check file.st`,
  `strixc libs`, `-o`, `--keep-c`, `--emit-c`, `--tokens`, `--opt <0-3>`,
  `--native`, `--debug`, `--version`, `--help`.
- **Performance:** generated C builds with gcc `-O3` by default (old v3.0
  used `-O2`), `--native` adds `-march=native`, and `--debug` makes a debug
  build. `strixc check` checks a file without running gcc. Benchmarks and
  before/after numbers are in [docs/BENCHMARKS.md](docs/BENCHMARKS.md).

## Quick start (Windows)

1. Build the compiler once. Double-click `build.cmd`, or in the project folder:

   ```bat
   build.cmd
   ```

   It prints `Built strixc.exe`. You need Go 1.27 or newer.

2. Write `hello.st`:

   ```strix
   fn greet(name):
       print("hello {name}")

   greet("world")
   for i in 0..3:
       print(i)
   ```

3. Compile and run it in one step:

   ```bat
   strixc run hello.st
   ```

   Or make an `.exe` you can keep:

   ```bat
   strixc hello.st
   hello
   ```

   You need `gcc` (MinGW-w64) on PATH for these steps. `strixc` runs gcc for
   you. In PowerShell, type `.\strixc.exe` and `.\hello.exe`.

4. Use a library. Write `lib_demo.st`:

   ```strix
   use math
   use base64
   use roman

   print(math.gcd(48, 18), math.isqrt(50))
   print(base64.encode("strix"))
   print(roman.to_roman(1994))
   ```

   Run `strixc run lib_demo.st`. It prints:

   ```text
   6 7
   c3RyaXg=
   MCMXCIV
   ```

   Run `strixc libs` to see all 261 libraries. To check a file without
   building it, run `strixc check hello.st`.

5. Run the tests:

   ```bat
   go test ./... -timeout 300s
   ```

## Try the infinite talking game

```bash
strixc run examples/talk_game.st
```

Talk to Pip, a lighthouse sprite who never runs out of replies. Type `help`
for commands, or `quit`, `bye`, or a blank line to leave. The game loops until
you say goodbye. `talk_game_test.go` checks a scripted conversation.

## Try the v15.0 additions

```strix
s = "Strix"
print(s[0], s[4], "[" + s[9] + "]", s[1:4], s[:3], s[2:])
n = 5
print(n if n > 3 else 0, 0 if n > 3 else 1)
fn sign(x: i32) -> str:
    return "pos" if x > 0 else ("neg" if x < 0 else "zero")
print(sign(2), sign(-1), sign(0))
print(1 if false else 2 if false else 3)
```

Run `strixc run v15_demo.st`. It prints `S x [] tri Str rix`, `5 0`,
`pos neg zero`, and `3`. Sections 4, 6, and 13 of the guide cover the new
syntax.

## Try the v14.0 additions

```strix
nums = [10, 20, 30]
print(5 not in nums, 20 not in nums, "cat" not in "the dog")
n = 1
n++
++n
print(n, dist(3.0, 4.0), logn(8.0, 2.0))
print(parse_long("5000000000"), replace_once("a-b-c", "-", "+"), cap_first("hELLO"))
switch n:
    case 2..=5:
        print("in range")
    else:
        print("other")
```

Run `strixc run v14_demo.st`. It prints `true false true`,
`3 5 3`, `5000000000 a+b-c Hello`, and `in range`. Sections 5, 13, 14, and
15 of the guide cover the new syntax and built-ins.

## Try the v13.0 additions

```strix
/* v13: block comments, digit separators, binary and octal literals */
a = 1_000_000 + 0b1010 + 0o17 + 0xFF_FF
print(a, 1_234.5_6)
print(trunc(-2.7), cbrt(27.0), fmod(7.0, 3.0), fmin(2.0, 5.0), fmax(2.0, 5.0), copysign(2.0, -1.0))
print(last_index_of("aXbXc", "X"), last_index_of("abc", "zzz"))
print(path_name("docs/GUIDE.md"), path_folder("docs/GUIDE.md"), path_extension("docs/GUIDE.md"))
print(dir_exists("docs"), dir_exists("nope"))
random_seed(3)
r = random_float(1.5, 2.5)
print(r >= 1.5 && r < 2.5)
w = write_file("v13_demo.txt", "hello")
c = copy_path("v13_demo.txt", "v13_copy.txt")
m = move_path("v13_copy.txt", "v13_moved.txt")
rd = read_file("v13_moved.txt")
print(w, c, m, rd, remove_file("v13_demo.txt"), remove_file("v13_moved.txt"))
```

Run `strixc run v13_demo.st`. It prints `1065560 1234.56`, `-2 3 1 2 5 -2`,
`3 -1`, `GUIDE.md docs .md`, `true false`, `true`, and
`true true true hello true true`. Section 13 and section 17 of the guide
cover the new built-ins, comments, and number forms.

## Try the v12.0 additions

```strix
use math
use re
use csv
use datetime
use cs_linq
print(math.factorial(5), math.comb(5, 2), math.is_prime(7))
print(re.digits_only("a1b22c"), re.normalize_spaces("  a   b  "))
print(csv.field_index("id,name,city", "city"), csv.row_sum_numeric("1,2.5,3"))
print(datetime.month_name(12), datetime.month_days(2024, 2), datetime.add_months("2024-01-31", 1))
print(cs_linq.sum_multiples(10, 3), cs_linq.product_to(5))
```

Run `strixc run v12_demo.st`. It prints `120 10 true`, `122 a b`, `2 6.5`,
`December 29 2024-02-29`, and `18 120`. Section 23 of the guide and
[docs/LIBRARIES.md](docs/LIBRARIES.md) describe the expanded libraries.

## Try the v11.0 additions

```strix
use hashlib
use hmac
use statistics
print(degrees(atan2(1.0, 1.0)))
print("[" + trim_start("  hi  ") + "]", "[" + trim_end("  hi  ") + "]")
print(hashlib.sha256_hex("abc"))
tag = hmac.hmac_sha256_hex("key", "abc")
print(hmac.verify_sha256("key", "abc", tag), tag)
print(statistics.mean("1,2,3,4"), statistics.median("1,2,3,4"))
```

Run `strixc run v11_demo.st`. It prints `45`, `[hi  ] [  hi]`, the SHA-256
hex of `abc`, the tag `9c196e32dc0175f86f4b1cb89289d6619de6bee699e4c378e68309ed97a1a6ab`
with `true`, and `2.5 2.5`. Section 13 of the guide covers the new built-ins;
section 23 describes the upgraded libraries.

## Try the v10.0 addition

```strix
use logging
print(logging.debug("app", "starting"))
print(logging.format_values("port=%d ok=%s", "8080|yes"))
print(logging.format_basic(30, "app", "disk low"))
print(logging.format_record(logging.basic_format(), 20, "app", "ready", 0, "main", 1))
```

Run `strixc run logging_demo.st`. It prints `DEBUG:app:starting`,
`port=8080 ok=yes`, `WARNING:app:disk low`, and `INFO:app:ready`. The library
also has `format_json`, `stream_simple`, `log_file`, `log_at` (fixed time),
`log_rotating_simple`, and more; section 23 of the guide and
[docs/LIBRARIES.md](docs/LIBRARIES.md) list every call.

## Try the v9.0 additions

```strix
nums = [5, 2, 9, 1]
sort(nums)
total = sum(nums)
print(nums[0], total)
print(join_text(["red", "green"], "-"))
print(url_escape("a b"))
```

Run `strixc run data_demo.st`. It prints `1 17`, `red-green`, and `a%20b`.
`examples/data_tools.st` shows all the v9.0 calls. The guide's section 21
covers them.

## Try the v8.0 additions

Files and environment:

```strix
ok = write_file("strix_demo.txt", "hello")
print(ok)
text = read_file("strix_demo.txt")
print(text)
print(remove_file("strix_demo.txt"))
```

Run `strixc run files_demo.st`. It prints `true`, `hello`, and `true`.
On Windows, `http_get("https://example.com")` fetches a page, and the `gui_*`
calls make a window. Full examples are in `examples/files.st`,
`examples/web.st`, and `examples/gui.st`. The guide's section 20 covers the
v8.0 calls, section 21 covers the v9.0 calls, and section 23 covers the v10.0
`logging` library, the v11.0 built-ins and library upgrades, and the v12.0
expansion of all 261 libraries. Section 13 covers the v13.0 and v14.0 built-ins
and the v15.0 text indexing and slice forms, section 4 covers conditional
values, section 14 covers switch range cases, section 15 covers `not in`,
section 17 covers block comments, and section 5 covers `++` and `--`.

## Learn more

- **[docs/LIBRARIES.md](docs/LIBRARIES.md)** - all 261 libraries: how to use
  them, what each one is a port of, and the functions each one gives you.
- **[docs/BENCHMARKS.md](docs/BENCHMARKS.md)** - Strix against equivalent C
  and Python programs, measured before/after numbers, and the string-building
  limitation.
- **[docs/FIDELITY.md](docs/FIDELITY.md)** - the 100-round library fidelity
  report (`go run ./tools/fidelity -rounds 100`).
- **[docs/POLISH.md](docs/POLISH.md)** - the 100-round polish report
  (`go run ./tools/polish -rounds 100`): Go formatting, version markers,
  docs, all 261 catalog entries, and all 21 examples.
- **[docs/GUIDE.md](docs/GUIDE.md)** - the full guide: every part of the syntax
  with small examples. It starts with "Reading `fn fib(n: i32) -> i32 {`",
  which explains the function line and the letters and numbers in type names,
  section 10 shows the shorter Python-style `fn fib(n):`, section 20 covers
  files, the internet, and windows, section 21 covers time, random numbers,
  text, arrays, folders, and URLs, and section 23 explains libraries and
  modules (including the v10.0 `logging` library, the v11.0 upgrades, and the
  v12.0 expansion of all 261 libraries).
- **[docs/COMPILING.md](docs/COMPILING.md)** - the compile guide: how `strixc`
  hands the C to gcc and makes the `.exe`, all flags, `strixc run`,
  `strixc check`, `strixc libs`, where libraries are found, `--keep-c`,
  `--emit-c`, `--opt`, `--native`, `--debug`, errors, colors and the
  build-anyway prompt, recipes, troubleshooting, and a cheat sheet.
- **[CHANGELOG.md](CHANGELOG.md)** - what changed in each version.
- **[AGENT.md](AGENT.md)** - project memory: current status, decisions, error
  log, and roadmap.
- `examples/` - ready-to-run programs (21 in v15.0): hello, loops, fib, math,
  strings, arrays, structs, logic, break and continue, switch, step, bitwise,
  word tools, `python_style` (Python-style functions), `modules` (using
  libraries), a number guessing game (`guess.st`), the infinite talking game
  (`talk_game.st`), the v8.0 examples `files.st`, `web.st`, and `gui.st`, and
  the v9.0 example `data_tools.st`.

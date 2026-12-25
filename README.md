# Strix

Strix is a small, fast programming language with clean, Python-style syntax.
A Strix file ends with `.st`. The Strix compiler (`strixc`) turns it into C,
and calls `gcc` to make a normal program (`.exe` on Windows).

Current version: **v3.0.0** (`strixc --version` prints `strixc 3.0.0`).

v3.0 is a feature release: it adds libraries, tools, and tests. It does not
claim a measured speedup (nothing was benchmarked). Keep the `lib/` folder next
to `strixc.exe` (or in the folder you run from, its parent, or under
`STRIX_STD`) so the bundled libraries are found.

## Features

- **Libraries since v3.0:** write `use math` at the top of a file and call
  `math.gcd(48, 18)`. `strixc` comes with **160 ready-made libraries**: 100
  inspired by Python, 30 by the C++ standard library, and 30 by C# / .NET.
  Use `strixc libs` to list them. See
  [docs/LIBRARIES.md](docs/LIBRARIES.md). You can also load your own library
  file with `use "helpers.st"` and call `helpers.my_fn(...)`. Library code is
  checked with the same friendly errors; an error in a library points at the
  library file and line.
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
- **Built-in math:** `abs`, `min`, `max`, `sqrt`, `pow`, `floor`, `ceil`,
  `round`, `sin`, `cos`, `tan`, `log`, `log2`, `log10`, `exp`.
- **Keyboard input:** `read_line()`, `read_int()`.
- **`print`:** `print("x = {x}")`, `print(value)`, and `print(a, b, ...)` with
  one space between values.
- **All errors at once,** with the source line, `^` marks, and a `help:` note.
  Colors show in a real terminal (cmd, PowerShell, Windows Terminal). When
  only the types are wrong, `strixc` asks `Errors were found. Build anyway?
  [y/N]`; Enter means no.
- **Command line:** `strixc file.st`, `strixc run file.st`, `strixc libs`,
  `-o`, `--keep-c`, `--emit-c`, `--tokens`, `--version`, `--help`.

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

   Run `strixc libs` to see all 160 libraries.

5. Run the tests:

   ```bat
   go test ./... -timeout 300s
   ```

## Learn more

- **[docs/LIBRARIES.md](docs/LIBRARIES.md)** - all 160 libraries: how to use
  them, what each one is a port of, and the functions each one gives you.
- **[docs/GUIDE.md](docs/GUIDE.md)** - the full guide: every part of the syntax
  with small examples. It starts with "Reading `fn fib(n: i32) -> i32 {`",
  which explains the function line and the letters and numbers in type names,
  section 10 shows the shorter Python-style `fn fib(n):`, and section 21
  explains libraries and modules.
- **[docs/COMPILING.md](docs/COMPILING.md)** - the compile guide: how `strixc`
  hands the C to gcc and makes the `.exe`, all flags, `strixc run`,
  `strixc libs`, where libraries are found, `--keep-c`, `--emit-c`, errors,
  colors and the build-anyway prompt, recipes, troubleshooting, and a cheat
  sheet.
- **[CHANGELOG.md](CHANGELOG.md)** - what changed in each version.
- **[AGENT.md](AGENT.md)** - project memory: current status, decisions, error
  log, and roadmap.
- `examples/` - ready-to-run programs (16 in v3.0): hello, loops, fib, math,
  strings, arrays, structs, logic, break and continue, switch, step, bitwise,
  word tools, `python_style` (Python-style functions), `modules` (using
  libraries), and a number guessing game (`guess.st`).

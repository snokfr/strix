# Strix

Strix is a small, fast programming language with clean, Python-style syntax.
A Strix file ends with `.st`. The Strix compiler (`strixc`) turns it into C,
and calls `gcc` to make a normal program (`.exe` on Windows).

Current version: **v1.0**.

## Features

- **Variables without keywords:** `x = 5`, change it with `x += 1`. Types are
  picked from the value. Add a type when you want: `price: f64 = 10.0`.
  Constants use `const`. Types: `i32`, `i64`, `f64`, `bool`, `str`, arrays,
  structs.
- **Functions and structs:** `fn fib(n: i32) -> i32 { ... }`, `return`,
  recursion, structs with named fields, nested structs.
- **Control flow:** `if` / `else if` / `else`, `while`, `for i in 0..5`,
  `for i in 0..=5`, `for i in 0..10 step 2` (also a negative step),
  `for item in array`, `switch` with `case` and `else`, `break`, `continue`.
- **Operators:** `+ - * / %`, comparisons on numbers and text, `&& || !`,
  bitwise `& | ^ ~ << >>`, compound assignment `+= -= *= /= %= &= |= ^= <<= >>=`.
- **Strings:** `{expr}` inside any string (`msg = "Hello, {name}!"`), `+` join,
  `+=`, `== != < <= > >=`, `.len`, and built-ins `str(x)`, `len(x)`, `upper`,
  `lower`, `trim`, `reverse`, `repeat`, `contains`, `starts_with`, `ends_with`,
  `index_of`.
- **Arrays and search:** literals `[1, 2, 3]`, `.len`, indexing, `for item in
  array`, and `x in items` / `part in text`.
- **Built-in math:** `abs`, `min`, `max`, `sqrt`, `pow`, `floor`, `ceil`,
  `round`, `sin`, `cos`, `tan`, `log`, `log2`, `log10`, `exp`.
- **Keyboard input:** `read_line()`, `read_int()`, `read_f64()`.
- **`print`:** `print("x = {x}")`, `print(value)`, and `print(a, b, ...)` with
  one space between values.
- **All errors at once,** with the source line, `^` marks, and a `help:` note.

## Quick start (Windows)

1. Build the compiler once. Double-click `build.cmd`, or in the project folder:

   ```bat
   build.cmd
   ```

   It prints `Built strixc.exe`. You need Go 1.27 or newer.

2. Write `hello.st`:

   ```strix
   name = "world"
   for i in 0..3 {
       print("hello {name} {i}")
   }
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

4. Run the tests:

   ```bat
   go test ./... -timeout 180s
   ```

## Learn more

- **[docs/GUIDE.md](docs/GUIDE.md)** - the full guide: every part of the syntax
  with small examples. It starts with "Reading `fn fib(n: i32) -> i32 {`",
  which explains the function line and the letters and numbers in type names.
- **[docs/COMPILING.md](docs/COMPILING.md)** - the compile guide: how `strixc`
  hands the C to gcc and makes the `.exe`, all flags, `strixc run`, `--keep-c`,
  `--emit-c`, errors, recipes, troubleshooting, and a cheat sheet.
- **[AGENT.md](AGENT.md)** - project memory: current status, decisions, error
  log, and roadmap.
- `examples/` - ready-to-run programs: hello, loops, fib, math, strings, arrays,
  structs, logic, break and continue, switch, step, bitwise, word tools, and a
  number guessing game (`guess.st`).

# Strix

Strix is a small, fast programming language with clean, Python-style syntax.
A Strix file ends with `.st`. The Strix compiler (`strixc`) turns it into C,
and `gcc` turns the C into a normal program (`.exe` on Windows).

Current version: **v0.9**.

## Features

- Variables without keywords: `x = 5`, change it with `x += 1`. Types are
  picked from the value. Add a type when you want: `price: f64 = 10.0`.
  Constants use `const`. Types: `i32`, `i64`, `f64`, `bool`, `str`, arrays, structs.
- Operators `+ - * / %`, comparisons, `&& || !`, compound assignment `+= -= *= /= %=`.
- `if` / `else if` / `else`, `while`, `for i in 0..5`, `for i in 0..=5`,
  `for item in array`, `break`, `continue`.
- Functions with `fn` and `return`; structs with named fields; nested structs.
- Strings with `+` join, `==` compare, `.len`, and `{expr}` inside `print`.
- Built-ins `abs`, `min`, `max`, `sqrt`.
- All errors at once, with the source line, `^` marks, and a `help:` note.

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

3. Compile and run it:

   ```bat
   strixc hello.st -o hello
   hello
   ```

   You need `gcc` (MinGW-w64) on PATH for this step.

4. Run the tests:

   ```bat
   go test ./... -timeout 180s
   ```

## Learn more

- **[docs/GUIDE.md](docs/GUIDE.md)** - the full guide: every part of the syntax
  with small examples, and how the build system works (compiler build and
  program build, flags, tests, troubleshooting).
- **[AGENT.md](AGENT.md)** - project memory: current status, decisions, error
  log, and roadmap.
- `examples/` - small ready-to-run programs: hello, loops, fib, math, strings,
  arrays, structs, logic, break and continue.

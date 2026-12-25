# AGENT.md — Strix Project Memory

This file is the living memory of the Strix project. Check it before debugging.
Update it after every feature, architecture change, bug fix, or decision.
**Every change must be committed to git.** Do not leave work uncommitted.

---

## 1. Project Overview & Current Status

**Strix** is a small, fast, low-level programming language with clean syntax.
Source files use the `.st` extension.

- **Compiler host language:** Go
- **Backend:** Transpile `.st` to readable C (`.c` / `.h`), then compile with `gcc` or `clang`.
- **Current version:** `v0.1` (starting implementation)
- **Repository:** local `main` branch, created on 2026-12-25, pushed to GitHub `snokfr/strix` (public).
- **Toolchain:** `gcc` 15.2.0 is installed. Go is installed as part of v0.1 setup (see Tooling).
- **Next step:** Build the v0.1 vertical slices (see Roadmap).

### Confirmed decisions (2026-12-25)
| # | Decision |
|---|----------|
| 1 | Every `let` needs an explicit type: `let x: i32 = 1`. No type inference. |
| 2 | `let mut x: i32 = 0` allows `x = ...`. Reassigning a non-`mut` variable is an error. |
| 3 | No semicolons. A newline ends a statement. `{ }` is a block. |
| 4 | `print("text {x}")` takes one string, replaces each `{...}` with the value, adds a newline. |
| 5 | Errors: do **not** stop at the first error. Collect and show **all** errors, with source lines. If C can still be generated, ask `Build anyway? [y/N]`. |
| 6 | `gcc` compiles the generated C in end-to-end tests. Skip that step with a clear message if `gcc` is missing. |
| 7 | **Functions in v0.1:** `fn name(a: i32) -> i32 { ... }`, `return expr`. No `-> type` means void. Top-level code goes into `main`. |
| 8 | **`for` in v0.1:** `for i in 0..10 { ... }`. `i` is `i32`, the end is exclusive, and `i` is read-only. |
| 9 | **`str` in v0.1:** string literals only, inside `print`. No `str` variables. |
| 10 | **No structs in v0.1.** |
| 11 | **Numbers:** `i32`, `f64`. Decimal and hex literals (`42`, `3.14`, `0xFF`). Later: `i64`, `u32`. |
| 12 | **Casting:** `f64(x)` and `i32(x)` for numbers. No implicit casts. |
| 13 | **Comments:** `//` only. |
| 14 | **`else if` chains** work without extra braces. |
| 15 | **Build-anyway prompt:** default is `N` (Enter = do not build). There is **no** `--yes` flag. |
| 16 | **Colors** in error output only when the output is a terminal. |
| 17 | GitHub repo is **public**. |

---

## 2. Directory Map

Planned layout. Folders are created as each vertical slice starts.

```
strix/
├── go.mod                 # Go module: module strix
├── main.go                # CLI entry: strixc <file.st> [flags]
├── AGENT.md               # Project memory (this file)
├── .gitignore             # Ignores built binaries, generated .c/.exe, temp files
├── docs/
│   └── plan-v0.1.md       # Approved plan for v0.1
├── lexer/                 # Source text -> tokens, with line/column
├── ast/                   # AST node types and positions
├── parser/                # Tokens -> AST (recursive descent + Pratt), error recovery
├── check/                 # Semantic checks (undefined names, types, mutability)
├── diag/                  # Error type, error list, pretty terminal printing
├── codegen/               # AST -> C source text
├── examples/              # Small valid .st programs
└── tests/                 # Golden tests: .st -> expected .c and expected output
```

---

## 3. Language Specification (Draft, v0.1)

### Keywords
`let`, `mut`, `fn`, `return`, `i32`, `f64`, `bool`, `str`, `if`, `else`, `while`,
`for`, `in`, `print`, `true`, `false`

### Types (v0.1)
| Strix type | C type    | Notes                              |
|------------|-----------|------------------------------------|
| `i32`      | `int32_t` | Signed 32-bit integer              |
| `f64`      | `double`  | 64-bit float                       |
| `bool`     | `bool`    | `true` / `false`                   |
| `str`      | `const char *` | String literal only, inside `print` |

- `let x: i32 = 1` — immutable. `x = 2` is an error.
- `let mut x: i32 = 0` — reassignable with `x = x + 1`.
- No type inference. No implicit casts. Use `f64(x)` or `i32(x)`.
- Reassigning a variable of the wrong type is an error.

### Statements
- `let [mut] name: type = expr`
- `name = expr` (only for `mut` variables)
- `if cond { ... } else if cond { ... } else { ... }`
- `while cond { ... }`
- `for name in start..end { ... }` — `name` is a read-only `i32`, `end` is exclusive
- `return expr` (in functions with a return type) or `return` (in void functions)
- `print("text {expr} ...")`
- expression statement (for example a function call)

### Functions
```strix
fn add(a: i32, b: i32) -> i32 {
    return a + b
}

fn greet() {
    print("hello")
}
```
- `fn` declarations are top-level only.
- A function must return on all paths if it has a return type (checked later; in v0.1
  a missing `return` is a checker error at the end of the function).
- Top-level statements run inside C `main`, after the user functions.
- Calls: `add(1, 2)`, `f64(x)`, `i32(x)`. Arguments must match the types exactly.

### Expressions
- Arithmetic: `+ - * / %`, unary `-`, standard precedence, `* / %` before `+ -`.
- Comparisons: `== != < <= > >=`, result type `bool`.
- Logic: `&&`, `||`, `!` (for `bool`).
- Literals: decimal ints (`42`), hex ints (`0xFF`), floats (`3.14`), `true`, `false`.
- String interpolation: `"x = {x}"` inside `print`.
- Parentheses: `(a + b) * c`.
- `i32` and `f64` do not mix. `x + 1.0` with `x: i32` is an error; write `f64(x) + 1.0`.

### Example program (target for v0.1)

```strix
fn fib(n: i32) -> i32 {
    let mut a: i32 = 0
    let mut b: i32 = 1
    let mut i: i32 = 0
    while i < n {
        let t: i32 = a + b
        a = b
        b = t
        i = i + 1
    }
    return a
}

let limit: i32 = 5

for i in 0..limit {
    if i % 2 == 0 {
        print("even: {i}, fib = {fib(i)}")
    } else {
        print("odd: {i}, fib = {fib(i)}")
    }
}

let pi: f64 = 3.14159
let ok: bool = pi > 3.0 && f64(limit) == 5.0
print("pi is {pi}, ok = {ok}")
```

Expected output:
```
even: 0, fib = 0
odd: 1, fib = 1
even: 2, fib = 1
odd: 3, fib = 2
even: 4, fib = 3
pi is 3.14159, ok = true
```

---

## 4. Build, Run & Test Commands

```bash
# Build the compiler
go build -o strixc .

# Run all tests
go test ./...

# Compile a .st file to a native binary
./strixc examples/hello.st -o hello
./hello

# Print the generated C only
./strixc examples/hello.st --emit-c

# Dump tokens
./strixc examples/hello.st --tokens

# Format and vet the Go code
gofmt -w .
go vet ./...
```

---

## 5. Architecture & Coding Conventions

### Token format
`Token{Kind, Lexeme, Line, Column}`. `Column` counts from 1 and counts runes.
Every token carries its source position so errors can point at the exact place.

### Errors and diagnostics (`diag/`)

**Rule: never stop at the first error.** The compiler collects all errors in one list
and prints them all at the end.

- One error type: `Diag{Code, File, Line, Column, Len, Message, Help}`.
- Stages append to one `*diag.List`. No stage returns on the first error.
  - **Lexer:** emit an error token for a bad character and keep scanning.
  - **Parser:** on an error, record it and resynchronize at the next newline or `}`.
  - **Checker:** check every statement and keep going.
- **Printing:** after all stages, print each error in source order:
  ```
  error[E0301]: cannot reassign `limit`: it is not declared `mut`
   --> examples/loop.st:7:5
    |
  7 |     limit = 10
    |     ^^^^^ help: declare it as `let mut limit: i32 = 5`
    |
  ```
  Use `-->` file:line:col, show the source line with a line-number gutter, and put
  `^` marks under the exact span. Add a short `help:` note when possible.
  Add ANSI colors only when stdout/stderr is a terminal (and `NO_COLOR` is not set).
- **Summary line:** `error: found 3 errors in examples/loop.st`.
- **Build anyway:** if C can still be generated (for example, only checker errors),
  the compiler asks on the terminal:
  `Errors were found. Build anyway? [y/N]`
  - `y` / `yes` -> generate C and run `gcc`, mark the output as a debug build.
  - `N`, Enter, or anything else -> exit with code 1, write no binary.
  - No `--yes` flag. If stdin is not a terminal, do not ask: exit with code 1.
  - If C cannot be generated (for example, the file has no parseable code),
    do not ask; exit with code 1.
- **Exit codes:** 0 = clean build; 1 = errors or failed C compile; 2 = bad CLI usage.

### AST node naming
- Expressions end in `Expr`: `IntLitExpr`, `FloatLitExpr`, `BoolLitExpr`, `StringLitExpr`,
  `IdentExpr`, `UnaryExpr`, `BinaryExpr`, `CallExpr`, `CastExpr`.
- Statements end in `Stmt`: `LetStmt`, `AssignStmt`, `IfStmt`, `WhileStmt`, `ForStmt`,
  `ReturnStmt`, `PrintStmt`, `BlockStmt`, `ExprStmt`.
- Top level: `FnDecl` (name, params, return type, body block), `Program{Funcs, Stmts}`.
- Every node embeds `Pos{Line, Column}`.
- Files: `ast/ast.go`, `ast/expr.go`, `ast/stmt.go`.

### Parser
Recursive descent for statements, Pratt parsing for expressions.
Precedence from low to high: `||`, `&&`, `== !=`, `< <= > >=`, `+ -`, `* / %`,
unary `- !`, calls and literals.
Error recovery: skip tokens until the next newline or a closing `}`, then continue.

### Checker (`check/`)
Runs after parsing when the AST exists. Collects all errors:
undefined variable, use before declaration, reassignment of non-`mut` or `for` variable,
type mismatch in `let`, assignment, operator, condition, `print` interpolation,
argument count/type in calls, `return` type mismatch, `return` outside a function,
missing `return` on some path, unknown function, `f64(x)`/`i32(x)` on a non-number.
Scopes: blocks, `for` variables, function parameters. Top-level statements can use
functions and top-level variables declared above them.

### Strix -> C mapping
| Strix                  | C                                   |
|------------------------|-------------------------------------|
| `let x: i32 = 1`       | `int32_t x = 1;`                    |
| `let mut x: i32 = 1`   | `int32_t x = 1;`                    |
| `i = i + 1`            | `i = i + 1;`                        |
| `if c { A } else { B }`| `if (c) { A } else { B }`           |
| `while c { A }`        | `while (c) { A }`                   |
| `for i in 0..10 { A }` | `for (int32_t i = 0; i < 10; i++) { A }` |
| `fn add(a: i32, b: i32) -> i32` | `static int32_t add(int32_t a, int32_t b)` |
| `return a + b`         | `return a + b;`                     |
| `print("a {x}")`       | `printf(...)` with a `\n` at the end |
| `f64(x)` / `i32(x)`    | `(double)(x)` / `(int32_t)(x)`      |

- `void` functions: `static void greet(void)`.
- Generated C includes `<stdint.h>`, `<stdbool.h>`, `<stdio.h>`.
- Prototypes for all functions are emitted at the top, so order does not matter.
- Output C is indented with 4 spaces, one statement per line, so it is easy to read.
- `bool` prints as `true` / `false` via a small helper, not as `1` / `0`.
- `f64` prints with `%g`.

---

## 6. Helpful Tooling & Dev Reference

- **Go toolchain:** installed under `C:\Program Files\Go\bin` (verify with `go version`).
  In Git Bash, use the full path if `go` is not on PATH.
- **gcc:** `gcc` 15.2.0 (MinGW-W64, UCRT) is installed and on PATH. `clang` is not.
- `gcc -Wall -Wextra -O2 out.c -o out` — compile generated C with strict warnings.
- `gofmt -w .` and `go vet ./...` — Go style and checks.
- `--emit-c` — write generated C to stdout, do not invoke a C compiler.
- `--tokens` — dump the token stream for lexer debugging.
- Golden tests in `tests/`: each case has `name.st`, `name.c` (expected C), and
  `name.out` (expected program output). `go test ./...` builds the C and compares both.
- Error tests: `name.st` + `name.err` (expected diagnostics text, colors off).
- `gcc -fsanitize=undefined` to catch overflow while debugging.
- **git:** always commit every change (`git add -A && git commit`). Remote: `origin`.

---

## 7. Error Log & Lessons Learned

Format: date | what broke | root cause | rule to prevent it.

| Date | What broke | Root cause | Rule |
|------|------------|------------|------|
| 2026-12-25 | Project start — no code bugs yet | — | — |
| 2026-12-25 | `go` not found in Git Bash (`go: command not found`) | Go was not installed | Check `go version` at the start of each session; install Go before building |

---

## 8. Roadmap / Next Steps

v0.1 is done when all of these work end-to-end and are tested:

- [ ] Install Go
- [ ] `go.mod` and `main.go` CLI skeleton (`-o`, `--emit-c`, `--tokens`)
- [ ] `diag/`: error list + pretty printer with source lines, carets, colors, summary, prompt
- [ ] `lexer/`: tokens with line/column; bad characters produce errors and continue
- [ ] `ast/`: node types for v0.1 (including `FnDecl`, `ForStmt`, `ReturnStmt`, `CastExpr`)
- [ ] `parser/`: `let`, reassignment, expressions with precedence, `if`/`else if`/`else`,
      `while`, `for`, `fn`, `return`, `print`, blocks; error recovery
- [ ] `check/`: undefined names, types, `mut` rule, `return` rule — all errors, not just the first
- [ ] `codegen/`: emit readable C, indented, prototypes, functions, `int main(void)`
- [ ] `tests/`: golden C tests + end-to-end compiled output + error tests with many errors
- [ ] `examples/`: a few small demo programs, compiled and run in the test suite

Later (v0.2+): `struct`, arrays, `str` variables and concatenation, `i64`/`u32`/`u64`,
block comments, `--help`, more CLI flags, `break`/`continue`, multiple files/headers.

---

## Changelog
- 2026-12-25 — Created `AGENT.md` and `docs/plan-v0.1.md`. No code yet. Waiting for approval.
- 2026-12-25 — Confirmed decisions 1-6. Added multi-error reporting with source lines,
  carets, and a "build anyway?" prompt. Added open questions Q1-Q13. Added `.gitignore`.
  Initialized git and pushed to GitHub `snokfr/strix`. Found that Go is not installed.
- 2026-12-25 — Confirmed decisions 7-17: `fn`, `for`, `f64()`/`i32()` casts, hex literals,
  `else if`, no structs, `str` in print only, default-N prompt with no `--yes`,
  terminal colors, public repo. Repo made public. Go install started.

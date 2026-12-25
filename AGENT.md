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
- **Current version:** `v0.1` (planning stage — no compiler code yet)
- **Repository:** local `main` branch, created on 2026-12-25, pushed to GitHub `snokfr/strix`.
- **What works now:** Nothing. The repository holds `AGENT.md`, the v0.1 plan, and `.gitignore`.
- **Blocked on:** Go is not installed on this computer (checked 2026-12-25). The compiler
  cannot be built until Go is installed. `gcc` 15.2.0 is installed and works.
- **Next step:** Wait for the plan to be approved, then build the first vertical slice.

### Confirmed decisions
| # | Decision | Status |
|---|----------|--------|
| 1 | `let` type annotation. **Confirmed:** every `let` needs an explicit type, e.g. `let x: i32 = 1`. No type inference in v0.1. | confirmed |
| 2 | `mut` for reassignment. **Confirmed:** `let mut x: i32 = 0` allows `x = ...`. Reassigning a non-`mut` variable is an error. | confirmed |
| 3 | No semicolons. A newline ends a statement. `{ }` is a block. | confirmed |
| 4 | `print("text {x}")` takes one string, replaces each `{...}` with the value, adds a newline. | confirmed |
| 5 | Errors: do **not** stop at the first error. Collect and show **all** errors, with source lines. If C can still be generated, ask the user (`y/N`) whether to build anyway. | confirmed |
| 6 | Test toolchain: `gcc` for compiling generated C; skip the end-to-end compile step if `gcc` is missing. | confirmed |

### Open questions (asked 2026-12-25, waiting for answers)
- **Q1. Functions in v0.1?** Add `fn` to v0.1, or keep v0.1 to `main` only and add
  functions in v0.2?
- **Q2. `for` loop in v0.1?** Add a `for i in 0..10` loop, or keep only `while`?
- **Q3. String variables?** Allow `let s: str = "hi"` and `s = "bye"` in v0.1, or
  string literals only inside `print`?
- **Q4. Structs in v0.1?** Add `struct` now, or later?
- **Q5. Type size/literals:** `i32` only, or also `i64` / `u32`? Decimal and hex
  literals (`0xFF`)?
- **Q6. Casting:** allow `x as f64`, or require `f64(x)`?
- **Q7. Comments:** `//` only, or also `/* ... */` block comments?
- **Q8. `else if`:** support `else if` chains, or must users nest `else { if ... }`?
- **Q9. Constants:** is there an `const` keyword, or is `let` without `mut` enough?
- **Q10. Build-anyway prompt:** default answer `N` (safe), and add `--yes` to skip
  the prompt for scripts and tests?
- **Q11. Install Go now?** Go is missing on this computer. Should I install it
  (for example with `winget` or the official installer) so we can build?
- **Q12. GitHub:** repository visibility — private or public?
- **Q13. Terminal output:** plain text or ANSI colors (only when the output is a terminal)?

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
`let`, `mut`, `i32`, `f64`, `bool`, `str`, `if`, `else`, `while`, `print`,
`true`, `false`

### Types (v0.1)
| Strix type | C type    | Notes                              |
|------------|-----------|------------------------------------|
| `i32`      | `int32_t` | Signed 32-bit integer              |
| `f64`      | `double`  | 64-bit float                       |
| `bool`     | `bool`    | `true` / `false`                   |
| `str`      | `const char *` | String literal only in v0.1 (subject to Q3) |

`let` always writes the type: `let x: i32 = 1`.
`let mut x: i32 = 0` allows reassignment with `x = x + 1`.
Reassigning a variable without `mut` is a compile error.
No type inference in v0.1. No implicit casting between `i32` and `f64`.

### Syntax rules
- No semicolons. A newline ends a statement.
- `//` starts a line comment.
- Blocks use `{ }`. Indentation is for readability only, not part of the grammar.
- String interpolation: `"x = {x}"` becomes formatted output.
- Arithmetic: `+ - * / %`, with `-` as unary minus and standard precedence.
- Comparisons: `== != < <= > >=`, result type `bool`.

### Example program (target for v0.1)

```strix
let mut i: i32 = 0
let limit: i32 = 5

while i < limit {
    if i % 2 == 0 {
        print("even: {i}")
    } else {
        print("odd: {i}")
    }
    i = i + 1
}

let pi: f64 = 3.14159
let ok: bool = pi > 3.0
print("pi is {pi}, ok = {ok}")
```

Expected output:
```
even: 0
odd: 1
even: 2
odd: 3
even: 4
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

# Skip the "build anyway?" prompt (for scripts and tests)
./strixc examples/hello.st --yes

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

**Rule: never stop at the first error.** The compiler collects all errors in a list
and prints them all at the end.

- One error type: `Diag{File, Line, Column, Len, Message, Note}`.
- Stages append to one `*diag.List`. No stage returns on the first error.
  - **Lexer:** emit an error token for a bad character and keep scanning.
  - **Parser:** on an error, record it and resynchronize at the next newline or `}`.
  - **Checker (types, undefined names, `mut`):** check every statement and keep going.
- **Printing:** after all stages, print each error grouped in source order:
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
- **Build anyway:** if the AST is complete enough to generate C (for example, only
  semantic errors, or a parse error in one statement), the compiler asks:
  `Errors were found. Build anyway? [y/N]`
  - `y` / `yes` -> generate C and run `gcc`, mark the output as a debug build.
  - `N` / Enter -> exit with code 1, write no binary.
  - `--yes` skips the prompt and always builds when possible.
  - If C cannot be generated (for example, the file is empty or badly broken),
    do not ask; exit with code 1.
- **Exit codes:** 0 = clean build; 1 = errors or failed C compile; 2 = bad CLI usage.

### AST node naming
- Expressions end in `Expr`: `IntLitExpr`, `FloatLitExpr`, `BoolLitExpr`, `StringLitExpr`,
  `IdentExpr`, `UnaryExpr`, `BinaryExpr`, `CallExpr`.
- Statements end in `Stmt`: `LetStmt`, `AssignStmt`, `IfStmt`, `WhileStmt`,
  `PrintStmt`, `BlockStmt`, `ExprStmt`.
- Every node embeds `Pos{Line, Column}`.
- Files: `ast/ast.go`, `ast/expr.go`, `ast/stmt.go`.

### Parser
Recursive descent for statements, Pratt parsing for expressions.
Precedence from low to high: `== !=`, `< <= > >=`, `+ -`, `* / %`, unary `-`, literals.
Error recovery: skip tokens until the next newline or a closing `}`, then continue.

### Strix -> C mapping
| Strix                  | C                                   |
|------------------------|-------------------------------------|
| `let x: i32 = 1`       | `int32_t x = 1;`                    |
| `let mut x: i32 = 1`   | `int32_t x = 1;`                    |
| `let s: str = "hi"`    | `const char *s = "hi";`             |
| `print("a {x}")`       | `printf(...)` with a `\n` at the end |
| `i = i + 1`            | `i = i + 1;`                        |
| `if c { A } else { B }`| `if (c) { A } else { B }`           |
| `while c { A }`        | `while (c) { A }`                   |

- Each `print` writes one line.
- Generated C includes `<stdint.h>`, `<stdbool.h>`, `<stdio.h>`.
- All user code goes into `int main(void)`.
- Output C is indented with 4 spaces, one statement per line, so it is easy to read.
- `bool` prints as `true` / `false` via a small helper, not as `1` / `0`.
- `f64` prints with `%g`.

---

## 6. Helpful Tooling & Dev Reference

- **Go toolchain:** not installed on this computer as of 2026-12-25. Needed to build.
- **gcc:** `gcc` 15.2.0 (MinGW-W64, UCRT) is installed and on PATH. `clang` is not.
- `gcc -Wall -Wextra -O2 out.c -o out` — compile generated C with strict warnings.
- `gofmt -w .` and `go vet ./...` — Go style and checks.
- `--emit-c` — write generated C to stdout, do not invoke a C compiler.
- `--tokens` — dump the token stream for lexer debugging.
- `--yes` — skip the "build anyway?" prompt.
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
| 2026-12-25 | `go` not found in Git Bash (`go: command not found`) | Go is not installed on this computer | Check `go version` at the start of each session; install Go before building |

---

## 8. Roadmap / Next Steps

v0.1 is done when all of these work end-to-end and are tested:

- [ ] Install Go (blocked on Q11)
- [ ] `go.mod` and `main.go` CLI skeleton (`-o`, `--emit-c`, `--tokens`, `--yes`)
- [ ] `diag/`: error list + pretty printer with source lines, carets, colors, prompt
- [ ] `lexer/`: tokens with line/column; bad characters produce errors and continue
- [ ] `ast/`: node types for v0.1
- [ ] `parser/`: `let`, reassignment, expressions with precedence, `if`/`else`,
      `while`, `print`, blocks; error recovery so all errors are reported
- [ ] `check/`: undefined names, types, `mut` rule — all errors, not just the first
- [ ] `codegen/`: emit readable C, indented, with `int main(void)`
- [ ] `tests/`: golden tests for math, comparisons, `if`/`else`, `while`, `f64`,
      string interpolation; error tests with many errors in one file
- [ ] `examples/`: a few small demo programs, compiled and run in the test suite

Later (not v0.1): functions (`fn`), `struct`, `for` loops, arrays, `str` variables,
multiple files/headers, `--help`, more integer types.

---

## Changelog
- 2026-12-25 — Created `AGENT.md` and `docs/plan-v0.1.md`. No code yet. Waiting for approval.
- 2026-12-25 — Confirmed decisions 1-6. Added multi-error reporting with source lines,
  carets, and a "build anyway?" prompt. Added open questions Q1-Q13. Added `.gitignore`.
  Initialized git and pushed to GitHub `snokfr/strix`. Found that Go is not installed.

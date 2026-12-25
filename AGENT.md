# AGENT.md — Strix Project Memory

This file is the living memory of the Strix project. Check it before debugging.
Update it after every feature, architecture change, bug fix, or decision.
**Every change must be committed to git and pushed.** Do not leave work uncommitted.

---

## 1. Project Overview & Current Status

**Strix** is a small, fast, low-level programming language with clean syntax.
Source files use the `.st` extension.

- **Compiler host language:** Go 1.27.5 (installed at `C:\Program Files\Go\bin`)
- **Backend:** Transpile `.st` to readable C, then compile with `gcc` (15.2.0, MinGW-W64).
- **Current version:** `v0.1` — working end to end
- **Repository:** `main` branch, public GitHub repo `https://github.com/snokfr/strix`
- **What works now:**
  - Lexer, parser, checker, C codegen, and `strixc` CLI.
  - Types `i32`, `f64`, `bool`; `str` literals inside `print` only.
  - `let` / `let mut`, reassignment, `fn` with `return`, `if`/`else if`/`else`,
    `while`, `for i in a..b`, `print` with `{expr}` interpolation, `//` comments.
  - Operators `+ - * / %`, unary `-`, `== != < <= > >=`, `&& || !`, hex literals,
    casts `f64(x)` / `i32(x)`.
  - Collects **all** errors, prints them with source lines and `^` marks, colors in a
    real terminal, and asks `Build anyway? [y/N]` when C can still be generated.
  - CLI: `-o`, `--emit-c`, `--tokens`, `--help`.
  - Tests: e2e golden tests (compiled and run with gcc), CLI tests, lexer and diag tests.
- **Next step:** see Roadmap (v0.2 ideas). Nothing is in progress.

### Confirmed decisions (2026-12-25)
| # | Decision |
|---|----------|
| 1 | Every `let` needs an explicit type: `let x: i32 = 1`. No type inference. |
| 2 | `let mut x: i32 = 0` allows `x = ...`. Reassigning a non-`mut` variable is an error. |
| 3 | No semicolons. A newline ends a statement. `{ }` is a block. |
| 4 | `print("text {x}")` takes one string, replaces each `{...}` with the value, adds a newline. |
| 5 | Errors: do **not** stop at the first error. Collect and show **all** errors, with source lines. If C can still be generated, ask `Build anyway? [y/N]`. |
| 6 | `gcc` compiles the generated C in end-to-end tests. Skip that step with a clear message if `gcc` is missing. |
| 7 | Functions: `fn name(a: i32) -> i32 { ... }`, `return expr`. No `-> type` means void. Top-level code goes into `main`. |
| 8 | `for i in 0..10 { ... }`: `i` is `i32`, end is exclusive, `i` is read-only. |
| 9 | `str`: string literals only, inside `print`. No `str` variables. |
| 10 | No structs in v0.1. |
| 11 | Numbers: `i32`, `f64`. Decimal and hex literals (`42`, `3.14`, `0xFF`). |
| 12 | Casting: `f64(x)` and `i32(x)` for numbers. No implicit casts. |
| 13 | Comments: `//` only. |
| 14 | `else if` chains work without extra braces. |
| 15 | Build-anyway prompt: default is `N` (Enter = do not build). No `--yes` flag. |
| 16 | Colors in error output only when the output is a terminal. |
| 17 | GitHub repo is public. |

---

## 2. Directory Map

```
strix/
├── go.mod                 # module strix, go 1.27.5
├── main.go                # CLI: strixc <file.st> [-o name] [--emit-c] [--tokens]
├── tty_windows.go         # isTerminal for Windows (GetConsoleMode, NUL is not a tty)
├── tty_unix.go            # isTerminal for other systems
├── main_test.go           # CLI tests: usage, --emit-c, --tokens, compile+run, no-tty errors
├── main_prompt_test.go    # build-anyway prompt tests (n, Enter, no, empty, y)
├── AGENT.md               # Project memory (this file)
├── .gitignore             # Ignores strixc, *.exe, temp files
├── docs/
│   └── plan-v0.1.md       # Approved v0.1 plan
├── lexer/
│   ├── token.go           # Kind, Token, keyword table, Kind.String, Token.Describe
│   ├── lexer.go           # Lex / LexAt; never stops at an error
│   └── lexer_test.go
├── ast/
│   ├── ast.go             # Type, Program, FnDecl, Param, PosOf
│   ├── expr.go            # expression nodes
│   └── stmt.go            # statement nodes
├── parser/
│   ├── parser.go          # statements, functions, blocks, error recovery
│   └── expr.go            # Pratt expressions, string parts, `{expr}` interpolation
├── check/
│   └── check.go           # semantic checks, collects all errors
├── diag/
│   ├── diag.go            # Pos, Diag, List, Format, Summary
│   └── diag_test.go
├── codegen/
│   └── codegen.go         # AST -> readable C
├── driver/
│   └── driver.go          # Run(): lex -> parse -> check -> codegen, CanBuild rule
├── examples/
│   ├── hello.st
│   ├── loop.st
│   ├── fib.st
│   └── math.st
└── tests/
    ├── e2e_test.go        # for every tests/cases/*.st: golden C, compile+run, or golden errors
    └── cases/
        ├── hello.st / .out / .c
        ├── arith.st / .out / .c
        ├── control.st / .out / .c
        ├── fib.st / .out / .c
        ├── print_fmt.st / .out / .c
        ├── errors_semantic.st / .err
        └── errors_parse.st / .err
```

---

## 3. Language Specification (v0.1)

### Keywords
`let`, `mut`, `fn`, `return`, `i32`, `f64`, `bool`, `str`, `if`, `else`, `while`,
`for`, `in`, `print`, `true`, `false`

### Types
| Strix type | C type    | Notes                              |
|------------|-----------|------------------------------------|
| `i32`      | `int32_t` | Signed 32-bit integer              |
| `f64`      | `double`  | 64-bit float                       |
| `bool`     | `bool`    | `true` / `false`                   |
| `str`      | (print text only) | String literal inside `print` |

- `let x: i32 = 1` — immutable. `x = 2` is error E0301.
- `let mut x: i32 = 0` — reassignable.
- No type inference, no implicit casts. Use `f64(x)` or `i32(x)`.
- Function parameters and `for` variables are read-only.
- Block scopes: inner `{ }` and `for` bodies. Redeclaring a name in the same scope is
  error E0403; shadowing in an inner scope is allowed.

### Statements
- `let [mut] name: type = expr`
- `name = expr` (only for `mut` variables)
- `if cond { ... } else if cond { ... } else { ... }`
- `while cond { ... }`
- `for name in start..end { ... }` — `name` is read-only `i32`, `end` exclusive
- `return expr` / `return`
- `print("text {expr} ...")`
- expression statement (for example a call)
- `{ ... }` block

### Functions
```strix
fn add(a: i32, b: i32) -> i32 {
    return a + b
}

fn greet() {
    print("hello")
}
```
- Top-level only. Duplicate function name: E0401. Duplicate parameter: E0402.
- A function with a return type must return on every path (E0410). The check is:
  the last statement is `return`, or an `if`/`else` where both sides always return.
- Functions see only their parameters and locals (not top-level `let`s).
- Top-level statements run inside C `main`, after the user functions.
- Arguments must match parameter types exactly. Calls to unknown functions: E0350.

### Expressions and precedence (low to high)
`||` → `&&` → `== !=` → `< <= > >=` → `+ -` → `* / %` → unary `- !` → calls, casts, literals.
- Integer literals must fit `i32` (max 2147483647). Hex: `0xFF`.
- `i32` and `f64` never mix: `x + 1.0` with `x: i32` is E0314.
- `== !=` need the same type on both sides; `< <= > >=` need numbers of the same type.

### Strings and interpolation
- Text in quotes keeps raw escapes in the token. The parser decodes them.
- Escapes: `\n \t \r \" \' \\ \{ \}`. `\{` and `\}` are literal braces.
- `{expr}` inside a print string is parsed as one Strix expression.
- Nested braces are not supported. Column positions inside `{...}` are approximate
  after escape sequences (the column counts decoded text).

### Example program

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

Output:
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

`go` is at `C:\Program Files\Go\bin\go.exe`. In Git Bash, either add it to PATH or
use the full path: `GO="/c/Program Files/Go/bin/go.exe"`.

```bash
# Build the compiler
"/c/Program Files/Go/bin/go.exe" build -o strixc.exe .

# Run all tests (unit + golden C + compiled output + CLI + prompt)
"/c/Program Files/Go/bin/go.exe" test ./... -timeout 180s

# Rewrite golden files (tests/cases/*.c, *.err) after an intended change
STRIX_UPDATE=1 "/c/Program Files/Go/bin/go.exe" test ./tests/

# Compile and run a .st file
./strixc.exe examples/fib.st -o fib_demo
./fib_demo.exe

# Print the generated C only
./strixc.exe examples/loop.st --emit-c

# Dump tokens
./strixc.exe examples/loop.st --tokens

# Format and vet
"/c/Program Files/Go/bin/gofmt.exe" -w .
"/c/Program Files/Go/bin/go.exe" vet ./...
```

---

## 5. Architecture & Coding Conventions

### Pipeline (`driver/driver.go`)
`lexer.Lex` → `parser.Parse` → `check.Check` → (if `CanBuild`) `codegen.Generate`.
Every stage appends to one `*diag.List`. No stage stops at the first error.
`CanBuild` is true only when there were no lex/parse errors and the program has at
least one function or statement. So:
- Semantic (checker) errors only → C is generated → prompt `Build anyway? [y/N]`.
- Any lex/parse error → no C, no prompt, exit 1.

### Tokens
`Token{Kind, Text, Pos, Len}`. `Pos.Col` counts runes from 1. `Len` is the source
width in runes (used for `^^^^` marks).
- `STRING` tokens keep the **raw** text between quotes; escapes are decoded by the
  parser. This is what makes `\{` different from `{`.
- `BAD` tokens mark a bad character that the lexer already reported. The parser
  skips them silently (no second error) and sets `p.bad`.
- `LexAt(file, src, startPos, errs)` lets the parser lex `{expr}` snippets with
  columns that line up with the string.
- `Lex` always appends the `EOF` token; the parser depends on it.

### Parser
- Statements: recursive descent. Expressions: Pratt (`parseBinary(minPrec)`).
- On an expression error: `p.bad = true`, return `*ast.BadExpr` (checker and codegen
  skip or placehold it), and `endStmt` calls `recover()`.
- `recover()` skips to the next `NEWLINE` (consumed) or stops before `}` / `EOF`.
- `stmtOrNil` style guard: when a helper returns a concrete pointer (`*ast.IfStmt`),
  check `!= nil` before returning it as `ast.Stmt`. Never return a typed nil in an
  interface.
- `else` may be on a line after the closing `}`: the parser looks ahead over
  newlines and puts the position back if there is no `else`.

### Checker (`check/check.go`) — error codes
| Code  | Meaning |
|-------|---------|
| E0300 | undefined name |
| E0301 | reassign a non-`mut` variable / parameter / `for` variable |
| E0302 | `let` value type does not match the declared type |
| E0303 | assignment value type does not match the variable type |
| E0310 | number too big for `i32` |
| E0311 / E0312 | bad operand for unary `-` / `!` |
| E0313 / E0314 | bad operand type / mixed `i32` and `f64` in arithmetic |
| E0315 / E0316 | bad comparison operand type / comparison type mismatch |
| E0317 | `&&` or `||` with a non-`bool` |
| E0318 | cast of a non-number |
| E0320 | `if` / `while` condition is not `bool` |
| E0321 / E0322 | `for` range start / end is not `i32` |
| E0330–E0333 | `return` outside function, bare `return` in typed fn, value in void fn, wrong return type |
| E0340 | print of a `void` value |
| E0350–E0352 | unknown function, wrong argument count, wrong argument type |
| E0401–E0403 | duplicate function, duplicate parameter, duplicate variable in scope |
| E0410 | missing return on some path |

Lexer codes: E0101 unexpected char, E0102 `&`/`|` suggestion, E0103 empty hex,
E0104 letter after number, E0105 unknown escape, E0106 unterminated string.
Parser codes: E0201–E0242 (statement, let/let type/`=`, expression, `)`, type,
`{`, `fn` inside block, unclosed block, call args, `for`, `print`, interpolation).
Codegen never reports errors.

### Diagnostics (`diag/`)
- `List.Format(color)` sorts errors by line/col, removes exact duplicates, finds
  the widest line-number gutter, clamps caret spans to the line, and prints:
  `error[CODE]: msg`, `--> file:line:col`, the source line, `^^^ help: ...`.
  With `color=true` it uses ANSI codes (red errors, cyan `-->`, blue gutter, green
  `help:`).
- `List.Count()` = errors after dedupe; `Summary(n, file, color)` prints
  `error: found N error(s) in <file>`.
- Colors only when the error writer is a terminal and `NO_COLOR` is unset.

### Codegen (`codegen/codegen.go`)
- Header comment, includes `<stdint.h>`, `<stdbool.h>`, `<stdio.h>`.
- Prototypes for all functions, then `int main(void)` with top-level statements and
  `return 0;`, then function definitions.
- Functions: `static <ret> <name>(<params>)`, empty params become `(void)`.
- Indent 4 spaces, one statement per line. User code compiles clean with
  `gcc -Wall -Wextra -O2`.
- Names that clash with C keywords or C library names get a `_st` suffix
  (`reservedNames` map, `cName()`). Variables and functions use the same map.
- Expressions are emitted with C precedence and minimal parentheses. Unary operands
  are emitted with `precUnary+1` so `-(-x)` and `!!x` get parentheses. `&&` children
  of `||` are wrapped in parentheses (gcc `-Wparentheses`).
- Casts: `(double)(x)` / `(int32_t)(x)`.
- `for i in a..b`: `for (int32_t i = a; i < b; i++)`.
- `print`: one `printf`. Text is escaped for C and `%` is doubled to `%%`.
  `i32` → `%d`, `f64` → `%g`, `bool` → `%s` with `(expr ? "true" : "false")`.
  A newline is always added. `print("")` becomes `printf("\n");`.
- Codegen tracks variable types in its own scope stack for print formatting only
  (`typeOf`). Integer output assumes `int32_t` matches `%d` (true on our targets).
- `*ast.BadExpr` emits `0 /* error */`.

### Known limitations (v0.1)
- A variable with the same name as a function hides the function in the C output.
- `-2147483648` is rejected: the literal `2147483648` is checked before unary minus.
- `for` range end is evaluated on every iteration (emitted directly in the C loop).
- Column positions inside `{...}` are approximate when the string has escapes before it.
- No `break`/`continue`, no `--color` flag. On Windows, Git Bash pipes are not
  terminals, so colors and the prompt appear only in cmd/PowerShell/Windows Terminal.
- Top-level variables are not visible inside functions.

---

## 6. Helpful Tooling & Dev Reference

- **Go:** 1.27.5 at `C:\Program Files\Go\bin\go.exe` (not on Git Bash PATH by default).
- **gcc:** 15.2.0 MinGW-W64 UCRT, on PATH. `clang` is not installed.
- `gcc -Wall -Wextra -O2 out.c -o out` — the exact command the compiler runs.
  `tests/` and `main_test.go` fail if gcc prints any warning.
- `gofmt -w .` and `go vet ./...`.
- `--emit-c`, `--tokens` for debugging.
- Golden tests: `tests/cases/name.st` + `name.out` (compiled and run) or `name.err`
  (exact error text, colors off), plus optional `name.c` (exact generated C).
  `STRIX_UPDATE=1 go test ./tests/` rewrites `.c`, `.err`, and `.out` when present.
- `main_test.go` / `main_prompt_test.go` test the CLI in-process with fake stdin;
  `run(args, stdin, stdinTTY, stdout, stderr)`.
- git: commit and push every change. Remote `origin` = `https://github.com/snokfr/strix`.

---

## 7. Error Log & Lessons Learned

Format: date | what broke | root cause | rule to prevent it.

| Date | What broke | Root cause | Rule |
|------|------------|------------|------|
| 2026-12-25 | `go: command not found` in Git Bash | Go was not installed, and Git Bash PATH has no Go | Use `"/c/Program Files/Go/bin/go.exe"` in Git Bash |
| 2026-12-25 | `strixc` and the test suite hung forever on every file (test timed out in `parseProgram`) | `LexAt` broke out before appending the `EOF` token, so the parser's `EOF` check was never true and `parseProgram` looped | Always append the EOF token in `Lex`. Every parse loop must consume or stop on a token |
| 2026-12-25 | `gcc` warning `suggest parentheses around '&&' within '||'` failed the golden test | Codegen emitted `a && b || c` without parentheses | Wrap `&&` children of `||` in parentheses in codegen |
| 2026-12-25 | Panic `nil pointer dereference` in `checkIf` on a file with a parse error | `return p.parseIf()` turned a nil `*ast.IfStmt` into a non-nil `ast.Stmt` (typed nil) | Check `ptr != nil` before returning a concrete pointer as an interface; same for `st.Else` |
| 2026-12-25 | `print("literal braces: \{not code\}")` was parsed as interpolation | The lexer decoded `\{` to `{` too early, so the parser lost the difference between literal and interpolation | Keep `STRING` tokens raw; decode escapes in the parser (`parseStringParts`) |
| 2026-12-25 | One `@` in the source gave two errors: E0101 plus `undefined name @` | Bad characters became `IDENT` tokens and reached the checker | Bad characters produce `BAD` tokens; parser skips them without a new error |
| 2026-12-25 | Build-anyway prompt showed in tests where stdin was `NUL` | On Windows, `os.DevNull` has `ModeCharDevice`, so the terminal check passed | Use `syscall.GetConsoleMode` on Windows and treat `NUL` as not a terminal (`tty_windows.go`) |

---

## 8. Roadmap / Next Steps

v0.1:
- [x] Go installed, `go.mod`, CLI (`-o`, `--emit-c`, `--tokens`, `--help`)
- [x] `diag/`: all errors collected, colored terminal output, summary, build-anyway prompt
- [x] `lexer/`: tokens with line/column, bad characters reported and scanning continues
- [x] `ast/`: all v0.1 nodes
- [x] `parser/`: statements, Pratt expressions, functions, `for`, interpolation, recovery
- [x] `check/`: names, types, `mut`, returns, calls — all errors at once
- [x] `codegen/`: readable, warning-free C
- [x] `tests/`: golden C, compiled output, error output, CLI and prompt tests
- [x] `examples/`: hello, loop, fib, math

Next (v0.2+), in suggested order:
- [ ] `break` and `continue` in `while` / `for`
- [ ] `struct` declarations, fields, field access
- [ ] `str` variables and `str` concatenation
- [ ] arrays
- [ ] `i64`, `u32`, `u64`
- [ ] `else` without braces? (style question — ask first)
- [ ] `--color=always|never|auto` flag for terminals and pipes
- [ ] `--help` shows version; `strixc --version`
- [ ] Multiple files and `.h` output (split functions into headers)
- [ ] Better `{...}` column positions after escapes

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

# Strix v0.1 — Plan (approved 2026-12-25)

Status: **approved and starting.** Each step ends with a test, a commit, and a push.

## Goal

A `.st` file with whole-number, decimal, and `bool` variables, `let` + `mut` reassignment, functions,
math, comparisons, `if`/`else if`/`else`, `while`, `for i in start..end`, and `print`
transpiles to clean C, compiles with `gcc -Wall -Wextra -O2`, and runs.
All errors are collected and shown together with source lines.

## Scope (v0.1)

- Types: whole numbers, decimal numbers, `bool`. `str` literals only, inside `print`.
- `let name: type = expr` and `let mut name: type = expr`. A type is always required.
- Reassignment `name = expr` on `mut` variables only.
- Operators: `+ - * / %`, unary `-`, comparisons `== != < <= > >=`, logic `&& || !`.
- Casts between whole numbers and decimal numbers, and `i32(x)`. No implicit casts between whole and decimal numbers.
- Literals: decimal ints, hex ints (`0xFF`), floats, `true`/`false`.
- Blocks `{ }`, `if` / `else if` / `else`, `while`, `for i in 0..10` (`i` is `i32`,
  read-only, end exclusive).
- Functions: `fn name(a: i32) -> i32 { ... }` with `return`. No `-> type` means void.
  Top-level statements run in `main`.
- `print("text {expr} ...")`, one line per call.
- `//` line comments.
- CLI: `strixc file.st -o out`, `--emit-c`, `--tokens`.

Out of scope for v0.1: structs, arrays, `str` variables, `i64`/`u32`, `break`/`continue`,
multiple files/headers, optimizer, `--help` text polish, `--yes` flag.

## Error reporting (confirmed)

- Collect all errors in one list. Never stop at the first error.
- Lexer keeps scanning. Parser recovers at the next newline or `}`. Checker keeps checking.
- Print each error with `--> file:line:col`, the source line, `^` marks, a `help:` note,
  then a summary: `error: found 3 errors in examples/loop.st`.
- Colors only when the output is a terminal.
- If C can still be generated, ask `Errors were found. Build anyway? [y/N]`.
  Default is N. No `--yes` flag. If stdin is not a terminal, do not ask: exit 1.

## Steps (each step ends with a test, a commit, and a push)

1. **Install Go** and verify `go version`.
2. **Repo skeleton** — `go.mod` (`module strix`), `main.go` with CLI flags.
3. **Diagnostics** (`diag/`) — error list, pretty printer, summary, prompt.
4. **Lexer** (`lexer/`) — tokens with line/column; newlines end statements; bad characters
   produce errors and scanning continues.
5. **AST** (`ast/`) — node types from `AGENT.md`.
6. **Parser** (`parser/`) — recursive descent + Pratt; recovery at newline or `}`.
7. **Checker** (`check/`) — names, types, `mut`, `return`, calls; collects all errors.
8. **C codegen** (`codegen/`) — indented C, function prototypes, `int main(void)`.
9. **End-to-end tests** (`tests/e2e_test.go`) — lex, parse, check, emit C, compile with
   `gcc -Wall -Wextra -O2`, run, compare output. Error cases compare `.err` text.
10. **Examples** (`examples/`) — `hello.st`, `loop.st`, `fib.st`, `math.st`.
11. **Docs** — update `AGENT.md`.

## Verification

- `go build -o strixc .`
- `go vet ./...`
- `go test ./...` — unit tests + golden C + compiled binary output + error output
- Manual check: `./strixc examples/loop.st --emit-c` is readable and indented

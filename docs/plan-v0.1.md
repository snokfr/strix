# Strix v0.1 — Plan

Status: **draft, waiting for approval.** No compiler code will be written before approval.

## Goal

One working vertical slice: a `.st` file with `i32`/`f64`/`bool`/`str` variables,
`let` + `mut` reassignment, math, comparisons, `if`/`else`, `while`, and `print`
transpiles to clean C, compiles with `gcc -Wall -Wextra -O2`, and runs.
Errors are collected across all stages and shown together, with source lines.

## Scope

In scope:
- Types: `i32`, `f64`, `bool`, `str` (string literals only).
- `let name: type = expr` and `let mut name: type = expr`. A type is always required.
- Reassignment `name = expr` on `mut` variables only.
- Operators: `+ - * / %`, unary `-`, comparisons `== != < <= > >=`.
- Blocks `{ }`, `if` / `else`, `while`.
- `print("text {expr} ...")` with interpolation, one line per call.
- `//` line comments.
- CLI: `strixc file.st -o out`, `--emit-c`, `--tokens`, `--yes`.

Out of scope for v0.1 (planned later):
- Functions, structs, arrays, `for`, type inference, `str` variables and concatenation,
  multiple files, headers, optimizer.

## Error reporting (confirmed)

- The compiler never stops at the first error. It collects all errors in one list.
- Lexer, parser, and checker all keep going after an error.
  - Parser recovers at the next newline or `}`.
  - Checker keeps checking every statement.
- After all stages, print all errors in source order:
  ```
  error[E0301]: cannot reassign `limit`: it is not declared `mut`
   --> examples/loop.st:7:5
    |
  7 |     limit = 10
    |     ^^^^^ help: declare it as `let mut limit: i32 = 5`
  ```
  and a summary: `error: found 3 errors in examples/loop.st`.
- Colors only when the output is a terminal.
- If C can still be generated, ask `Errors were found. Build anyway? [y/N]`.
  - `--yes` skips the prompt for scripts and tests.
  - If C cannot be generated, do not ask. Exit with code 1.

## Steps (each step ends with a test, and a commit)

1. **Repo skeleton** — `go.mod` (`module strix`), `main.go` with CLI flags.
   Test: `go build` works; `strixc --help` prints usage.
2. **Diagnostics** (`diag/`) — error list, pretty printer with source lines,
   carets, help notes, colors, summary, build-anyway prompt.
   Test: printer output for a sample error list.
3. **Lexer** (`lexer/lexer.go`, `lexer/token.go`) — scan text to tokens with
   `Line`/`Column`. Newlines end statements. Bad characters produce an error and
   scanning continues. Test: token dump table test + bad character test.
4. **AST** (`ast/ast.go`, `ast/expr.go`, `ast/stmt.go`) — node types from `AGENT.md`,
   every node has `Pos{Line, Column}`.
5. **Parser** (`parser/parser.go`, `parser/expr.go`) — recursive descent for statements,
   Pratt for expressions. Recovery at newline or `}`. Test: parse the example program;
   a file with 3 different errors reports all 3.
6. **Checker** (`check/check.go`) — undefined names, type rules, `mut` rule. Collects
   all errors. Test: file with multiple semantic errors reports all.
7. **C codegen** (`codegen/codegen.go`) — emit indented C with `int main(void)`,
   `printf` calls, `bool` printing helper. Test: golden compare `.c` text.
8. **End-to-end tests** (`tests/e2e_test.go`) — for each case: lex, parse, check, emit C,
   compile with `gcc -Wall -Wextra -O2`, run, compare stdout with `name.out`.
   Skip the compile step with a clear message if `gcc` is missing.
9. **Examples** (`examples/`) — `hello.st`, `loop.st`, `math.st`; all covered by tests.
10. **Docs** — update `AGENT.md` (status, lessons learned, roadmap ticks).

## Decisions confirmed

1. `let` requires a type: `let x: i32 = 1`. No inference.
2. `mut` keyword for reassignment: `let mut x: i32 = 0`. No `mut` -> error.
3. No semicolons. A newline ends a statement. `{ }` is a block.
4. `print` takes one string, replaces `{expr}` with the value, always adds a newline.
5. All errors are listed with source lines. Ask before building anyway.
6. `gcc` is installed and used for the end-to-end tests.

## Open questions

See section "Open questions" in `AGENT.md` (Q1–Q13). Answers change the scope above.

## Files to create

```
go.mod
main.go
diag/diag.go
diag/printer.go
lexer/token.go
lexer/lexer.go
lexer/lexer_test.go
ast/ast.go
ast/expr.go
ast/stmt.go
parser/parser.go
parser/expr.go
parser/parser_test.go
check/check.go
check/check_test.go
codegen/codegen.go
codegen/codegen_test.go
tests/e2e_test.go
tests/cases/*.st  (with expected .c, .out, or .err)
examples/*.st
```

## Verification

- `go build -o strixc .`
- `go vet ./...`
- `go test ./...` — unit tests + golden C + compiled binary output + error output
- Manual check: `./strixc examples/loop.st --emit-c` is readable and indented

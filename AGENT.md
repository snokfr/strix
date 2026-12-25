# AGENT.md — Strix Project Memory

This file is the living memory of the Strix project. Check it before debugging.
Update it after every feature, architecture change, bug fix, or decision.
**Every change must be committed to git and pushed.** Do not leave work uncommitted.

---

## 1. Project Overview & Current Status

**Strix** is a small, fast, low-level programming language with clean, Python-style syntax.
Source files use the `.st` extension.

- **Compiler host language:** Go 1.27.5 (`C:\Program Files\Go\bin\go.exe`)
- **Backend:** Transpile `.st` to readable C, then compile with `gcc` 15.2.0 (MinGW-w64) and `-lm`.
- **Current version:** `v0.9` (`strixc --version` prints `strixc 0.9.0`; C header says v0.9)
- **Repository:** `main` branch, public GitHub repo `https://github.com/snokfr/strix`
- **User docs:** `README.md` (front page) and `docs/GUIDE.md` (full syntax guide + build system, simple English, every example tested).
- **Easy build:** run `build.cmd` (finds Go, runs `go build -o strixc.exe .`).
- **What works now (v0.9):**
  - Python-style variables: `x = 1` (type inferred), `x: i32 = 1` (explicit type), `x = 2` / `x += 1` (change), `const PI = 3.14` (cannot change). No `let`, no `mut`.
  - Types: `i32`, `i64`, `f64`, `bool`, `str`, fixed-size arrays `[T]`, structs.
  - Functions `fn name(a: i32, b: i32) -> i32 { ... }`, `return`; void when no `-> type`.
  - `if` / `else if` / `else`, `while`, `for i in a..b`, `for i in a..=b`, `for item in array`.
  - `break`, `continue` (only inside loops).
  - Operators `+ - * / %`, unary `- !`, `== != < <= > >=`, `&& ||`; compound `+= -= *= /= %=`.
  - Casts `i32(x)`, `i64(x)`, `f64(x)`. Integer literals adapt to `i64` where an `i64` is expected.
  - Strings: `+` join, `== !=`, `.len`, `+=`, `print("text {expr}")` and `print(value)`.
  - Arrays: literals `[1, 2, 3]`, `.len`, `a[i]`, `a[i] = v`, `a[i] += v`, `for x in a`.
  - Structs: `struct Point { x: i32, y: i32 }`, `Point { x: 1, y: 2 }`, `p.x`, nested structs, copied on assign.
  - Built-ins: `abs`, `min`, `max` (i32/i64/f64), `sqrt` (f64).
  - `//` comments, hex literals (`0xFF`), float literals.
  - All errors collected and shown together with file, line, column, source line, `^` marks, `help:` note, count. Colors in a real terminal. Build-anyway prompt `[y/N]` for checker-only errors.
  - CLI: `-o`, `--emit-c`, `--tokens`, `--version`, `--help`.
  - Tests: e2e golden tests (compiled and run with gcc, warning-free), CLI tests, prompt tests, lexer and diag tests.
- **Next step:** see Roadmap. Nothing is in progress.

### Confirmed decisions
Original v0.1 decisions (1–17) still hold unless a later decision changes them:
1. Type inference is on now (decision 18); explicit types are optional. 2. No `mut`; mutability is the default, `const` is immutable. 3. No semicolons; a newline ends a statement. 4. `print("text {x}")` adds a newline; also `print(value)`. 5. Never stop at the first error; show all; ask `Build anyway? [y/N]` when C can still be made. 6. gcc builds the generated C in tests; skip with a message if gcc is missing. 7. Functions with `fn`; top-level statements run in `main`. 8. `for i in a..b` is `i32`, end exclusive; `..=` inclusive added in v0.9. 9. `str` values now exist (changed in v0.9); literals inside `{...}` cannot contain quotes. 10. Structs exist since v0.9. 11. `i32`, `i64`, `f64`; decimal and hex. 12. Casts `i32(x)`, `i64(x)`, `f64(x)`; no implicit casts, except an integer literal adapting to `i64`. 13. `//` only. 14. `else if` chains. 15. Prompt default `N`, no `--yes`. 16. Colors only in a terminal. 17. Public repo.

v0.9 decisions (user request, 2026-12-25):
| # | Decision |
|---|----------|
| 18 | **Variables are Python-style.** `x = 1` creates a variable and infers its type. `x = 2` reassigns it. `x: i32 = 1` declares with an explicit type. `let` and `mut` are removed; the parser gives a friendly hint if they are used. |
| 19 | `const NAME = value` (and `const NAME: type = value`) makes a constant. Assigning to a constant is E0301. |
| 20 | Block scope: `x = ...` in an inner block reassigns an outer `x` if one exists. `x: type = ...` always makes a new variable in the current block (shadowing); same-block redeclaration is E0403. |
| 21 | Function parameters are normal mutable variables. `for` loop variables are read-only. |
| 22 | Integer literal rule: a plain integer literal becomes `i64` when it does not fit `i32`, and it adapts to an expected `i64` target (annotation, assignment, binary op with an i64 side, function arg, return, struct field, array item, min/max). Otherwise an integer literal is `i32`. |
| 23 | `%` works only on `i32`/`i64` (error E0319 on `f64`). `/` on integers cuts off the decimal part. |
| 24 | Str: `+` joins (allocates, never freed — documented), `== !=` by text, `.len`, `+=`. |
| 25 | Arrays are fixed-size, one type per array, no array parameters/returns, no whole-array copy (`b = a` is E0306), no bounds check, index must be `i32`. |
| 26 | Structs: top-level declarations, all fields required in a value, named fields, nested structs allowed, no cycles by value, no arrays as fields, no printing/`==` of structs. Struct literals are not allowed in `if`/`while`/`for` headers (parser `noStructLit` flag) because `{` starts the body. |
| 27 | Built-ins: `abs(x)`, `min(a, b)`, `max(a, b)` on i32/i64/f64; `sqrt(x)` on f64. Built-in names cannot be used for functions or structs. |
| 28 | Compiler version is `0.9.0`; `--version` flag added; gcc is called with `-lm`. |
| 29 | Docs: `docs/GUIDE.md` (simple English syntax + build system), `README.md`, and `build.cmd` for one-step Windows builds. |

### Open questions (asked 2026-12-25, waiting for answers)
- **Q1. Functions in v0.1?** Addressed: functions exist since v0.1 and v0.9. No open question left here.
- **Q2. `for` loop?** Addressed: `..`, `..=`, and `for item in array` exist. No open question left here.
- **Q3. String variables?** Addressed: `str` values exist since v0.9. Open: should strings are freed automatically in v1.0?
- **Q4. Structs?** Addressed: exist since v0.9.
- **Q5. Type size/literals:** `i32`, `i64`, `f64` now; open: `u32`/`u64`/`f32` in v1.0?
- **Q6. Casting:** `f64(x)`, `i32(x)`, `i64(x)` exist.
- **Q7. Comments:** `//` only; open: add `/* ... */`?
- **Q8. `else if`:** works.
- **Q9. Constants:** `const` exists since v0.9.
- **Q10. Build-anyway prompt:** default `N`, no `--yes` flag; open: keep or add `--yes` for CI?
- **Q11. Install Go now?** Addressed: Go 1.27.5 is installed.
- **Q12. GitHub:** public.
- **Q13. Terminal output:** ANSI colors in a real terminal only; open: add `--color=always|never|auto`?
- **Q14 (new).** Should `break`/`continue` in v1.0 also work in `for` loops with `else`? (No such syntax yet.)

---

## 2. Directory Map

```
strix/
├── go.mod                 # module strix, go 1.27.5
├── main.go                # CLI: strixc <file.st> [-o name] [--emit-c] [--tokens] [--version] [--help]
├── tty_windows.go         # isTerminal for Windows (GetConsoleMode; NUL is not a tty)
├── tty_unix.go            # isTerminal for other systems
├── main_test.go           # CLI tests: usage, --version, --emit-c, --tokens, compile+run, no-tty errors
├── main_prompt_test.go    # build-anyway prompt tests (n, Enter, no, empty, y)
├── build.cmd              # Windows one-step build: finds Go, runs go build -o strixc.exe .
├── README.md              # short front page (quick start + links)
├── AGENT.md               # Project memory (this file)
├── .gitignore             # Ignores strixc, *.exe, temp files
├── docs/
│   ├── GUIDE.md           # full v0.9 user guide: syntax, examples, build system, troubleshooting
│   └── plan-v0.1.md       # old v0.1 plan (historical)
├── lexer/
│   ├── token.go           # Kind, Token, keyword table (let/mut are NOT keywords), Describe
│   ├── lexer.go           # Lex / LexAt; raw STRING text; BAD tokens; never stops at an error
│   └── lexer_test.go
├── ast/
│   ├── ast.go             # Type (Kind/Elem/Len/Name), Program, FnDecl, StructDecl, PosOf
│   ├── expr.go            # expression nodes incl. IndexExpr, FieldExpr, ArrayLitExpr, StructLitExpr
│   └── stmt.go            # statement nodes incl. DeclStmt, ForRangeStmt, ForEachStmt, Break/Continue
├── parser/
│   ├── parser.go          # statements, structs, functions, blocks, interpolation, error recovery
│   └── expr.go            # Pratt expressions, postfix `.`/`[]`, array/struct literals, casts
├── check/
│   └── check.go           # all semantic checks, collects every error
├── diag/
│   ├── diag.go            # Pos, Diag, List, Format, Summary
│   └── diag_test.go
├── codegen/
│   └── codegen.go         # AST -> readable C, helpers only when used, v0.9 header
├── driver/
│   └── driver.go          # Run(): lex -> parse -> check -> codegen, CanBuild rule
├── examples/              # hello, loop, fib, math, strings, arrays, structs, logic, break_continue
└── tests/
    ├── e2e_test.go        # per tests/cases/*.st: golden C, compile+run, or golden errors
    └── cases/             # 19 cases: hello, arith, control, fib, print_fmt, break_continue, ranges,
                           # arrays, structs, strings, builtins, numbers64, compound, constants, shadow,
                           # errors_semantic, errors_parse, errors_break, errors_structs (+ .out/.c/.err)
```

---

## 3. Language Specification (v0.9)

Keywords: `fn return if else while for in break continue print const struct true false i32 i64 f64 bool str`
(`let` and `mut` are NOT keywords; using them gives hint E0250.)

### Variables
```strix
x = 5              // new variable, type i32 (inferred)
x = x + 1          // change it
x += 1             // same thing
price: f64 = 10.0  // explicit type
const PI = 3.14    // constant: PI = 3 is error E0301
```
- `name = value` with a new name creates the variable in the current block (type = type of value).
- `name = value` with an existing name reassigns it; the type must stay the same.
- `name: type = value` always declares a new variable in the current block. Same-block duplicate: E0403. Inner blocks may shadow an outer name.
- `const NAME [ : type ] = value` declares a constant.
- Types: `i32`, `i64`, `f64`, `bool`, `str`, `[T]` (array annotation; length from value), struct name.
- Integer literal: `i32` if it fits (max 2147483647), else `i64`. A literal adapts to `i64` in i64 contexts. Casts: `i32(x)`, `i64(x)`, `f64(x)` (numbers only; any numeric direction).
- No mixing i32/i64/f64 in one expression: convert with a cast.

### Precedence (low to high)
`||` → `&&` → `== !=` → `< <= > >=` → `+ -` → `* / %` → unary `- !` → postfix `f(x)`, `x[i]`, `x.f`, `x.len` → literals.
- `+` on numbers adds; on two `str` joins. `- * /` numbers of the same type. `%` only `i32`/`i64`.
- `< <= > >=` numbers of the same type → `bool`. `== !=` need the same primitive type (`str` compares text); structs and arrays cannot be compared.
- `&& || !` on `bool`.

### Statements
- `x = v`, `x += v` (and `-= *= /= %=`), `p.x = v`, `p.x += v`, `a[i] = v`, `a[i] += v`
- `name: type = value`, `const NAME = value`
- `if c { } else if c { } else { }` — condition must be `bool`
- `while c { }`
- `for i in a..b { }` (`i` from `a`, stops before `b`), `for i in a..=b { }` (includes `b`), end/start must be `i32`
- `for item in arr { }` — `item` is a read-only copy of each array item
- `break`, `continue` — only inside `while`/`for` (E0335/E0336); `for` variables are read-only (E0301)
- `return expr` / `return`
- `print("text {expr} ...")`, `print(value)`, expression statement, `{ ... }` block

### Functions
```strix
fn add(a: i32, b: i32) -> i32 {
    return a + b
}
fn greet(name: str) {
    print("hi {name}")
}
```
- Top-level only. Params need types; return type optional (none = void). Params are mutable variables.
- Return type needs a return on every path (E0410): last statement is `return`, or `if/else` where both branches always return. Loops do not count as always returning.
- Functions see only params and locals, not top-level variables. Prototypes are emitted, so call order does not matter.
- No array params or returns yet (E0414). Struct params/returns work.

### Structs
```strix
struct Point {
    x: i32
    y: i32
}
p = Point { x: 1, y: 2 }
p.x = 10
```
- Top-level only; newline or comma between fields; at least one field (E0412); duplicate field E0407; duplicate struct E0404.
- Fields: scalars or other structs; no arrays yet (E0413); no direct or indirect self-containment (E0405).
- Struct value needs every field exactly once (missing E0409, duplicate E0408, unknown field E0327). `q = p` copies.
- No struct literals directly in `if`/`while`/`for` headers; assign to a variable first.
- No printing/`==` on structs; print/compare fields.

### Arrays
```strix
nums = [10, 20, 30]
nums[1] = 25
nums[2] += 5
print(nums.len)      // 3 (i32)
for n in nums { print(n) }
```
- All items must have the same type (E0330); `[]` is E0329. `nums: [i32] = [1, 2]` checks the item type.
- Index must be `i32` (E0326). No bounds check. No whole-array copy/assign (E0306). No array params/returns.
- `.len` on an array is a constant; on `str` it is `strlen` at run time. `.len` cannot be assigned (E0307).

### Strings
- Raw token text keeps escapes; the parser decodes: `\n \t \r \" \' \\ \{ \}` (E0105 for unknown).
- Interpolation `{expr}` only in `print("...")`; `\{` and `\}` are literal braces; `{}` is E0241; missing `}` is E0240; extra tokens inside `{...}` E0242.
- A string inside `{...}` cannot contain quote marks (the outer string ends at the first quote).
- `print("...")` needs a plain string literal. To print a message plus a str value, use `print("Hello, {name}")` or `print(name)`.
- `str` values: `+` join (helper `strix_str_concat`, memory is not freed), `==`/`!=` via `strcmp`, `.len` via `strlen`, `+=`. Other `str` relations (`<`, `*` ...) are errors.

### Built-ins
`abs(x)` → same numeric type; `min(a, b)`, `max(a, b)` → same numeric type (both args same type; integer literal adapts to i64); `sqrt(x)` → `f64`, needs `f64`.

### Example program
```strix
fn fib(n: i32) -> i32 {
    a = 0
    b = 1
    i = 0
    while i < n {
        t = a + b
        a = b
        b = t
        i += 1
    }
    return a
}

for i in 0..5 {
    print("{i} -> {fib(i)}")
}
```
Output: `0 -> 0`, `1 -> 1`, `2 -> 1`, `3 -> 2`, `4 -> 3`.

---

## 4. Build, Run & Test Commands

`go` is at `C:\Program Files\Go\bin\go.exe`. In Git Bash, use the full path or
`export PATH="$PATH:/c/Program Files/Go/bin"`. On cmd/PowerShell, `build.cmd` finds Go itself.

```bash
# One-step build on Windows (cmd or PowerShell, in the repo folder)
build.cmd

# Build the compiler manually
"/c/Program Files/Go/bin/go.exe" build -o strixc.exe .

# Version and help
./strixc.exe --version          # strixc 0.9.0
./strixc.exe --help

# Compile and run a .st file
./strixc.exe examples/fib.st -o fib_demo
./fib_demo.exe

# Show generated C only
./strixc.exe examples/loop.st --emit-c

# Dump tokens
./strixc.exe examples/loop.st --tokens

# All tests (unit + golden C + compiled output + CLI + prompt)
"/c/Program Files/Go/bin/go.exe" test ./... -timeout 180s

# Rewrite golden files (tests/cases/*.c) after an intended codegen change
STRIX_UPDATE=1 "/c/Program Files/Go/bin/go.exe" test ./tests/

# Format and vet
"/c/Program Files/Go/bin/gofmt.exe" -w .
"/c/Program Files/Go/bin/go.exe" vet ./...
```

`strixc` runs: `gcc -Wall -Wextra -O2 <temp>/out.c -o <out> -lm`.

---

## 5. Architecture & Coding Conventions

### Pipeline (`driver/driver.go`)
`lexer.Lex` → `parser.Parse` → `check.Check` → (if `CanBuild`) `codegen.Generate`.
Every stage appends to one `*diag.List`. No stage stops at the first error.
`CanBuild` = no lex/parse errors AND at least one struct, function, or statement.
Checker errors only → C is generated → prompt `Build anyway? [y/N]`.
Any lex/parse error → no C, no prompt, exit 1.

### Types (`ast/ast.go`)
`Type{Kind, Elem *Type, Len int, Name string}` with `I32Type`, `I64Type`, `F64Type`, `BoolType`,
`StrType`, `VoidType`, `InvalidType`, `ArrayOf(elem, n)`, `NamedType(name)`.
Array `Len == 0` in an annotation means "take the length from the value". Methods: `String()`,
`IsInt()`, `IsFloat()`, `IsNumber()`, `IsPrimitive()`, `Equal()`. Never compare `Type` with `==`.

### Lexer
- `STRING` tokens keep raw text between quotes (escapes decoded later by the parser). This is what separates `\{` from `{`.
- `BAD` tokens mark bad characters already reported; the parser skips them silently.
- `Lex` always appends `EOF`. `LexAt` gives interpolation snippets their real columns.
- Operators: `..`, `..=`, `+= -= *= /= %=`, `.`, `->`, `[ ]`, `&&`, `||`.

### Parser
- Statements: recursive descent. Expressions: Pratt. Postfix loop handles `.field`, `.len`, `[index]`.
- `x = ...` / `x += ...` / `p.x = ...` / `a[i] = ...` all parse as `AssignStmt{Target, Op, Value}`.
  `x: type = ...` and `const NAME = ...` parse as `DeclStmt`.
- `noStructLit` flag is true while parsing `if`/`while`/`for` header expressions, so `{` after a name starts the body.
- Error recovery: `p.bad = true`, return `*ast.BadExpr`, `endStmt()` calls `recover()` (skips to newline; stops before `}`/`EOF`).
- Top-level `}` (stray): reported E0222 and consumed; the parse loop also has a "must move forward" guard.
- `else` may be on the next line after `}` (lookahead with restore).
- Typed nil guard: check `!= nil` before returning a concrete pointer (`*ast.IfStmt`) as an interface.
- `parsePrint` accepts `print("...")` (string with `{expr}` parts) or `print(expr)`.
- `let`/`mut` hints: `let x ...` → E0250; `mut x ...` → E0250.

### Checker (`check/check.go`)
Passes: collect structs → resolve struct fields → struct cycle check → collect functions →
check each function → check top-level statements in `main` scope.
`checkValue` rejects `void`. `checkValueExpect(e, want)` lets an integer literal become `i64`.
`checkLValue` handles assignment targets (constants → E0301, loop vars → E0301, `.len` → E0307).
`checkBinaryTypes(pos, op, lt, rt)` is shared by binary expressions and compound assignments.

| Code | Meaning |
|------|---------|
| E0300 | undefined name (or a struct name used as a value) |
| E0301 | assign to a constant or a `for` loop variable |
| E0302 | wrong type: declaration, struct field, array item |
| E0303 | wrong type: assignment / compound assignment |
| E0304 | cannot assign to this expression |
| E0306 | whole-array copy/assign, or array shadow without literal |
| E0307 | `.len` cannot be assigned |
| E0310 | number too big for i64 (parser) |
| E0311 / E0312 | bad operand for unary `-` / `!` |
| E0313 / E0314 | bad operand / mixed types in arithmetic (`+` also joins two str) |
| E0315 / E0316 | bad comparison operand type / comparison type mismatch |
| E0317 | `&&` or `||` with a non-bool |
| E0318 | cast of a non-number |
| E0319 | `%` with a non-integer (for example f64) |
| E0320 | `if`/`while` condition is not bool |
| E0321 / E0322 | `for` range start / end is not i32 |
| E0323 | `for x in ...` over a non-array |
| E0325 / E0326 | index a non-array / index is not i32 |
| E0327 | unknown field (struct, array, str, scalar) |
| E0329 / E0330 | empty array literal / array item type mismatch |
| E0330–E0333 (return) | E0330 return outside fn, E0331 bare return in typed fn, E0332 value in void fn, E0333 wrong return type |
| E0335 / E0336 | break / continue outside a loop |
| E0340 | cannot print an array or struct |
| E0341 | expression has no value (void) |
| E0350–E0354 | unknown function, wrong arg count, wrong arg type, builtin type, builtin mix |
| E0401–E0409 | duplicate function/builtin/struct clash, duplicate param, duplicate variable, duplicate struct, cycle, unknown struct, duplicate field, duplicate field in value, missing field |
| E0410 | missing return on some path |
| E0412–E0414 | struct needs a field, field cannot be an array, no array params/returns |

Lexer: E0101–E0106 (bad char, `&`/`|` hint, empty hex, letter after number, unknown escape, unterminated string).
Parser: E0201–E0254 (statements, let/const/decl syntax, expressions, calls, `for`, `print`, interpolation, struct syntax, `let`/`mut` hints).

### Diagnostics (`diag/`)
Deterministic output: errors sorted by line/col, exact duplicates removed, caret spans clamped to the line,
gutter width from the biggest line number. `Format(color)` prints `error[CODE]: msg`, `--> file:line:col`,
source line, `^^^ help: ...`. `Summary(n, file, color)`. Colors only when the writer is a real terminal and
`NO_COLOR` is unset.

### Codegen (`codegen/codegen.go`)
- Header comment `// Generated by Strix v0.9 from <file>. Do not edit by hand.`, includes stdint/stdbool/stdio/string/stdlib/math.
- Struct types are emitted as `typedef struct Name { ... } Name;` in dependency order (contained structs first).
- Helpers are emitted only when used (no unused-function warnings): `strix_str_concat`, `strix_min_i32/i64/f64`, `strix_max_i32/i64/f64` (`static inline`).
- Function prototypes, then `int main(void)` with top-level statements and `return 0;`, then function bodies. 4-space indent.
- C names that clash with C keywords/library names get `_st` (`reservedNames`; includes `abs`, `sqrt`, `printf`, `main`, ...).
- Declarations: `int32_t x = ...;`, `int64_t`, `double`, `bool`, `const char *`, `Point`, arrays `int32_t a[3] = {...};`.
- `x = v` with a new name in codegen's own scope stack emits a declaration (mirrors the checker).
- Struct literals: `(Point){ .x = 1, .y = 2 }`. Array literals: `(int32_t[]){1, 2, 3}` in expressions, `{1, 2, 3}` in declarations.
- `for i in a..b`: `for (int32_t i = a; i < b; i++)`; `..=` uses `<=`. `for x in arr`: `for (int32_t __iN = 0; __iN < len; __iN++) { T x = arr[__iN]; ... }`.
- `break;` / `continue;`; compound assignment `x += 1;`; `str` `+=` uses `strix_str_concat`.
- Expressions use C precedence with minimal parentheses. Unary operand gets `precUnary+1`. `&&` children of `||` are wrapped. Precedence-model caveat: calls/casts/index/field emit as text and are safe as atoms.
- `str` `==`/`!=`: `strcmp(a, b) == 0` / `!= 0`. `str` `+`: `strix_str_concat(a, b)`.
- `.len`: constant literal for arrays, `(int32_t)strlen(x)` for `str`.
- Built-ins: `abs` → `abs`/`llabs`/`fabs`; `sqrt` → `sqrt`; `min`/`max` → helper with kind chosen from both argument types (i64 if either is i64, else f64 if either is f64, else i32).
- `print`: one `printf`. Text escapes for C and doubles `%`. i32 `%d`, i64 `%lld` with `(long long)(x)`, f64 `%g`, bool `%s` with `(x ? "true" : "false")`, str `%s`. Always `\n`. `print(value)` uses the same rules.
- `typeOf` mirrors the checker on well-typed programs (used for declarations, printing, helpers, `.len`). `IntLit` is i64 when > 2147483647; array literal element type = first non-literal item's type, or i64 if a literal is too big, else i32.
- gcc is called with `-Wall -Wextra -O2 ... -lm`.

### Known limitations (v0.9)
- Strings made with `+` are never freed (documented). No automatic memory management.
- A string inside `{...}` interpolation cannot contain quote marks.
- `print("..." + x)` is not allowed: use `{x}` or join into a variable first.
- Struct literals are not allowed directly in `if`/`while`/`for` headers.
- No array parameters/returns, no whole-array copies, no arrays as struct fields, no nested arrays, no bounds checks.
- No `u32`/`u64`/`f32`; no `for ... step`; no `switch`/`match`; no maps, tuples, closures, generics, modules, or multiple files.
- Loop variables and constants cannot be assigned; everything else (including params) can.
- `while true { return 1 }` still needs a `return` after the loop (the "always returns" check does not look at conditions).
- A variable with the same name as a function hides the function in the C output.
- `-2147483648` becomes `i64` (the literal is checked before unary minus).
- Top-level variables are not visible inside functions.
- Colors and the build prompt need a real console on Windows: cmd, PowerShell, or Windows Terminal. Git Bash pipes count as non-terminals.

---

## 6. Helpful Tooling & Dev Reference

- **Go:** 1.27.5 at `C:\Program Files\Go\bin\go.exe` (not on Git Bash PATH by default).
- **gcc:** 15.2.0 MinGW-w64 UCRT on PATH; `clang` is not installed. `-lm` works for `sqrt`.
- `gofmt -w .` (`/c/Program Files/Go/bin/gofmt.exe`), `go vet ./...`.
- `build.cmd` = one-step compiler build on Windows (cmd/PowerShell). CRLF line endings.
- Golden tests: `tests/cases/name.st` + `name.out` (compiled, run, output compared; gcc must print no warnings)
  or `name.err` (exact error text, colors off), plus optional `name.c` (exact generated C).
  `STRIX_UPDATE=1 go test ./tests/` rewrites `.c` (and `.err` for error cases) — then read the diff!
- `main_test.go` / `main_prompt_test.go` test the CLI in-process: `run(args, stdin, stdinTTY, stdout, stderr)`.
- Docs: `docs/GUIDE.md` examples were all compiled and run with the real `strixc.exe`; keep them true when changing the language.
- git: commit and push every change. Remote `origin` = `https://github.com/snokfr/strix`.

---

## 7. Error Log & Lessons Learned

Format: date | what broke | root cause | rule to prevent it.

| Date | What broke | Root cause | Rule |
|------|------------|------------|------|
| 2026-12-25 | `go: command not found` in Git Bash | Go was not installed, and Git Bash PATH has no Go | Use `"/c/Program Files/Go/bin/go.exe"` in Git Bash |
| 2026-12-25 | `strixc` and tests hung forever on every file (timeout in `parseProgram`) | `LexAt` broke out before appending the `EOF` token; the parser's EOF check never fired | Always append the EOF token in `Lex`. Every parse loop must consume or stop on a token |
| 2026-12-25 | gcc warning `suggest parentheses around '&&' within '||'` failed a golden test | Codegen emitted `a && b || c` without parentheses | Wrap `&&` children of `||` in parentheses in codegen |
| 2026-12-25 | Panic `nil pointer dereference` in `checkIf` on a parse error | `return p.parseIf()` turned a nil `*ast.IfStmt` into a non-nil `ast.Stmt` (typed nil) | Check `ptr != nil` before returning a concrete pointer as an interface; same for `st.Else` |
| 2026-12-25 | `print("literal braces: \{not code\}")` was parsed as interpolation | The lexer decoded `\{` to `{` too early; the parser lost the difference | Keep `STRING` tokens raw; decode escapes in the parser (`parseStringParts`) |
| 2026-12-25 | One `@` in the source gave two errors: E0101 plus `undefined name @` | Bad characters became `IDENT` tokens and reached the checker | Bad characters produce `BAD` tokens; the parser skips them without a new error |
| 2026-12-25 | Build-anyway prompt showed in tests where stdin was `NUL` | On Windows `os.DevNull` has `ModeCharDevice`, so the terminal check passed | Use `syscall.GetConsoleMode` on Windows and treat `NUL` as not a terminal (`tty_windows.go`) |
| 2026-12-25 | (v0.1 latent bug, fixed in v0.9) `f64 % f64` passed the checker but C has no `%` for doubles | Arithmetic rules allowed `%` for all number types | `%` is only for `i32`/`i64` (E0319); every checker rule must be checked against what C accepts |
| 2026-12-25 | Infinite loop in `parseProgram` on `print(Point { x: 1 })` (test timeout) | `recover()` stops before `}`; a stray `}` reached the top-level loop, and the default branch neither consumed it nor moved forward | Top-level loop consumes stray `}` (E0222) and has a "must move forward" guard; parsing must always progress |
| 2026-12-25 | `big += 1000` and `i64(7) * 1000000000` failed with "cannot use `+` between `i64` and `i32`" | Integer literals were strictly `i32`, which makes `i64` painful | Integer literal adapts to expected `i64` (`checkValueExpect`); apply it in declarations, assignments, binary ops, args, returns, fields, array items, min/max |
| 2026-12-25 | `print(max(3, big))` printed `705032704` with gcc warning `%d` vs `int64_t` | Checker adapted the literal to i64 and called `strix_max_i64`, but `codegen.typeOf` for min/max returned the first arg's type (`i32`), so print used `%d` | `codegen.typeOf` for min/max must look at both args (i64 if either is i64, then f64, else first); a golden test covers `max(3, big)` |
| 2026-12-25 | `print(greeting)` was a parse error | `print` only accepted a string literal | `print` accepts a string with `{...}` parts or any value expression |

---

## 8. Roadmap / Next Steps

v0.9 (done):
- [x] Python-style variables: `x = v`, `x: T = v`, `const`, block shadowing, no `let`/`mut` (friendly hints)
- [x] `i64`, integer literal adaptation, casts `i32`/`i64`/`f64`
- [x] `break`, `continue`, `for ..=`, `for item in array`
- [x] Compound assignment `+= -= *= /= %=` for vars, fields, items; `+=` for str
- [x] `str` values: `+`, `==`, `!=`, `.len`, `+=`, `print(value)`
- [x] Arrays: literals, `.len`, index read/write, typed annotation `[T]`
- [x] Structs: declarations, values, field read/write, nested, copy, struct arrays
- [x] Built-ins: `abs`, `min`, `max`, `sqrt`
- [x] `--version`, `-lm`, version `0.9.0`
- [x] `docs/GUIDE.md`, `README.md`, `build.cmd`
- [x] Tests: 19 golden cases (15 clean + 4 error cases), CLI tests, prompt tests, lexer/diag tests

Next (v1.0 ideas, ask the user first):
- [ ] `switch` / `match` statement
- [ ] `for i in a..b step n` (step, including negative)
- [ ] Array parameters, array returns, `push`/`pop` (needs dynamic arrays)
- [ ] String memory management (arena or free at end) and `str` comparison `<`
- [ ] `u32`, `u64`, `f32`
- [ ] `/* ... */` block comments
- [ ] Built-ins: `pow`, `floor`, `ceil`, `len`, `str(x)`, `read_line()`/`read_int()`
- [ ] Nested arrays `[[i32]]`
- [ ] `--color=always|never|auto` flag; `--yes` flag for scripts
- [ ] Multiple files and `.h` output (split functions into headers)
- [ ] Better error recovery for struct literals inside `if` headers
- [ ] `break`/`continue` labels for nested loops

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
- 2026-12-25 — v0.9: Python-style variables (no `let`/`mut`), `const`, `i64`, arrays, structs,
  `str` values, `break`/`continue`, `for ..=` and `for item in array`, compound assignment,
  built-ins, `print(value)`, version `0.9.0`, `--version`, `-lm`. Added `docs/GUIDE.md`,
  `README.md`, `build.cmd`. Fixed 5 more bugs (see Error Log). 19 golden cases pass.

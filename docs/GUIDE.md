# The Strix Guide (v15.0)

Strix is a small programming language. It is easy to read, and it is fast.
A Strix program lives in a file that ends with `.st`.
The Strix compiler (`strixc`) turns your `.st` file into C code, and `gcc` turns
the C code into a normal program (`.exe` on Windows).

This guide has two parts:

- **Part A** teaches the language, with many small examples.
- **Part B** explains how to build the compiler and how to compile and run your
  programs.

Every example in this guide was compiled and run with `strixc` v15.0, and the
output shown is the real output. The window program in section 20 is the one
exception: it was compiled and its safe fallback behavior was run, but its
window was not opened, clicked, or typed into during the v8.0 through v15.0
checks.

**New in v15.0:** text indexing (`text[i]`), text slices (`text[start:end]`,
with either side left empty as in `text[:3]` or `text[2:]`), and Python-style
conditional values (`a if cond else b`). There are no new compiler built-ins
or libraries; the catalog stays at 261.

**New in v14.0:** the `not in` operator, prefix and postfix `++` and `--`
statements, range cases in `switch` (`case 1..5` and `case 1..=5`), and **8 new
compiler built-ins**: inverse hyperbolics (`asinh`, `acosh`, `atanh`), `dist`,
`logn`, `parse_long`, `replace_once`, and `cap_first`. There are no new
libraries; the catalog stays at 261.

**New in v13.0:** block comments with `/* ... */`, digit separators in number
literals (`1_000_000`), binary (`0b1010`) and octal (`0o17`) literals, and
**16 new compiler built-ins**: decimal math (`trunc`, `cbrt`, `log1p`, `expm1`,
`fmod`, `fmin`, `fmax`, `copysign`), seeded decimals (`random_float`), text
(`last_index_of`), and paths/files (`path_name`, `path_folder`,
`path_extension`, `dir_exists`, `copy_path`, `move_path`). There are no new
libraries; the catalog stays at 261.

**New in v12.0:** all 261 bundled libraries were expanded with **1,740 new
public functions** (1,823 before, 3,563 now; every library has at least 9
public functions). New calls cover math and number theory, text and regex
helpers, CSV and JSON tools, date and calendar arithmetic, fractions,
validators, seeded utilities, C++-style algorithms and C#-style collections.
There are no new generated built-ins or syntax; the catalog stays at 261
libraries. See section 23 and [LIBRARIES.md](LIBRARIES.md).

**New in v11.0:** 11 new compiler built-ins: `atan`, `asin`, `acos`, `sinh`,
`cosh`, `tanh`, `atan2`, `degrees`, `radians`, `trim_start`, and `trim_end`.
Sixteen libraries were upgraded into fuller architectures: real SHA-256,
SHA-1, and MD5 digests in `hashlib`; real HMAC-SHA256 with `verify_sha256` in
`hmac`; digest wrappers in `cs_crypto`; complex arithmetic in `cmath`; order
and spread statistics in `statistics`; seeded choices and ranges in `random`;
JSON unescape, typed extractors, and array helpers in `json`; suffix helpers
in `pathlib`; real folder globbing in `glob`; real text-file copy and move in
`shutil`; a 4x5 block font in `pyfiglet`; general renderers in `rich`,
`tqdm`, `prettytable`, `terminaltables`, and `tabulate`. There are no new
libraries: the catalog stays at 261. See sections 13 and 23 and
[LIBRARIES.md](LIBRARIES.md).

**New in v10.0:** the full `logging` library: levels, filters, UTC time text,
record templates, `%`-formatting, JSON lines, stream text, file handlers, and
rotating files. It has no global logger registry; pass the settings to each
call. There are no new built-ins. See section 23 and
[LIBRARIES.md](LIBRARIES.md).

**New in v9.0:** time and sleep (`time_now`, `time_ms`, `sleep_ms`), random
numbers (`random`, `random_seed`, `random_int`), more text and array tools
(`replace`, `count`, `split_get`, `split_count`, `pad_start`, `pad_end`,
`join_text`, `sum`, `sort`), folder and path calls (`read_dir`, `file_size`,
`current_dir`, `path_join`, `remove_dir`), and URL text calls (`url_escape`,
`url_unescape`). See section 21.

**New in v8.0:** built-ins for practical programs: command-line arguments
(`arg_count`, `arg_at`), `env`, files (`read_file`, `write_file`,
`append_file`, `file_exists`, `remove_file`, `make_dir`), HTTP/HTTPS requests
(`http_get`, `http_post`, `http_status`, `http_error`), and a small window kit
(`gui_open`, `gui_label`, `gui_button`, `gui_entry`, `gui_set_text`,
`gui_text`, `gui_wait`, `gui_close`). HTTP and the window kit work on Windows
builds; other systems get stubs. On Windows, gcc now also links `-lwinhttp`,
`-luser32`, and `-lgdi32`. See section 20.

**New in v7.0:** 100 more Python-inspired libraries (260 bundled libraries in
total: 200 inspired by Python, 30 by the C++ standard library, and 30 by
C# / .NET), the `exit(code)` built-in, `strixc check file.st`, and build flags
`--opt <0-3>`, `--native`, and `--debug`. Programs build with gcc `-O3` by
default. Benchmarks against C and Python are in [BENCHMARKS.md](BENCHMARKS.md).
Use `strixc libs` and see [LIBRARIES.md](LIBRARIES.md) for the full catalog.

**Libraries since v3.0:** write `use math` at the top of a file, then call
`math.gcd(48, 18)`. You can also load your own library file with
`use "helpers.st"`. Section 23 explains libraries, modules, and the library
error codes E0500 to E0509. Text tools (`char_at`, `substr`, `ord`, `chr`,
`parse_int`, `parse_float`) are in section 13.

**New in v1.1:** functions and blocks in Python style. Write `fn fib(n):`
with an indented body and no type notes; Strix works out the types. `fn` is
the one function keyword: the classic `fn fib(n: i32) -> i32 { ... }` style
still works, and `fn` can mix `:` bodies with `{ ... }` bodies. `elif` works,
`if`/`while`/`for`/`switch` take `:` and an indented body, and a body can be
one line. (`def` is not Strix; it gives a hint to write `fn`.) See
[section 7](#7-if--elif--else) and [section 10](#10-functions).

Do you only want to compile a program? Read [COMPILING.md](COMPILING.md). It
is a short guide about `strixc` and gcc.

---

# Part A: The Language

## Reading `fn fib(n: i32) -> i32 {`

This line starts the function `fib`. It is the line in the picture with the
red line under it. Here is what each part means:

```text
fn fib(n: i32) -> i32 {
```

> **Shorter form since v1.1.** You can also write the same function in Python
> style: `fn fib(n):` and an indented body. No type notes are needed; Strix
> works out the types. It is the same `fn` keyword. Section 10 (Functions)
> shows this form. The table below explains the classic `fn` line, and every
> word in it is still useful.

| Part          | Say it as            | What it means |
|---------------|----------------------|---------------|
| `fn`          | "function"           | This line starts a function. A function is a named piece of code. |
| `fib`         | the name             | You call the function with this name: `fib(5)`. |
| `( ... )`     | the inputs           | The values that go into the function. Here there is one input. |
| `n`           | the input's name     | The name of that input inside the function. |
| `:`           | "has type"           | The type of the input comes next. |
| `i32`         | "32-bit whole number" | The input `n` must be an `i32` value. |
| `->`          | "returns"            | The function gives a value back. |
| `i32`         | "32-bit whole number" | The value that comes back is an `i32` value too. |
| `{`           | "start of the body"  | Everything inside `{ }` is the code of the function. |

Say the whole line as: "Make a function named `fib`. It takes `n`, a whole
number. It gives back a whole number."

The last line of the function is `}`. It ends the function body.

### The letters and numbers in type names

A type tells the compiler what kind of value a name holds. The letters and
the numbers have a meaning:

| Type   | Letters | Number | Holds | Example values |
|--------|---------|--------|-------|----------------|
| `i32`  | `i` = integer (a whole number) | 32 bits of space | whole numbers from -2147483648 to 2147483647 | `0`, `5`, `-20` |
| `i64`  | `i` = integer (a whole number) | 64 bits of space | much bigger whole numbers, up to 9223372036854775807 | `5000000000` |
| `bool` | "boolean" | no number | `true` or `false` | `true`, `false` |
| `str`  | "string" | no number | text in quotes | `"hello"` |

- **The number is the space.** 32 bits is 4 bytes. 64 bits is 8 bytes. More
  bits hold bigger numbers.
- `i32` is the normal whole number type. Most counts and indexes are `i32`.
- `i64` is for very big whole numbers. A number that is too big for `i32`
  becomes `i64` by itself.
- Decimal numbers like `3.14` have their own type, but you never write its
  name in normal code. Just write the number with a decimal point. `print`
  shows a decimal number with up to about 6 digits by default (for example
  `3.14159`).
- `bool` and `str` have no numbers in their names.

### The whole function

Here is `fib` as a full function. It gives the Nth Fibonacci number:
0, 1, 1, 2, 3, 5, 8, ... Each number is the sum of the two before it.

```strix
fn fib(n: i32) -> i32 {
    if n < 2 {
        return n
    }
    return fib(n - 1) + fib(n - 2)
}

for i in 0..=8 {
    print(i, "->", fib(i))
}
```

Output:

```text
0 -> 0
1 -> 1
2 -> 1
3 -> 2
4 -> 3
5 -> 5
6 -> 8
7 -> 13
8 -> 21
```

- `if n < 2 { return n }` stops at 0 and 1.
- `return fib(n - 1) + fib(n - 2)` calls the same function with smaller
  numbers, then adds the two answers.
- `fib(5)` is said "fib of five": call `fib` with the value `5`.
- Section 10 (Functions) explains the rules for functions.

---

## 1. Hello, world

Make a file named `hello.st`:

```strix
print("hello, world")
```

Compile and run it (see Part B for details):

```text
strixc hello.st -o hello
hello
```

Output:

```text
hello, world
```

`print(...)` shows text on the screen. Text in quotes is called a **string**.
A line that starts with `//` is a **comment**. Comments are notes for people.
The compiler ignores them.

```strix
// This line is only a note. Strix ignores it.
print("hi")
```

---

## 2. Variables, Python style

A variable is a name that holds a value. You make one by giving it a value.
You do not need a keyword like `let` or `var`.

```strix
x = 5
print(x)
print(x + 1)
x = x + 1
x += 10
print("x = {x}")
```

Output:

```text
5
6
x = 16
```

Strix picks the type from the value you write:

| You write        | Type  | Meaning                 |
|------------------|-------|-------------------------|
| `n = 5`          | `i32` | whole number            |
| `pi = 3.14`      | decimal | number with a decimal part |
| `name = "strix"` | `str` | text                    |
| `ok = true`      | `bool`| `true` or `false`       |

```strix
n = 5
pi = 3.14
name = "strix"
ok = true
print(n, pi, name, ok)
```

Output:

```text
5 3.14 strix true
```

**Changing a variable.** Write the name again:

```strix
x = 5
x = 8
print(x)
```

Output:

```text
8
```

The type stays the same. You cannot put text into a number variable:

```strix
x = 5
x = "text"
```

```text
error[E0303]: cannot store a value of type `str` in `x`, which has type `i32`
 --> retype.st:2:5
  |
2 | x = "text"
  |     ^ help: the value must have type `i32`
  |
error: found 1 error in retype.st
```

**Setting the type by hand.** Put `: type` after the name:

```strix
price: i32 = 10
age: i32 = 30
print(price)
print(age)
```

Output:

```text
10
30
```

Decimal numbers need no type note: `price = 10.0` is enough. Strix knows a
number with a decimal point is a decimal number.

**There is no `let`, no `mut`, and no `def`.** If you write them, the compiler
reminds you what to write instead. (`def` gets the same E0250 error code with
the hint to use `fn`.)

```strix
let x = 1
```

```text
error[E0250]: `let` is no longer needed
 --> oldlet.st:1:1
  |
1 | let x = 1
  | ^^^ help: write `x = 1` to create a variable, or `x: i32 = 1` to set its type
  |
error: found 1 error in oldlet.st
```

**Constants.** Use `const` for a value that must never change:

```strix
const PI = 3.14
const NAME = "strix"
print("pi = {PI}")
print(NAME)
```

Output:

```text
pi = 3.14
strix
```

If you try to change a constant, the compiler says no:

```text
error[E0301]: cannot assign to `PI`: it is a constant
```

**Shadowing (a new variable in a block).** A block is the code inside `{ }`,
or an indented body after `:`. Inside a block:

- `x = 2` changes the outer `x` if `x` already exists.
- `x: i32 = 10` makes a new `x` that lives only in that block.

```strix
x = 1
if true {
    x = 2
    print("inner {x}")
}
print("outer {x}")
if true {
    x: i32 = 10
    print("shadow {x}")
}
print("after {x}")
```

Output:

```text
inner 2
outer 2
shadow 10
after 2
```

**Big numbers.** A whole number that is too big for `i32` (bigger than
2147483647) becomes `i64` by itself:

```strix
big = 5000000000
print(big + 1)
```

Output:

```text
5000000001
```

**Number forms (v13.0).** Put underscores between digits to make long numbers
easier to read. Write binary numbers with `0b` and octal numbers with `0o`;
hexadecimal numbers still use `0x`. Underscores also work in decimal numbers
and in hex, binary, and octal digits:

```strix
a = 1_000_000 + 0b1010 + 0o17 + 0xFF_FF
print(a, 1_234.5_6)
```

Output:

```text
1065560 1234.56
```

An underscore must sit between two digits (`1_000`, not `1_` or `1__0`), and
binary digits must be `0` or `1` (octal digits `0` to `7`). A bad digit gives
E0103.

---

## 3. Types

| Type      | C type       | Holds                                   |
|-----------|--------------|-----------------------------------------|
| `i32`     | `int32_t`    | whole number, about -2 billion to +2 billion |
| `i64`     | `int64_t`    | much bigger whole number                |
| `bool`    | `bool`       | `true` or `false`                       |
| `str`     | `const char *` | text                                  |
| `[T]`     | C array      | list of values of type `T`              |
| `struct`  | C struct     | a group of named fields                 |

A decimal number like `2.5` has its own type too. You never write its name in
normal code: just write the number with a decimal point.

**Whole numbers and decimal numbers do not mix by themselves.** `2.5 + 1` is
an error. Use two numbers of the same kind: two decimal numbers (`2.5 + 1.0`)
or two whole numbers (`2 + 1`).

```strix
print(2.5 + 1.0)
```

Output:

```text
3.5
```

**Casts change a whole number's size, or cut off a decimal part.** Write
`i32(x)` or `i64(x)`:

```strix
print(i32(3.9))
print(i64(7) * 1000000000)
```

Output:

```text
3
7000000000
```

`i32(x)` cuts off the decimal part: `i32(3.9)` is `3` and `i32(6.0)` is `6`.
`i64(7)` makes a small whole number an `i64` value, so
`i64(7) * 1000000000` fits.

---

## 4. Operators

From low precedence to high precedence (higher groups are done first):

| Group | Operators        | Notes                                              |
|-------|------------------|----------------------------------------------------|
| 0     | `a if cond else b` | conditional value: `a` when `cond` is true, else `b` (section 4.1) |
| 1     | `\|\|`           | `or`: true if the left or the right side is true   |
| 2     | `&&`             | `and`: true if both sides are true                 |
| 3     | `\|`             | bitwise OR (on `i32` and `i64` only)               |
| 4     | `^`              | bitwise XOR (on `i32` and `i64` only)              |
| 5     | `&`              | bitwise AND (on `i32` and `i64` only)              |
| 6     | `== !=`          | equal / not equal                                  |
| 7     | `< <= > >=`, `in`, `not in` | less, less or equal, greater, greater or equal; `in` and `not in` (section 15) |
| 8     | `<< >>`          | shift bits left / right (on `i32` and `i64` only)  |
| 9     | `+ -`            | add, subtract                                      |
| 10    | `* / %`          | multiply, divide, remainder                        |
| 11    | `- ! ~`          | unary minus, `not`, bitwise NOT                    |

The order is the same as in C. Use `( )` to change the order.

```strix
print("{2 + 3 * 4} {(2 + 3) * 4} {17 / 5} {17 % 5} {2.0 / 4.0}")
print("{5 > 3} {5 == 5} {5 != 5} {5 <= 4}")
print("{true && false} {true || false} {!true}")
print("{-5 + 2} {-(-5)}")
greeting = "a" + "b"
print(greeting)
```

Output:

```text
14 20 3 2 0.5
true true false false
false true false
-3 5
ab
```

Good to know:

- `+` on numbers adds. `+` on two `str` values joins the text.
- `/` on whole numbers cuts off the decimal part: `17 / 5` is `3`.
- `%` (remainder) works only on `i32` and `i64`. `17 % 5` is `2`.
- `==` and `!=` compare text for `str`. `<`, `<=`, `>`, and `>=` also work
  on two `str` values and compare their text order.
- `&&`, `||`, and `!` work on `bool` only.
- `&`, `|`, `^`, `~`, `<<`, and `>>` work on `i32` and `i64` only. They are
  explained in section 16.
- `==` and `!=` work on numbers, `bool`, and `str`. They do not work on
  arrays or structs.
- `!=` and `==` bind tighter than `&`, `^`, and `|`. So `flags & 1 != 0`
  means `flags & (1 != 0)`, which is an error. Write `(flags & 1) != 0`.

### 4.1 Conditional value: `a if cond else b`

Since v15.0, `a if cond else b` gives `a` when `cond` is `true`, and `b`
otherwise. It is a value, so you can use it in `=`, `return`, call arguments,
array items, and `{...}` inside a string. It has the lowest precedence, below
`||`. The condition must be a `bool`. Both sides must have the same type, and
the result has that type (one whole-number literal can adapt to `i64` when the
other side is `i64`). Only the chosen side is evaluated.

```strix
x = 5
print(x if x > 3 else 0, 0 if x > 3 else 1)
fn sign(n: i32) -> str:
    return "pos" if n > 0 else ("neg" if n < 0 else "zero")
print(sign(2), sign(-1), sign(0))
print(1 if false else 2 if false else 3)
```

Output:

```text
5 0
pos neg zero
3
```

Good to know:

- `a if c else b if d else e` is right-associative: it means
  `a if c else (b if d else e)`. Use parentheses to choose a different shape.
- A condition that is not `bool` gives E0320. Branches with different types
  give E0347. A missing `else` or a missing value after `else` gives E0259.

---

## 5. Compound assignment

`+=`, `-=`, `*=`, `/=`, `%=`, `&=`, `|=`, `^=`, `<<=`, and `>>=` change a
value using the old value. They work on variables, fields, and array items.

```strix
x = 10
x += 5
x -= 3
x *= 2
x /= 4
x %= 4
print(x)
```

Output:

```text
2
```

```strix
struct Point {
    x: i32
}
p = Point { x: 1 }
p.x += 4
nums = [1, 2, 3]
nums[0] += 10
print("{p.x} {nums[0]}")
```

Output:

```text
5 11
```

For `str`, `+=` joins text:

```strix
s = "hello"
s += " there"
print(s)
```

Output:

```text
hello there
```

The bitwise operators have compound forms too:

```strix
flags = 0
flags |= 1
flags |= 4
flags &= 5
flags ^= 1
print("flags =", flags)
y: i64 = 1
y <<= 40
print(y, y >> 38)
```

Output:

```text
flags = 4
1099511627776 4
```

### `++` and `--`

`x++` and `++x` add 1 to a whole-number variable; `x--` and `--x` subtract 1.
Both forms do the same thing, and they are statements, not values. They work
on variables, fields, and array items:

```strix
x = 5
x++
++x
print(x)
nums = [1, 2, 3]
nums[1]++
print(nums[1])
```

Output:

```text
7
3
```

- They are short forms of `x += 1` and `x -= 1`. Use them on `i32` and `i64`
  values. For a decimal value, write `x += 1.0` instead.
- They are not expressions: `print(x++)` is an error. Put the `x++` on its own
  line, then print `x`.
- Constants and `for` loop variables cannot change (E0301).

---

## 6. Strings and print

Text in quotes is a `str` value. Use these escapes inside quotes:

| Escape | Meaning              |
|--------|----------------------|
| `\n`   | new line             |
| `\t`   | tab                  |
| `\r`   | carriage return      |
| `\"`   | a quote mark         |
| `\'`   | a single quote       |
| `\\`   | a backslash          |
| `\{`   | a literal `{`        |
| `\}`   | a literal `}`        |

```strix
first = "Hello"
second = "World"
greeting = first + ", " + second + "!"
print(greeting)
print("length: {greeting.len}")
print(greeting == "Hello, World!")
greeting += " Bye"
print(greeting)
text = "line 1\nline 2\ttabbed"
print(text)
print("quote:\" braces:\{ \} backslash:\\")
```

Output:

```text
Hello, World!
length: 13
true
Hello, World! Bye
line 1
line 2	tabbed
quote:" braces:{ } backslash:\
```

- `+` joins two strings into a new string.
- `==` and `!=` compare the text of two strings. `<`, `<=`, `>`, and `>=`
  compare their text order too, like in a dictionary.
- `.len` (or `len(s)`) gives the number of characters, as an `i32`.
- Since v15.0, `text[i]` gives one character as text, and `text[start:end]`
  gives a slice. Both work on any `str` value. See "Text positions, characters,
  and numbers" in section 13, and section 4.1 for conditional values.
- `\{` and `\}` print real braces without interpolation.

### `{expr}` inside any string

Inside a string, `{expr}` is replaced by the value of the expression. This
works in **any** string, not only in `print`. The value is built when the
program runs.

```strix
name = "Ada"
age = 36
msg = "Hello, {name}! Next year you are {age + 1}."
print(msg)
print(msg.len)
```

Output:

```text
Hello, Ada! Next year you are 37.
33
```

Inside `{...}` you can put any expression that gives a number, `bool`, or
`str` value. `bool` values show as `true` and `false`.

- `print("text {x}")` fills in the parts and prints the text.
- `msg = "hello {name}"` builds a real `str` value that you can keep and use.
- Arrays and structs cannot go inside `{...}`. Put in one field or one item.

### `print` with one or many values

`print(a, b, ...)` prints each value and puts **one space** between them.
`print(value)` prints one value. Every `print` ends with a new line.

```strix
print("a string")
print(42)
print(3.5)
print(true)
total = 7
print(total)
```

Output:

```text
a string
42
3.5
true
7
```

`bool` values print as `true` and `false`. `str` values print their text.

```strix
x = 3.5
print("x = {x}")
name = "sam"
print("hi {name}")
```

Output:

```text
x = 3.5
hi sam
```

Several values in one call:

```strix
print("x =", 5, "and y =", 2.5)
print("a", "b")
print()
print("")
print("done")
```

Output:

```text
x = 5 and y = 2.5
a b


done
```

- Each value can be any expression: a number, a variable, a `str`, or a call.
- A plain string argument is printed as text, and its `{...}` parts are filled
  in. `print("a", "b")` prints `a b`.
- `print()` with nothing prints one empty line.
- `print("")` also prints one empty line. Both together print two empty lines.

Text functions (`upper`, `lower`, `trim`, and more) are in section 13.

**Limits to know:**

- `print("text " + x)` does not work when `x` is a number. Use a string with
  `{x}` (`print("n = {n}")`), or `str(x)` (`print("n = " + str(n))`).
  `"text " + fruit` works when `fruit` is a `str`.
- A string inside `{...}` cannot contain quote marks yet. Put the text in a
  variable first.
- Strings made with `+`, `+=`, or `{...}` are not freed from memory. For small
  programs this is fine.

---

## 7. if / elif / else

```strix
score = 75
if score >= 90 {
    print("A")
} else if score >= 70 {
    print("B")
} else {
    print("C")
}
```

Output:

```text
B
```

The condition must be a `bool`. A number is not enough:

```strix
x = 5
if x {
    print("no")
}
```

```text
error[E0320]: the condition of `if` must be `bool`, found `i32`
 --> cond.st:2:4
  |
2 | if x {
  |    ^ help: write a comparison, for example `x > 0`
  |
error: found 1 error in cond.st
```

You can write `else if` as many times as you like. You can also put `else` on
a new line after `}`.

### Python style: `:` and indentation, and `elif`

Since v1.1, `if`, `elif`, `else`, `while`, `for`, `switch`, and `fn` also take
a `:` and an indented body. Put the body lines 4 spaces to the right of the
keyword line:

```strix
score = 75
if score >= 90:
    print("A")
elif score >= 70:
    print("B")
else:
    print("C")
```

Output:

```text
B
```

- `elif cond:` means the same as `else if cond:`. An `elif` lines up with its
  `if`. An `else` or `elif` that is not lined up with its `if` is error E0258.
  A nested `if` never takes the `else` of an `if` that is further left.
- With `else if`, the body lines up with the `else` keyword, because the whole
  `else if` counts as one statement.
- A body can be one line after the `:`: `if score >= 90: print("A")`.
- `{ }` blocks and indented blocks can be mixed in one program.
- The `elif` keyword is new in v1.1.

Indentation rules:

- Use spaces only. A tab in the spaces before a statement is error E0107.
- Top-level statements and `fn` lines start at column 1 (error E0256).
- The first line of a body sets the block column. Later lines of the block must
  line up with it (error E0256). 4 spaces for each level is the convention.
- A `:` must have a body below it, indented more than its keyword line (error
  E0255).
- `if c > 3` with no `:` and no `{` is error E0220.
- `elif` with no `if` before it is error E0257. A misplaced `else` that has
  no `if` at its column is error E0258 ("`else` is not lined up with its
  `if`").

---

## 8. while

`while` repeats a block as long as the condition is `true`.

```strix
n = 3
while n > 0 {
    print("n = {n}")
    n -= 1
}
while true {
    print("once")
    break
}
```

Output:

```text
n = 3
n = 2
n = 1
once
```

`while true { ... }` runs forever unless something inside it stops the loop
(for example `break`).

The Python style works too: write `while n > 0:` and indent the body.

```strix
n = 3
while n > 0:
    print("n = {n}")
    n -= 1
```

Output:

```text
n = 3
n = 2
n = 1
```

---

## 9. for, break, and continue

### Reading `for i in 0..5 {`

This is the line many people ask about:

```strix
for i in 0..5 {
    print(i)
}
```

Output:

```text
0
1
2
3
4
```

Here is what each part means:

| Part    | What it means                                      |
|---------|----------------------------------------------------|
| `for`   | "repeat the block for each value"                  |
| `i`     | the name of the counter variable                   |
| `in`    | "goes through these values"                        |
| `0..5`  | start at `0`, stop **before** `5`                  |
| `{`     | start of the loop body                             |

The Python style works too: write `for i in 0..5:` and indent the body:

```strix
for i in 0..5:
    print(i)
```

So `0..5` means "0 and up, but not 5". The values are `0, 1, 2, 3, 4`.
That is five rounds. The number `5` is **not** included.

| Range    | Values                  |
|----------|-------------------------|
| `0..5`   | 0, 1, 2, 3, 4           |
| `1..4`   | 1, 2, 3                 |
| `0..=5`  | 0, 1, 2, 3, 4, 5        |
| `3..3`   | (nothing, the loop runs 0 times) |

`..=` **includes** the end value. `..` does **not**.

The start and end can be variables or any `i32` expression:

```strix
start = 2
stop = 5
for i in start..stop {
    print("round {i}")
}
```

```text
round 2
round 3
round 4
```

### Choosing the step: `step`

Add `step n` after the range to jump by `n` instead of 1:

```strix
for i in 0..10 step 2 {
    print(i)
}
```

Output:

```text
0
2
4
6
8
```

A negative step counts down:

```strix
for i in 10..=0 step -5 {
    print(i)
}
```

Output:

```text
10
5
0
```

The step can be a variable or any `i32` value. The sign is checked when the
program runs: a positive value counts up, and a negative value counts down.

```strix
step_size = 3
for i in 1..=10 step step_size {
    print(i)
}
```

Output:

```text
1
4
7
10
```

Good to know:

- `0..10 step 2` stops **before** 10. `1..=10 step 3` **includes** 10.
- The start and end values are computed one time, before the loop starts.
  Changing those variables inside the loop does not move the bounds.
- `continue` still moves the counter by one step.
- `step` must be an `i32`. `step 2.0` is an error.
- A written `step 0` (or `step -0`) is a compile error (the loop would never
  end). A step that becomes 0 at run time (for example from a variable) loops
  forever.

Also, the counter `i` cannot be changed inside the loop. The loop counts for
you. If you need another value, make a new variable:

```strix
for i in 0..3 {
    double = i * 2
    print("{i} doubled is {double}")
}
```

```text
0 doubled is 0
1 doubled is 2
2 doubled is 4
```

### Looping over an array

Use `for name in array { ... }`. Each round gives `name` the next item.

```strix
fruits = ["apple", "pear", "plum"]
for fruit in fruits {
    print("I like {fruit}")
}
msg = "I like " + fruits[0]
print(msg)
```

Output:

```text
I like apple
I like pear
I like plum
I like apple
```

### break and continue

- `break` leaves the loop at once.
- `continue` skips the rest of this round and starts the next round.

```strix
sum = 0
for i in 0..10 {
    if i == 3 {
        continue
    }
    if i == 7 {
        break
    }
    sum += i
}
print(sum)
```

Output:

```text
18
```

How it works: `i` goes 0, 1, 2 (sum is 3). At 3 it continues. Then 4, 5, 6
are added (sum is 18). At 7 it breaks. Both `break` and `continue` work in
`while` loops too. Using them outside a loop is an error:

```text
error[E0335]: `break` can only be used inside a `while` or `for` loop
```

---

## 10. Functions

A function is a named piece of code. Make one with `fn`. `fn` is the one
function keyword in Strix. It has two styles, and they can be used in the same
file: the short Python style with `:` and an indented body, and the classic
style with type notes and `{ ... }`.

### Reading `fn fib(n):`

Since v1.1 there is a short Python-style way to write a function:

```text
fn fib(n):
```

| Part      | Say it as            | What it means |
|-----------|----------------------|---------------|
| `fn`      | "function"           | This line starts a function. A function is a named piece of code. |
| `fib`     | the name             | You call the function with this name: `fib(5)`. |
| `( ... )` | the inputs           | The values that go into the function. Here there is one input. |
| `n`       | the input's name     | The name of that input inside the function. |
| `:`       | "start of the body"  | The body follows on the next line, indented. |

There are no type notes. Strix works out the type of `n` from the values you
pass when you call `fib`, and it works out the return type from the `return`
values. Say the line as: "Make a function named `fib`. It takes `n`."

There is no `def` in Strix. If you write `def name(...):`, the compiler shows
one error, E0250, and tells you to write `fn name(...)` instead.

The whole function, with an indented body:

```strix
fn fib(n):
    if n < 2:
        return n
    return fib(n - 1) + fib(n - 2)

for i in 0..=8:
    print(i, "->", fib(i))
```

Output:

```text
0 -> 0
1 -> 1
2 -> 1
3 -> 2
4 -> 3
5 -> 5
6 -> 8
7 -> 13
8 -> 21
```

- `if n < 2:` and the line under it are indented 4 spaces. The body of the
  function is everything indented under `fn fib(n):`.
- `return n` gives a value back. `return fib(n - 1) + fib(n - 2)` calls the
  same function with smaller numbers and adds the answers.
- `fib` calls itself. Recursion works with `fn`.

### How the types are worked out

- **Parameters** take the type of the values used in the calls.
  `fn greet(name):` called as `greet("Ada")` makes `name` a `str`.
- **Number literals** give `i32` by default. If a call passes an `i64` value,
  the parameter becomes `i64`; small integer literals in that same call fit
  `i64` too, so `add(big, 1)` works when `big` is `i64`. A parameter that also
  gets a real `i32` value in another call stays `i32`.
- **The return type** of a `fn` with no `-> type` comes from its `return`
  values. If the function has no `return` with a value, it returns nothing
  (void).
- **Recursion and mutual calls** work: a function can call itself (`fib`), and
  two functions can call each other (`is_even` calls `is_odd`, `is_odd` calls
  `is_even`). A top-level call may come before the `fn` it calls.
- **Type notes are optional.** You can write them when you want:
  `fn add(a: i32, b: i32) -> i32:`.

If a type cannot be worked out, the compiler tells you:

| Code  | When | Fix |
|-------|------|-----|
| E0357 | the function is never called with a value, so a parameter type is unknown | call it with a value, or write the type: `fn f(n: i32):` |
| E0355 | two calls pass different types for one parameter | convert a call value, or write the type |
| E0333 | a `return` value has a different type from the other returns | return values of one type, or add `-> type` |
| E0358 | the function returns a value, but its type cannot be worked out | add a return type: `fn f(n: i32) -> i32:` |

Here are a one-line body, a function for decimal numbers, a void function, a
`str` parameter, and an `i64` value:

```strix
fn double(x): return x * 2

fn avg(a, b):
    return (a + b) / 2.0

fn greet(name):
    print("hi {name}")

fn add(a, b):
    return a + b

big: i64 = 5000000000
print(double(21))
print(avg(1.5, 2.5))
greet("ada")
print(add(2, 3), add(big, 1))
```

Output:

```text
42
2
hi ada
5 5000000001
```

- `fn double(x): return x * 2` has a one-line body. The single statement can
  sit right after the `:`.
- `greet` has no `return` with a value, so it returns nothing.
- `add` takes `i64` because one call passes the `i64` value `big`.
- `avg` works on decimal numbers because it divides by `2.0`.
- Type notes are optional: `fn add(a: i64, b: i64) -> i64:` is `add` with its
  types written in.

### The classic `fn` form

The section "Reading `fn fib(n: i32) -> i32 {`" at the top of Part A explains
the classic `fn` line piece by piece:

```strix
print(double_it(21))
print(add(2, 3))

fn add(a: i32, b: i32) -> i32 {
    return a + b
}

fn double_it(n: i32) -> i32 {
    return n * 2
}

fn greet(name: str) {
    print("hi {name}")
}

fn big(x: i64) -> i64 {
    return x + 1
}

greet("sam")
print(big(5000000000))
```

Output:

```text
42
5
hi sam
5000000001
```

Rules for `fn`:

- `fn name(param: type, ...) -> type { ... }` makes a function that gives a
  value back with `return`.
- With no `-> type`, the return type is worked out from the `return` values,
  the same as in the Python style. If the function has no `return` with a
  value, it gives nothing back (void); `return` with no value leaves early.
- A parameter may leave out `: type`. Its type is then worked out from the
  calls. With a `: type` note, arguments must have the same type as the
  parameter.
- A whole number literal fits an `i64` parameter by itself:
  `big(5000000000)` works.
- A function with a return type must `return` on every path.
- Functions are declared at the top level, not inside other blocks.
- You can call a function before the line that declares it, or after it.
- Functions cannot see top-level variables. Give them values as parameters.
- The body of a function can use either style: `fn bump(n: i32) -> i32:` with
  an indented body, or `{ ... }`. Both styles mix freely with indented blocks
  and `{ }` blocks, and with `:` one-line bodies.

Parameters are normal variables inside the function. Changing one does not
change the caller's variable:

```strix
fn bump(n: i32) -> i32 {
    n += 1
    return n
}
x = 10
print(bump(x))
print(x)
```

Output:

```text
11
10
```

---

## 11. Arrays

An array holds several values of the same type, in order.

```strix
nums = [10, 20, 30]
print(nums.len)
nums[1] = 25
nums[2] += 5
print(nums[0] + nums[1] + nums[2])
for n in nums {
    print(n)
}
names: [str] = ["ann", "bob"]
print(names[0])
```

Output:

```text
3
70
10
25
35
ann
```

- `nums[0]` is the first item. Numbering starts at 0.
- `nums.len` is the number of items (an `i32`). `len(nums)` gives the same.
- `nums[i] = value` and `nums[i] += value` change an item.
- `for n in nums { ... }` visits each item. `n` is a copy.
- `x in nums` is `true` when `x` is one of the items (see section 15).
- Give the item type with `: [type]`: `names: [str] = ["ann", "bob"]`.
- If a literal is too big for `i32`, the array items become `i64`:
  `bigs = [1, 5000000000]` works.

**Limits to know:**

- All items must have the same type.
- An array cannot be passed to a function or returned from a function yet.
- You cannot copy a whole array with `b = a`:

```strix
a = [1, 2, 3]
b = a
```

```text
error[E0306]: cannot create `b` by copying an array
 --> arraycopy.st:2:5
  |
2 | b = a
  |     ^ help: write the items out, like `b = [a[0], a[1]]`
  |
error: found 1 error in arraycopy.st
```

- Strix does not check if an index is inside the array. `nums[99]` is not an
  error; it reads garbage memory. Keep your indexes in range.
- The index must be an `i32`.

---

## 12. Structs

A struct groups named fields into one value.

```strix
struct Point {
    x: i32
    y: i32
}

p = Point { x: 1, y: 2 }
p.x = 10
p.y += 5
print("p = ({p.x}, {p.y})")

q = p
q.x = 99
print("p.x = {p.x}, q.x = {q.x}")
```

Output:

```text
p = (10, 7)
p.x = 10, q.x = 99
```

- `struct Name { field: type ... }` is written at the top level. Put each
  field on its own line, or use commas between fields.
- Make a value with `Name { field: value, ... }`. Every field is required.
- Read a field with `p.x`. Change it with `p.x = ...` or `p.x += ...`.
- `q = p` copies the struct. Changing `q` does not change `p`.

Structs can hold other structs:

```strix
struct Point {
    x: i32
    y: i32
}
struct Rect {
    top_left: Point,
    bottom_right: Point,
    label: str,
}
r = Rect {
    top_left: Point { x: 0, y: 0 },
    bottom_right: Point { x: 3, y: 4 },
    label: "box",
}
print("{r.label}: ({r.top_left.x}, {r.top_left.y}) to ({r.bottom_right.x}, {r.bottom_right.y})")
```

Output:

```text
box: (0, 0) to (3, 4)
```

**Limits to know:**

- You cannot print a struct or compare two structs with `==`. Compare the
  fields one by one:

```text
error[E0315]: cannot compare `Point` values with `==`
  help: compare the fields one by one
```

- Fields cannot be arrays yet.
- A struct cannot contain itself, directly or through another struct.
- Do not write a struct value directly inside an `if`, `while`, or `for`
  header. The `{` would look like the start of the block. Put the value in a
  variable first:

```strix
p = Point { x: 1, y: 2 }   // good
if p.x == 1 {              // good
    print("one")
}
```

---

## 13. Built-in functions

Built-in functions come with Strix. You do not declare them.

### Numbers: `abs`, `min`, `max`

| Call          | Works on               | Gives back          | Example              |
|---------------|------------------------|---------------------|----------------------|
| `abs(x)`      | any number (whole or decimal) | the value without a minus sign | `abs(-5)` is `5` |
| `min(a, b)`   | two numbers of the same type | the smaller value   | `min(3, 8)` is `3`   |
| `max(a, b)`   | two numbers of the same type | the bigger value    | `max(3, 8)` is `8`   |

Both values of `min` and `max` must have the same type. An integer literal
next to an `i64` value becomes `i64` too.

### Math with decimal numbers

These take decimal numbers and give back a decimal number. Write the number
with a decimal point: `sqrt(16.0)`, not `sqrt(16)`.

| Call          | Gives back                        | Example                      |
|---------------|-----------------------------------|------------------------------|
| `sqrt(x)`     | square root                       | `sqrt(16.0)` is `4`          |
| `pow(a, b)`   | `a` to the power `b`              | `pow(2.0, 10.0)` is `1024`   |
| `floor(x)`    | round down to a whole number      | `floor(2.7)` is `2`          |
| `ceil(x)`     | round up to a whole number        | `ceil(2.1)` is `3`           |
| `round(x)`    | round to the nearest whole number | `round(2.5)` is `3`          |
| `sin(x)`      | sine (radians)                    | `sin(0.0)` is `0`            |
| `cos(x)`      | cosine (radians)                  | `cos(0.0)` is `1`            |
| `tan(x)`      | tangent (radians)                 | `tan(0.0)` is `0`            |
| `log(x)`      | natural log (base e)              | `log(1.0)` is `0`            |
| `log2(x)`     | log base 2                        | `log2(8.0)` is `3`           |
| `log10(x)`    | log base 10                       | `log10(1000.0)` is `3`       |
| `exp(x)`      | e to the power `x`                | `exp(0.0)` is `1`            |
| `atan(x)`     | arc tangent (radians)             | `atan(1.0)` is `0.785398`    |
| `asin(x)`     | arc sine (radians)                | `asin(0.0)` is `0`           |
| `acos(x)`     | arc cosine (radians)              | `acos(1.0)` is `0`           |
| `atan2(y, x)` | angle of the point (x, y), in radians | `atan2(1.0, 1.0)` is `0.785398` |
| `degrees(x)`  | radians to degrees                | `degrees(3.141592653589793)` is `180` |
| `radians(x)`  | degrees to radians                | `radians(180.0)` is `3.14159` |
| `sinh(x)`     | hyperbolic sine                   | `sinh(0.0)` is `0`           |
| `cosh(x)`     | hyperbolic cosine                 | `cosh(0.0)` is `1`           |
| `tanh(x)`     | hyperbolic tangent                | `tanh(0.0)` is `0`           |
| `trunc(x)`    | drop the decimal part, toward zero | `trunc(-2.7)` is `-2`        |
| `cbrt(x)`     | cube root                         | `cbrt(27.0)` is `3`          |
| `log1p(x)`    | natural log of `1 + x`            | `log1p(0.0)` is `0`          |
| `expm1(x)`    | e to the power `x`, minus 1       | `expm1(0.0)` is `0`          |
| `fmod(a, b)`  | remainder of `a / b` with the sign of `a` | `fmod(7.0, 3.0)` is `1` |
| `fmin(a, b)`  | the smaller value                 | `fmin(2.0, 5.0)` is `2`      |
| `fmax(a, b)`  | the bigger value                  | `fmax(2.0, 5.0)` is `5`      |
| `copysign(a, b)` | `abs(a)` with the sign of `b`  | `copysign(2.0, -1.0)` is `-2` |
| `asinh(x)`    | inverse hyperbolic sine           | `asinh(0.0)` is `0`          |
| `acosh(x)`    | inverse hyperbolic cosine         | `acosh(1.0)` is `0`          |
| `atanh(x)`    | inverse hyperbolic tangent        | `atanh(0.0)` is `0`          |
| `dist(a, b)`  | the length of the sides `a` and `b`: `sqrt(a*a + b*b)` without overflow | `dist(3.0, 4.0)` is `5` |
| `logn(x, b)`  | log of `x` in base `b`            | `logn(8.0, 2.0)` is `3`      |

```strix
print(pow(2.0, 10.0))
print(sqrt(16.0), floor(2.7), ceil(2.1), round(2.5))
print(sin(0.0), cos(0.0), tan(0.0))
print(log(1.0), log2(8.0), log10(1000.0), exp(0.0))
print(abs(-5), abs(-2.5), min(3, 8), max(3, 8))
```

Output:

```text
1024
4 2 3 3
0 1 0
0 3 3 1
5 2.5 3 8
```

These functions need decimal numbers: write the value with a decimal point,
like `sqrt(16.0)` or `pow(2.0, 10.0)`. `abs`, `min`, and `max` also work on
whole numbers (top of this section). The v11.0 inverse, hyperbolic, and angle
calls work the same way:

```strix
print(atan(1.0), atan2(1.0, 1.0), degrees(3.141592653589793), radians(180.0))
print(asin(0.0), acos(1.0), sinh(0.0), cosh(0.0), tanh(0.0))
```

Output:

```text
0.785398 0.785398 180 3.14159
0 0 0 1 0
```

The v13.0 decimal calls work the same way. `random_float(lo, hi)` gives a
seeded decimal number in `[lo, hi)`; if `hi <= lo` it gives `lo`:

```strix
print(trunc(-2.7), cbrt(27.0), log1p(0.0), expm1(0.0))
print(fmod(7.0, 3.0), fmin(2.0, 5.0), fmax(2.0, 5.0), copysign(2.0, -1.0))
random_seed(3)
r = random_float(1.5, 2.5)
print(r >= 1.5 && r < 2.5)
```

Output:

```text
-2 3 0 0
1 2 5 -2
true
```

The v14.0 inverse hyperbolic and logarithm calls need decimal numbers too:

```strix
print(asinh(0.0), acosh(1.0), atanh(0.0))
print(dist(3.0, 4.0), logn(8.0, 2.0))
```

Output:

```text
0 0 0
5 3
```

### Text: `str`, `len`, and string functions

| Call                   | Gives back | Example |
|------------------------|------------|---------|
| `str(x)`               | text for a number, `bool`, or `str` value | `str(42)` is `"42"`, `str(true)` is `"true"` |
| `len(x)`               | the length of a `str` or array (`i32`) | `len("hello")` is `5` |
| `upper(s)`             | a new `str` in capitals            | `upper("abc")` is `"ABC"` |
| `lower(s)`             | a new `str` in small letters       | `lower("ABC")` is `"abc"` |
| `trim(s)`              | a new `str` without spaces, tabs, and new lines at both ends | `trim("  hi  ")` is `"hi"` |
| `trim_start(s)`        | a new `str` without spaces, tabs, and new lines at the left end | `trim_start("  hi  ")` is `"hi  "` |
| `trim_end(s)`          | a new `str` without spaces, tabs, and new lines at the right end | `trim_end("  hi  ")` is `"  hi"` |
| `reverse(s)`           | a new `str` with the text backwards | `reverse("abc")` is `"cba"` |
| `repeat(s, n)`         | `s` repeated `n` times (`n` is `i32`; `n <= 0` gives `""`) | `repeat("ab", 3)` is `"ababab"` |
| `contains(s, part)`    | `bool`: does `s` hold `part`?      | `contains("hello", "ell")` is `true` |
| `starts_with(s, part)` | `bool`: does `s` start with `part`? | `starts_with("hello", "he")` is `true` |
| `ends_with(s, part)`   | `bool`: does `s` end with `part`?  | `ends_with("hello", "lo")` is `true` |
| `index_of(s, part)`    | the position where `part` first starts in `s`, or `-1` | `index_of("hello", "l")` is `2` |
| `last_index_of(s, part)` | the position where `part` last starts in `s`, or `-1`; an empty `part` gives `len(s)` | `last_index_of("aXbXc", "X")` is `3` |
| `replace_once(s, old, new)` | a new `str` with only the first `old` changed to `new`; `old` empty gives a copy | `replace_once("a-b-c", "-", "+")` is `"a+b-c"` |
| `cap_first(s)`        | a new `str` with the first letter in capitals and the rest in small letters | `cap_first("hELLO")` is `"Hello"` |

```strix
text = "  Hello World  "
clean = trim(text)
print("[{clean}]")
print(upper(clean))
print(lower(clean))
print(reverse("strix"))
print(repeat("ha", 3))
print(contains(clean, "World"), contains(clean, "world"))
print(starts_with(clean, "Hello"), ends_with(clean, "World"))
print(index_of(clean, "World"), index_of(clean, "zzz"))
print(len(clean), clean.len)
print(str(42), str(3.5), str(true), "n = " + str(7))
print("abc" < "abd", "b" > "a", "abc" == "abc", "abc" != "abc")
```

Output:

```text
[Hello World]
HELLO WORLD
hello world
xirts
hahaha
true false
true true
6 -1
11 11
42 3.5 true n = 7
true true true false
```

Good to know:

- `str(x)` on a decimal number uses the same short form as `print` (for
  example `str(3.5)` is `"3.5"`). `str(true)` is `"true"`.
- The string functions make new strings. They do not change the old one, and
  the memory is not freed.
- For `index_of`, the first character is at position `0`. `-1` means "not
  found".
- `part in text` does the same as `contains(text, part)`. `x in words` checks
  array items. See section 15.
- The v11.0 calls `trim_start` and `trim_end` remove whitespace from one end
  only:

```strix
print("[" + trim_start("  hi  ") + "]", "[" + trim_end("  hi  ") + "]")
```

```text
[hi  ] [  hi]
```

- The v13.0 call `last_index_of` finds the last match instead of the first:

```strix
print(last_index_of("aXbXc", "X"), last_index_of("abc", "zzz"), last_index_of("abc", ""))
```

```text
3 -1 3
```

- The v14.0 calls `replace_once` and `cap_first` work on text:

```strix
print(replace_once("a-b-c", "-", "+"), replace_once("abc", "z", "x"))
print(cap_first("hELLO wORLD"), cap_first(""), cap_first("a"))
```

```text
a+b-c abc
Hello world  A
```

### Text positions, characters, and numbers

Since v3.0 there are helpers to look inside text and to turn text into
numbers. They are used a lot by the bundled libraries.

| Call                   | Gives back | Example |
|------------------------|------------|---------|
| `char_at(s, i)`        | the character at position `i`, as one-character text; `""` when `i` is outside the text | `char_at("Strix", 0)` is `"S"` |
| `text[i]` (v15.0)      | same as `char_at(text, i)`: one-character text; `""` outside the text | `"Strix"[0]` is `"S"` |
| `text[start:end]` (v15.0) | the text from `start` up to `end` (`end` not included); either side may be empty | `"Strix"[1:4]` is `"tri"` |
| `substr(s, start, count)` | up to `count` characters starting at `start`; `""` when there is nothing there | `substr("Hello, Strix!", 7, 5)` is `"Strix"` |
| `ord(s)`               | the code of the first character (`i32`); `0` for `""` | `ord("A")` is `65` |
| `chr(n)`               | one-character text for a code from 1 to 255; `""` for 0 or other numbers | `chr(66)` is `"B"` |
| `parse_int(s)`         | the whole number at the start of `s`, as `i32`; `0` when there is none | `parse_int("-17abc")` is `-17` |
| `parse_float(s)`       | the decimal number at the start of `s`; `0.0` when there is none | `parse_float("2.5")` is `2.5` |
| `parse_long(s)`        | the 64-bit whole number at the start of `s` (`i64`); `0` when there is none | `parse_long("5000000000")` is `5000000000` |

```strix
s = "Hello, Strix!"
print(char_at(s, 0), char_at(s, 7), char_at(s, 99) == "")
print("Strix"[0], "Strix"[4], "Strix"[9] == "", "Strix"[-1] == "")
print("Strix"[1:4], "Strix"[:3], "Strix"[2:], "[" + "Strix"[3:1] + "]")
print(substr(s, 7, 5), substr(s, 0, 5), substr(s, 5, 100))
print(ord("A"), chr(66))
print(parse_int("42"), parse_int("-17abc"), parse_int("nope"))
print(parse_float("2.5"), parse_float("nope"))
print(parse_long("5000000000"), parse_long("-42abc"), parse_long("nope"))
```

Output:

```text
H S true
S x true true
tri Str rix []
Strix Hello , Strix!
65 B
42 -17 0
2.5 0
5000000000 -42 0
```

Good to know:

- Positions count from 0 and count bytes, not Unicode characters (the same
  as `char_at` and `substr`); a non-ASCII character can take several positions.
  `char_at`, `text[i]`, `substr`, and
  `text[start:end]` never crash: a bad position gives `""` or stops at the end
  of the text. A negative `start` counts as 0; a negative `count` gives `""`.
- `text[i]` and `text[start:end]` are read-only. `text[0] = "x"` gives E0306,
  and assigning to a slice gives E0304. Make new text with `+`, `replace`, or
  `replace_once`.
- A slice position must be `i32` (E0326). An `end` past the text stops at its
  end, and `end <= start` gives `""`. Slices have no step: `text[1:5:2]` is an
  error (E0213).
- `ord` and `chr` work with character codes 0 to 255 (one byte each).
  `chr` gives `""` for 0 and for numbers outside 0 to 255; `ord("")` is 0.
- `parse_int` reads the whole number at the start of the text. Spaces and a
  `+` or `-` sign are fine. If the number is too big for `i32`, you get the
  biggest `i32`: `2147483647` or `-2147483648`. `parse_int("nope")` is `0`.
- `parse_float` reads the decimal number at the start of the text. Both
  parsers stop at the first character that is not part of a number, so
  `parse_int("-17abc")` is `-17`.
- `!contains(s, part)` and `contains(s, part) == false` work too: the
  comparison is one value, so `!` flips the whole answer.

### Paths and files (v13.0)

These calls work on path text and real files. The path text rules match the
`pathlib` library: `path_name` is its `basename`, `path_folder` is its
`dirname`, and `path_extension` is its `extension` (with the dot, or `""` when
there is none; a hidden name such as `.bashrc` has no extension).

| Call                      | Gives back | Example |
|---------------------------|------------|---------|
| `path_name(path)`         | the last part of a path (`str`) | `path_name("a/b/c.txt")` is `"c.txt"` |
| `path_folder(path)`       | the folder part of a path (`str`) | `path_folder("a/b/c.txt")` is `"a/b"` |
| `path_extension(path)`    | the extension with its dot, or `""` (`str`) | `path_extension("a/b/c.txt")` is `".txt"` |
| `dir_exists(path)`        | `bool`: is there a folder at `path`? | `dir_exists(".")` is `true` |
| `copy_path(src, dst)`     | `bool`: copy all bytes from `src` to `dst` | `copy_path("a.txt", "b.txt")` |
| `move_path(src, dst)`     | `bool`: rename `src` to `dst`, or copy then remove `src` | `move_path("a.txt", "b.txt")` |

```strix
print(path_name("docs/GUIDE.md"), path_folder("docs/GUIDE.md"), path_extension("docs/GUIDE.md"))
print(path_name("/"), path_folder("/a"), path_extension(".bashrc"), path_extension("a.tar.gz"))
print(dir_exists("."), dir_exists("no_such_folder"))
w = write_file("v13_a.txt", "hello")
c = copy_path("v13_a.txt", "v13_b.txt")
m = move_path("v13_b.txt", "v13_c.txt")
rd = read_file("v13_c.txt")
print(w, c, m, rd, remove_file("v13_a.txt"), remove_file("v13_c.txt"))
```

Output:

```text
GUIDE.md docs .md
 /  .gz
true false
true true true hello true true
```

Good to know:

- `copy_path` copies bytes, not only text, and returns `false` if the source
  cannot be read or the destination cannot be written. It removes a partial
  destination on failure.
- `move_path` tries a rename first and falls back to `copy_path` then
  `remove_file`. It returns `false` if either step fails.
- `path_name("/")` is `""` and `path_folder("/a")` is `"/"`. Both `/` and
  `\` count as path separators on every system.

### Stopping early: `exit(code)`

| Call | What it does |
|------|--------------|
| `exit(code)` | stop the program at once. `code` must be a whole number (`i32`). `0` means success; other numbers report a failure code |

`exit` is a statement, not a value: write `exit(1)` on its own line. With
`strixc run`, the program's exit code becomes the exit code of `strixc run`.

```strix
print("before")
exit(3)
print("after")
```

Output (and the program exits with code 3):

```text
before
```

`exit` is a built-in name, so a library cannot export a function named
`exit` (see section 23).

### Input from the keyboard: `read_line`, `read_int`

| Call          | Gives back |
|---------------|------------|
| `read_line()` | one line from the keyboard input, as `str`, without the new line |
| `read_int()`  | one line, read as a whole number (`i32`) |

Each call reads one line. When the input is at the end (no more data),
`read_line()` gives `""` and `read_int()` gives `0`. If the line has no number
in it, `read_int()` gives `0`.

```strix
print("What is your name?")
name = read_line()
print("Hi, {name}! How old are you?")
age = read_int()
print("Next year you are {age + 1}.")
```

Run it with `strixc run input.st`. Type `sam` and press Enter, then type `36`
and press Enter. The output is:

```text
What is your name?
sam
Hi, sam! How old are you?
36
Next year you are 37.
```

(Your typed answers also show on the screen, because the terminal shows what
you type.)

To test with input from a pipe:

```bash
printf 'sam\n36\n' | ./strixc.exe run input.st
```

The project has a full interactive example, `examples/guess.st` (a number
guessing game):

```text
strixc run examples/guess.st
```

---

## 14. switch

`switch` runs one block from a list, based on a value:

```strix
day = 3
switch day {
    case 1 { print("Monday") }
    case 2 { print("Tuesday") }
    case 6, 7 { print("Weekend") }
    else { print("Another day") }
}
```

Output:

```text
Another day
```

- `switch value { ... }` takes a value and a list of `case` arms.
- `case v { ... }` runs its block when the value equals `v`.
- `case 6, 7 { ... }` has more than one value. It runs when the value equals
  one of them.
- `else { ... }` runs when no case matches. `else` is optional.
- Cases do **not** fall through. After a case block, the switch is done. You
  do not need `break` to stop a case, and there is no `default` word: write
  `else`.

### Range cases: `case 1..5` and `case 1..=5`

A range case matches a whole-number value in a span. `..` stops before the
second value and `..=` includes it, the same rules as `for` ranges:

```strix
fn size_name(n: i32) -> str:
    switch n {
        case 0..3 { return "tiny" }
        case 3..=6 { return "small" }
        case 7, 8 { return "medium" }
        case 9..20, 30 { return "large" }
        else { return "other" }
    }
print(size_name(0), size_name(2), size_name(3), size_name(6))
print(size_name(7), size_name(9), size_name(19), size_name(20), size_name(30))
```

Output:

```text
tiny tiny small small
medium large large other large
```

- Range cases are only for whole numbers (`i32` and `i64`). For decimal
  values, `str`, or `bool`, list values with commas or use an `if` chain
  (E0346).
- You can mix ranges and single values in one `case`, separated by commas.
- `case 5..1` is allowed but matches nothing. Write the smaller value first.
- The `..` and `..=` words follow `for` ranges: `1..4` matches 1, 2, and 3;
  `1..=4` matches 1, 2, 3, and 4.

### Python style switch

Since v1.1, `switch` also works with `:` and indented `case` lines. Each arm
lines up with the other `case` lines, and its body is indented under the arm:

```strix
fn day_kind(day):
    switch day:
        case 1, 2, 3, 4, 5:
            return "weekday"
        case 6, 7:
            return "weekend"
        else:
            return "unknown"

print(day_kind(2), day_kind(6), day_kind(9))
```

Output:

```text
weekday weekend unknown
```

- The `case` lines sit under `switch day:` and line up with each other.
- An arm body can be indented, one line (`case 0: return "zero"`), or a
  `{ ... }` block.
- The `{ ... }` style in the examples above still works, and the two styles can
  be mixed.

`switch` works on whole numbers, decimal numbers, `bool`, and `str` values:

```strix
name = "Ada"
switch name {
    case "Ada" { print("hello Ada") }
    case "Bob" { print("hello Bob") }
    else { print("hello stranger") }
}
```

Output:

```text
hello Ada
```

The switch value is computed one time. A case value can be any expression of
the same type (usually a number or text you write).

**Inside a function:** a `switch` with `else` where every arm returns counts
as always returning:

```strix
fn feel(temp: i32) -> str {
    switch temp {
        case 0 { return "freezing" }
        case 1, 2 { return "cold" }
        else { return "fine" }
    }
}
print(feel(0), feel(2), feel(9))
```

Output:

```text
freezing cold fine
```

**`break` and `continue` inside a switch:** they belong to the loop around the
switch, not to the switch. Cases do not fall through, so a `break` does not
leave a case.

```strix
for i in 0..6 {
    switch i {
        case 1 { continue }
        case 4 { break }
        else { print("item", i) }
    }
}
```

Output:

```text
item 0
item 2
item 3
```

- At `i = 1`, `continue` starts the next round of the `for` loop.
- At `i = 4`, `break` leaves the `for` loop.
- No case matches `0`, `2`, `3`, and `5`, so `else` runs. For `5` this does
  not matter, because the loop already stopped at 4.

Limits: `switch` does not work on arrays or structs (use a field or an
`if` chain). An empty `switch x { }` is allowed and does nothing. Range
cases like `case 1..5` work only on whole numbers (see the range cases
section above). Errors: E0342 (switch value is not a simple value), E0343
(case value has the wrong type), E0346 (range case on a non-whole-number
switch).

---

## 15. The `in` operator

`in` asks two questions:

- `x in array` is `true` when the array has an item equal to `x`.
- `part in text` is `true` when the text holds `part`.

```strix
nums = [10, 20, 30]
print(5 in nums)
print(20 in nums)
print(5 in [5, 6])
print("ell" in "hello")
print("xyz" in "hello")
if !("cat" in "the dog") {
    print("no cat")
}
words = ["red", "green", "blue"]
if "green" in words {
    print("green is in the list")
}
```

Output:

```text
false
true
true
true
false
no cat
green is in the list
```

- `in` gives a `bool` value. Use it in `if`, in `print`, or in any expression.
- It works on arrays of `i32`, `i64`, `bool`, and `str`.
- It works with an array literal: `5 in [5, 6]`.
- `in` has the same precedence as `<`.
- `x not in items` is the same as `!(x in items)` and has the same precedence
  as `in`. It works for arrays and text too:

```strix
nums = [10, 20, 30]
print(5 not in nums, 20 not in nums)
print("cat" not in "the dog", "ell" not in "hello")
if "green" not in ["red", "blue"] {
    print("green is not in the list")
}
```

Output:

```text
true false
true false
green is not in the list
```

- Arrays of structs do not work with `in` yet (E0315). Check a field in a
  loop instead.
- The right side must be an array or a `str` (E0315), and the item type must
  match the array item type (E0314).
- `not` is still a normal name when it is not followed by `in`. A variable
  named `not` works as before: `not in items` checks whether the value of
  `not` is in `items`.

---

## 16. Bitwise operators

Bitwise operators work on the bits of `i32` and `i64` values. They are not for
decimal numbers or `bool`.

| Operator | Name        | Example    | Result | Why |
|----------|-------------|------------|--------|-----|
| `&`      | AND         | `12 & 10`  | `8`    | 1100 & 1010 = 1000 |
| `\|`     | OR          | `12 \| 10` | `14`   | 1100 \| 1010 = 1110 |
| `^`      | XOR         | `12 ^ 10`  | `6`    | 1100 ^ 1010 = 0110 |
| `~`      | NOT (unary) | `~12`      | `-13`  | flips every bit |
| `<<`     | shift left  | `12 << 2`  | `48`   | moves bits left (times 4) |
| `>>`     | shift right | `12 >> 2`  | `3`    | moves bits right (divide by 4) |

```strix
a = 12
b = 10
print("a & b =", a & b)
print("a | b =", a | b)
print("a ^ b =", a ^ b)
print("~a =", ~a)
print("a << 2 =", a << 2)
print("a >> 2 =", a >> 2)
```

Output:

```text
a & b = 8
a | b = 14
a ^ b = 6
~a = -13
a << 2 = 48
a >> 2 = 3
```

A common use is a set of flags packed into one number:

```strix
flags = 0
flags |= 1
flags |= 4
flags &= 5
flags ^= 1
print("flags =", flags)
if (flags & 1) == 0 {
    print("bit 0 is off")
}
```

Output:

```text
flags = 4
bit 0 is off
```

- Both sides must have the same type: both `i32`, or both `i64` (E0314 for
  mixed types). `~` needs an `i32` or `i64` value (E0324).
- The precedence is the same as in C. See the table in section 4. In short:
  `+ -` are done before `<< >>`, which are done before `< <= > >=`. The
  bitwise operators `&`, `^`, `|` are **lower** than `==` and `!=`. So write
  `(flags & 1) != 0`, not `flags & 1 != 0`.
- Shift with `<<=` or `>>=` to change a variable in place. For `i64` values
  the shift can be larger than 31: `y: i64 = 1` then `y <<= 40`.
- These operators are for low-level work: flags, bit masks, and packed data.
  Most high-level programs do not need them.

---

## 17. Comments

`//` starts a comment that runs to the end of the line. Since v13.0, `/*`
starts a block comment that ends at the next `*/`. A block comment can span
lines, and it can sit between two parts of an expression:

```strix
/* This comment spans
   two lines. */
// This is a line comment.
x = 5 /* between tokens */ + 1
print(x) // a comment can also come after code.
```

Output:

```text
6
```

Block comments do not nest: `/* a /* b */` ends at the first `*/`. A block
comment with no closing `*/` gives error E0108.

---

## 18. Errors

Strix does not stop at the first mistake. It finds **all** errors in the file
and shows them at once. Each error has a code, a clear message, the file name,
the line, the column, the source line, `^` marks under the bad part, and a
`help:` note that tells you how to fix it.

Example file `errors.st`:

```strix
x = 5
print(x + "text")
total = 0
total = true
print("value: {y}")
```

The compiler prints:

```text
error[E0314]: cannot use `+` between `i32` and `str`
 --> errors.st:2:9
  |
2 | print(x + "text")
  |         ^ help: `+` joins two `str` values; to mix text and numbers, write a string with `{...}`, like `"x = {x}"`, or use `str(x)`
  |
error[E0303]: cannot store a value of type `bool` in `total`, which has type `i32`
 --> errors.st:4:9
  |
4 | total = true
  |         ^ help: the value must have type `i32`
  |
error[E0300]: undefined name `y`
 --> errors.st:5:16
  |
5 | print("value: {y}")
  |                ^ help: create it first with `y = ...`
  |
error: found 3 errors in errors.st
```

How to read it:

- `errors.st:2:9` means file `errors.st`, line 2, column 9.
- The `^` marks show the exact place of the problem.
- `help:` is a suggestion for the fix.
- The last line sums up the count: `error: found 3 errors in errors.st`.
- In a real terminal (cmd, PowerShell, Windows Terminal) the output has colors:
  the error code is red, the message is bold, `-->` is cyan, the line number
  and `|` are blue, the `^` marks are red, and `help:` is green. On Windows,
  `strixc` turns on virtual terminal colors for the console itself, so the
  colors work in cmd, PowerShell, and Windows Terminal.
- Piped output, Git Bash, `NO_COLOR=1`, or `TERM=dumb` give plain text with no
  color codes.

**The "build anyway" question.** Some errors are about types or names. The C
code can still be made for those. In that case the compiler asks:

```text
Errors were found. Build anyway? [y/N]
```

- Press Enter or type `n` to stop. Nothing is built. This is the safe choice.
- Type `y` or `yes` to build a debug version. It prints
  `note: building with errors (debug build)` and compiles the code as written.
- The question only appears when the error output goes to a real terminal. If
  you run `strixc` from a script, a pipe, or Git Bash, it does not ask and does
  not build. Git Bash uses pipes, so it counts as not a real terminal.
- Syntax errors (like a missing `)`) do not get the question. Without a correct
  shape, C cannot be made at all.

New error codes in v1.1 (Python style):

| Code  | Meaning |
|-------|---------|
| E0107 | a tab is in the indentation. Use spaces |
| E0220 | `if` (or `while`/`for`) has no `:` and no `{` |
| E0250 | `def` was used for a function. Strix uses `fn` (the same code also hints at `let` and `mut`) |
| E0255 | a `:` has no indented body below it |
| E0256 | unexpected indent: top-level code not at column 1, or a line more indented than its block |
| E0257 | `elif` with no matching `if` |
| E0258 | an `else` or `elif` is not lined up with its `if`, or has no matching `if` |
| E0355 | a parameter gets two different types from its calls |
| E0357 | a parameter type cannot be worked out (never called with a value) |
| E0358 | the return type of a `fn` cannot be worked out |

Error codes added in v13.0: E0108 is an unterminated block comment (missing
`*/`). Lexer code E0103 covers hex, binary, and octal literals that need a
digit or have a digit not allowed in that base (for example `0b102`), and E0104
reports a letter stuck to the end of a number. Error code added in v14.0:
E0346 is a `case a..b` range on a switch value that is not a whole number.
Error codes added in v15.0: E0347 reports the two sides of `a if cond else b`
with different types; E0259 reports a conditional value with no `else`; E0306
reports assigning to a character of `str`. E0325 also covers slicing a value
that is not `str`, and E0326 also covers non-`i32` slice positions.

Here is a real example of the `def` hint (E0250):

```text
error[E0250]: `def` is not Strix; functions use `fn`
 --> add.st:1:1
  |
1 | def add(a, b):
  | ^^^ help: write `fn name(...)` instead of `def name(...)`
  |
error: found 1 error in add.st
```

Here is a real example of E0107:

```text
error[E0107]: tab in indentation is not allowed
 --> tab.st:2:1
  |
2 | 	return a + b
  | ^ help: use spaces for indentation (4 spaces for each level)
  |
error: found 1 error in tab.st
```

New error codes in v3.0 (libraries):

| Code  | Meaning |
|-------|---------|
| E0500 | the library named by `use` cannot be found |
| E0501 | `mod.fn(...)` uses a name that was not imported with `use mod`, or a plain call names a function of an imported library (write `mod.fn(...)`) |
| E0502 | the library exists, but it has no function with that name |
| E0504 | libraries import each other in a loop (a library cycle) |
| E0505 | a library file has a top-level statement; libraries hold only `fn`, `use`, and structs |
| E0506 | `use` is not at the top level of the file |
| E0507 | a library file path does not end with `.st`, its file name cannot be a module name, or two library files have the same base name |
| E0508 | a library function uses a built-in name such as `sqrt` or `len` |
| E0509 | a library file cannot be read |

Errors inside a library show the library file, its source line, and the caret.
Example: `main.st` uses `badlib.st`, and `badlib.st` adds a whole number and
text:

```strix
// badlib.st
fn broken(x: i32) -> i32:
    return x + "no"
```

```strix
// main.st
use "badlib.st"
print(badlib.broken(1))
```

```text
error[E0314]: cannot use `+` between `i32` and `str`
 --> badlib.st:2:14
  |
2 |     return x + "no"
  |              ^ help: `+` joins two `str` values; to mix text and numbers, write a string with `{...}`, like `"x = {x}"`, or use `str(x)`
  |
error: found 1 error in main.st
```

The code is in `badlib.st`, so the error points there. The last line names the
program you asked `strixc` to compile. Section 23 shows more library errors.

Exit codes: `0` means success, `1` means compile errors or C compile failed,
`2` means wrong command line usage. With `strixc run`, the exit code is the
exit code of your program.

---

## 19. A complete example program

This program uses structs, arrays, functions, a `for ... in` loop, string
interpolation, and `if`/`else`.

```strix
// A small report: arrays, structs, functions, loops, and strings.
struct Item {
    name: str
    price: i32
    count: i32
}

fn item_total(item: Item) -> i32 {
    return item.price * item.count
}

items = [
    Item { name: "pen", price: 2, count: 3 },
    Item { name: "book", price: 12, count: 1 },
    Item { name: "bag", price: 26, count: 2 },
]

grand = 0
for item in items {
    total = item_total(item)
    grand += total
    print("{item.name}: {item.count} x {item.price} = {total}")
}
print("grand total: {grand}")
if grand > 50 {
    print("big order")
} else {
    print("small order")
}
```

Output:

```text
pen: 3 x 2 = 6
book: 1 x 12 = 12
bag: 2 x 26 = 52
grand total: 70
big order
```

---

## 20. Files, the internet, and windows (v8.0)

These calls are built in. They need no `use` line and no library. They work
with `strixc run` and with built `.exe` files. On Windows, `strixc` links the
needed system libraries for you (`-lwinhttp`, `-luser32`, `-lgdi32`).

### Command-line arguments and environment

`arg_count()` gives the number of arguments after the program name.
`arg_at(i)` gives argument `i`, starting at 0, or `""` when `i` is outside the
list. `env(name)` gives the value of an environment variable, or `""` when it
is not set.

```strix
print("args:", arg_count())
for i in 0..arg_count():
    print(i, arg_at(i))
```

Build it and run `args.exe alpha beta`:

```text
args: 2
0 alpha
1 beta
```

`strixc run args.st` does not pass extra words to the program, so with `run`
the count is 0. Build an `.exe` when you want to pass arguments.

```strix
print(env("STRIX_NOT_SET") == "")
```

Output:

```text
true
```

### Files and folders

| Call | Gives back | Notes |
|------|------------|-------|
| `read_file(path)` | `str` | the whole file as text; `""` when missing or empty. The memory is not freed |
| `write_file(path, text)` | `bool` | makes or replaces the file; `true` on success |
| `append_file(path, text)` | `bool` | adds to the end of the file; `true` on success |
| `file_exists(path)` | `bool` | `true` for a file; folders give `false` |
| `remove_file(path)` | `bool` | deletes a file; `true` on success |
| `make_dir(path)` | `bool` | makes a folder; `false` if it already exists or fails |

Text is stored as UTF-8 bytes, and files are read and written as binary. A
missing file reads as `""`, the same as an empty file; use `file_exists` when
you need to tell them apart. `write_file`, `append_file`, and `remove_file` use
the same `bool` result as other functions.

```strix
ok = write_file("strix_demo.txt", "hello")
print(ok)
ok = append_file("strix_demo.txt", " world")
print(ok)
text = read_file("strix_demo.txt")
print(text)
print(file_exists("strix_demo.txt"))
print(remove_file("strix_demo.txt"))
print(file_exists("strix_demo.txt"))
```

Output:

```text
true
true
hello world
true
true
false
```

Put a call with a side effect (`write_file`, `append_file`, `remove_file`) in
its own statement before you read the result. One `print(a, b)` computes its
values from right to left, as C does. For example, `print(write_file(p, "x"), read_file(p))` reads the file first.

### Internet calls: `http_get` and `http_post` (Windows)

| Call | Gives back | Notes |
|------|------------|-------|
| `http_get(url)` | `str` | response body as text; `""` when the request fails |
| `http_post(url, body, content_type)` | `str` | sends `body` with that `Content-Type`; returns the response body |
| `http_status()` | `i32` | HTTP status of the last request; `0` when it failed (or before any request) |
| `http_error()` | `str` | text for the last error; `""` after a request starts cleanly |

These calls use Windows HTTP Services (WinHTTP). They support `http://` and
`https://` URLs, with timeouts of 5 seconds to connect or send, 10 seconds to
receive, and 20 seconds total. A response body can be any size. A 404 or other
error status still returns its body; check `http_status()`. On other systems
these four calls are stubs: requests return `""`, the status is `0`, and
`http_error()` explains that HTTP needs Windows.

```strix
body = http_get("https://example.com")
code = http_status()
print(code, body.len > 0)
if code == 0:
    print(http_error())
```

Output (with a working internet connection):

```text
200 true
```

Read `http_status()` or `http_error()` in a separate statement after the
request, as shown. In `print(http_get(u), http_status())`, C can compute the
status before the request runs. For a POST request, use a full URL and give
the content type as text, for example
`http_post(url, "name=Ada", "application/x-www-form-urlencoded")`.

### Windows and buttons: the `gui_*` calls (Windows)

| Call | Gives back | Notes |
|------|------------|-------|
| `gui_open(title, width, height)` | `bool` | opens a window; `true` on success |
| `gui_label(x, y, text)` | `i32` | adds a text label; returns its id |
| `gui_button(x, y, w, h, text)` | `i32` | adds a button; returns its id |
| `gui_entry(x, y, w, initial_text)` | `i32` | adds a text box; returns its id |
| `gui_set_text(id, text)` | `bool` | changes the text of a label or text box |
| `gui_text(id)` | `str` | reads the text of a text box (or label) |
| `gui_wait()` | `i32` | waits for an event; returns the clicked button's id, `0` when the window is closed, or `-1` when no window is open |
| `gui_close()` | nothing | closes the window |

Widget calls return an id of 100 or more. Use that id for `gui_set_text`,
`gui_text`, and the value from `gui_wait()`. An unknown id gives `false` or
`""`. The window is a normal Windows window; a console window also stays open
(the compiler does not pass `-mwindows`). On other systems these calls are
stubs: `gui_open` gives `false`, `gui_wait()` gives `-1`, and the rest give
`0`, `false`, or `""`.

```strix
opened = gui_open("Strix says hello", 420, 220)
if !opened:
    print("could not open a window")
    exit(1)
gui_label(20, 20, "Your name:")
name_box = gui_entry(20, 48, 360, "")
greet_button = gui_button(20, 90, 110, 32, "Greet")
result = gui_label(20, 140, "Type a name and click Greet.")
while true:
    event = gui_wait()
    if event == 0:
        break
    if event == greet_button:
        name = gui_text(name_box)
        if name == "":
            name = "world"
        gui_set_text(result, "Hello, {name}!")
gui_close()
```

This is the program in `examples/gui.st`. It compiles without warnings. The
window itself was not opened, clicked, or typed into during the automated
v8.0 checks, so its visual behavior is not verified yet. The safe fallback
calls (an unknown id and `gui_wait()` with no window) were run-tested.

---

## 21. Time, random numbers, text, arrays, folders, and URLs (v9.0)

These calls are built in. They need no `use` line. This release was built and
tested on Windows only: the C code for other systems exists, but it was not
compiled or run for v9.0. Like other built-ins (`len`, `sqrt`), these names are
reserved: user functions and library exports cannot reuse them, but variables
with those names still work. Names were chosen so no bundled library export
collides with them.

### Time and sleep

| Call | Gives back | Notes |
|------|------------|-------|
| `time_now()` | `i64` | seconds since 1 January 1970 (UTC) |
| `time_ms()` | `i64` | milliseconds since 1 January 1970 (UTC) |
| `sleep_ms(ms)` | nothing | waits `ms` milliseconds; 0 or less returns at once |

```strix
print(time_now() > 1700000000, time_ms() > 0)
sleep_ms(50)
print("done")
```

Output:

```text
true true
done
```

Values change with the clock. `time_now` and `time_ms` are whole numbers
(`i64`), so they can hold large values.

### Random numbers

| Call | Gives back | Notes |
|------|------------|-------|
| `random_seed(seed)` | nothing | sets the starting state; the same seed repeats the same numbers |
| `random()` | `i32` | a pseudo-random number from 0 to 2147483647 |
| `random_int(lo, hi)` | `i32` | a pseudo-random number from `lo` to `hi`, including both ends; gives `lo` when `lo >= hi` |

```strix
random_seed(42)
a = random_int(1, 6)
b = random()
print(a >= 1 && a <= 6, b >= 0)
```

Output:

```text
true true
```

The generator is xorshift64*: fast and repeatable, not secure. Do not use
it for passwords or keys. Without a `random_seed` call, the first number is
seeded from the clock.

One literal rule also applies here: a plain `-2147483648` is read as `i64`
before the call. To use the full range, write `lo = i32(-2147483648)`, then
`random_int(lo, 2147483647)`.

### More text calls

| Call | Gives back | Notes |
|------|------------|-------|
| `replace(text, old, new)` | `str` | replaces every non-overlapping `old` with `new`; empty `old` gives a copy of `text` |
| `count(text, part)` | `i32` | counts non-overlapping `part`; empty `part` gives 0 |
| `split_get(text, sep, index)` | `str` | the piece at 0-based `index`; `""` when out of range; empty `sep` gives all of `text` for index 0 |
| `split_count(text, sep)` | `i32` | number of pieces; empty `sep` gives 1 |
| `pad_start(text, width, fill)` | `str` | adds `fill` on the left up to `width` bytes; returns `text` when already wide enough or `fill` is empty |
| `pad_end(text, width, fill)` | `str` | the same on the right |

```strix
line = "red,green,blue"
print(split_count(line, ","), split_get(line, ",", 1))
print(replace(line, "green", "yellow"), count(line, ","))
print(pad_start("7", 3, "0"), pad_end("hi", 5, "."))
```

Output:

```text
3 green
red,yellow,blue 2
007 hi...
```

`replace`, `split_get`, and padding make new strings; like other Strix
strings their memory is not freed.

### Arrays: join, sum, and sort

| Call | Gives back | Notes |
|------|------------|-------|
| `join_text(items, sep)` | `str` | joins an array of `str` with `sep` between items |
| `sum(items)` | same item type | adds an array of whole numbers or decimal numbers |
| `sort(items)` | nothing | sorts an array in place, from small to large; works on arrays of whole numbers, decimal numbers, or `str` |

```strix
names = ["Ada", "Bob", "Cy"]
print(join_text(names, ", "))
numbers = [5, 2, 9, 1]
sort(numbers)
print(numbers[0], numbers[3], sum(numbers))
words = ["pear", "apple", "fig"]
sort(words)
print(join_text(words, "|"))
```

Output:

```text
Ada, Bob, Cy
1 9 17
apple|fig|pear
```

`sort` changes the array you pass; it returns nothing. A whole-number `sum`
keeps the item type: an `i32` array can overflow, and a large literal makes
the array `i64`. `sort` works only on local arrays (array parameters and
returns are still not allowed). Do not sort decimal arrays that contain NaN
(not a number): the order of NaN values is not defined.

### Folders, paths, and file size

| Call | Gives back | Notes |
|------|------------|-------|
| `read_dir(path)` | `str` | names in the folder, sorted, one per line; `""` when empty or missing; no `.` or `..` |
| `file_size(path)` | `i64` | size in bytes for a file; `-1` when missing or when `path` is a folder |
| `current_dir()` | `str` | the current working folder |
| `path_join(folder, name)` | `str` | joins two path parts with `/`; does not add a second slash if one is already there |
| `remove_dir(path)` | `bool` | removes an empty folder; `false` when missing or not empty |

```strix
folder = "strix_dir_demo"
print(make_dir(folder))
path = path_join(folder, "note.txt")
write_file(path, "hello")
print(file_size(path), read_dir(folder))
remove_file(path)
print(remove_dir(folder))
```

Output:

```text
true
5 note.txt
true
```

`read_dir` lists one folder only; it does not walk into subfolders. Folder
names are bytes from the system. `path_join("", "a")` gives `"a"`, and
`path_join("a", "")` gives `"a"`. `path_join("a/", "/b")` gives `"a/b"`:
slashes at the join point are never doubled.

### URL text

| Call | Gives back | Notes |
|------|------------|-------|
| `url_escape(text)` | `str` | replaces bytes outside letters, digits, `-`, `_`, `.`, `~` with `%XX`; a space becomes `%20` |
| `url_unescape(text)` | `str` | turns `%XX` back into a byte; a `+` becomes a space |

```strix
print(url_escape("a b+c"), url_unescape("a%20b+c"))
```

Output:

```text
a%20b%2Bc a b c
```

Use `url_escape` for query values before you add them to a URL for
`http_get`. The output is UTF-8 bytes, encoded one byte at a time.
`url_unescape("%00")` makes a zero byte, and Strix text ends at the first zero
byte, so decode only text you trust.

---

## 22. Things Strix v15.0 does not do yet

| Not ready yet | What to do instead |
|---------------|--------------------|
| A `fn` parameter whose type is only clear from the operations inside the body, with no calls to show it | Call the function with a value, or write the type: `fn f(n: i64):` |
| Tabs for indentation | Use spaces (4 for each level) |
| Array function parameters and returns | Pass single values, or use a struct |
| Copying a whole array with `b = a` | Write the items out: `b = [a[0], a[1]]` |
| Printing a struct | Print the fields: `print("{p.x} {p.y}")` |
| Comparing structs with `==` | Compare the fields one by one |
| Struct fields that are arrays | Use separate variables |
| Nested arrays like `[[i32]]` | Use separate arrays |
| Arrays of structs with `in` | Compare a field in a loop |
| Dynamic lists and maps (grow and shrink at run time) | Use a fixed array with enough items |
| Array bounds checks | Keep indexes between `0` and `len - 1` |
| `print("n = " + number)` | Use `print("n = {number}")` or `str(number)` |
| Quote marks inside `{...}` in a string | Store the text in a variable first |
| Changing one character in text (`text[0] = "x"`) or a slice | Text values cannot change (E0306/E0304). Build new text with `+`, `replace`, or `replace_once` |
| Text slices with a step, or negative positions counted from the end | Write `text[start:end]`; a negative start or end counts as 0, and `text[-1]` gives `""`. Take pieces with `substr` or `char_at` if you need more |
| Conditional values whose branches have different types | Give both branches the same type (E0347). An integer literal adapts to `i64` when the other branch is `i64` |
| Freeing memory from strings (`+`, `+=`, `{...}`, `upper`, `read_file`, ...) | Fine for small programs |
| Unsigned types like `u32` and `u64`, and 32-bit types like `f32` | Use `i32` or `i64`. Decimal numbers need no type note |
| Library functions that take or return arrays | Pass single values to library functions; arrays work only as local variables in the program that uses the library |
| Two libraries with the same struct name | Rename one struct. Library structs share one global type name space |
| Renaming an import (`use math as m`) | Use the library name as written: the name comes from `use` or from the file name |
| Top-level code in a library file | Move the code into a `fn`. A library holds only `fn` declarations, `use` lines, and structs (E0505) |
| A library function named like a built-in (`sqrt`, `len`, ...) | Pick another name for the library function (E0508). Built-ins are always available without a library |
| Downloading libraries from the internet, or a package manager | Put `.st` library files in a `lib` folder or point `STRIX_STD` to your library folder. The bundled 261 libraries come with the compiler |
| Fast `s += text` in a long loop | Strix strings are immutable and never freed, so each `+=` copies the whole string. For 50,000 appends, Strix took about 1.48 s while Python took about 0.08 s. Build big text in a library helper or print pieces separately |
| HTTP calls or a window on Linux or macOS | In v8.0 through v15.0 these calls are stubs on other systems: requests give `""` and status `0`; `gui_open` gives `false` and `gui_wait()` gives `-1`. Build and run those programs on Windows |
| A window app with no console window | A console window stays open next to the window; there is no `-mwindows` flag yet. Window interaction was not visually tested in v8.0 through v15.0 |
| Secure random numbers, dates and calendars, or walking subfolders | `random` is fast but not secure; use `time_now`/`time_ms` numbers directly, and call `read_dir` on each folder yourself |
| v9.0 time, random, folder, path, and URL calls on Linux or macOS | The C code for other systems exists, but v9.0 through v15.0 were compiled and run on Windows only. Run and test those calls on another system before you depend on them there |
| A global logger registry, timed rotation, or network/email log handlers | The `logging` library is stateless: pass the level, threshold, template, path, and time to each call. It gives stream text, file handlers, and size-based rotating files with UTC time. Like v9.0, it was run on Windows only |
| Streaming SHA/HMAC, binary files, recursive globbing, or true FIGlet fonts | The v11.0 digest calls hash a whole text string in one call; `shutil` copies text files; `glob` checks one folder; `pyfiglet` uses its built-in 4x5 ASCII block font. `statistics` and `random` choices read comma-separated text (spaces trimmed, empty fields ignored where noted), tables use comma cells without quoting, and `rich`/`tqdm` produce plain text without colors or terminal control. v12.0 library calls also stay scalar: list-style input uses comma text, and there are no file, network, or binary features inside the new helpers. Some loops still run once per item in a range, so keep inputs reasonable. `math.comb`, `math.perm`, `cs_collections.next_capacity`, `cs_collections.capacity_for_load`, and `cs_linq.count_multiples_range` return `-1` when the result does not fit in the return type |
| Nested block comments, a block comment inside a line comment, or secure random decimals | Block comments do not nest: `/* a /* b */` ends at the first `*/`. An unterminated block comment gives E0108. `random_float` uses the seeded 32-bit generator of `random`, so it is fast but not secure; if `hi <= lo` it gives `lo`. `copy_path` and `move_path` work on files, not folders, and return `false` on failure |
| Sorting only part of an array, or sorting by a custom key | `sort` sorts the whole array from small to large; copy the part you want into a new array first |
| A guaranteed left-to-right order for values inside one `print(a, b)` or one string `"{a} {b}"` | Values are computed from right to left (as C does for function arguments). If the order matters, call the functions in their own lines first, then print the results. For example, call `http_get` in its own statement, then read `http_status()` |

---

## 23. Libraries and modules (since v3.0, catalog v15.0)

A **library** is a `.st` file with ready-made functions. A **module** is a
library that your program loads with `use`. Write `use` at the top of your
file, then call the functions with the module name in front.

### Using a bundled library

```strix
use math
use base64
use cs_linq

print(math.gcd(48, 18), math.isqrt(50))
print(base64.encode("strix"))
print(cs_linq.sum_to(100))
```

Output:

```text
6 7
c3RyaXg=
5050
```

- `use math` loads the bundled library named `math`.
- `math.gcd(48, 18)` calls the function `gcd` from `math`. The library name
  and the function name are joined with a dot.
- `use` is a keyword. It must be at the top level of the file, outside every
  function and block. A `use` inside a function or block is error E0506.
- A library function must always be called with its module name. A bare call
  like `gcd(12, 8)` does not find library functions; it only finds built-ins
  and functions in your own file.

`strixc` comes with **261 bundled libraries**:

| Group | Count | Folder | Names |
|-------|-------|--------|-------|
| Python-inspired | 201 | `lib/python/` | plain names such as `math`, `json`, `base64` |
| C++-inspired | 30 | `lib/cpp/` | names that start with `cpp_`, such as `cpp_algorithm` |
| C#-inspired | 30 | `lib/cs/` | names that start with `cs_`, such as `cs_linq` |

See [LIBRARIES.md](LIBRARIES.md) for the full catalog: what every library is a
port of and the functions it gives you. The bundled libraries are **compact
ports**: each gives a small, useful subset of the original library, in pure
Strix. The hashing and cipher modules (for example `hashlib`, `hmac`,
`secrets`, and the legacy cipher calls in `cs_crypto`) are teaching subsets
and are **not** safe for real security work; the SHA-256, SHA-1, MD5, and
HMAC-SHA256 calls in `hashlib`, `hmac`, and `cs_crypto` give real digests.
`zxcvbn` is a simple strength heuristic. The v7.0 additions
have their own limits: `zlib` gives checksums only (no compression), `h3` uses
a simplified grid index, `convertdate` covers Gregorian dates and Julian day
numbers only, `jinja2`/`chevron` only substitute simple variables, and
`geopy`/`geographiclib` use a spherical Earth model. [LIBRARIES.md](LIBRARIES.md)
lists the limits in one place, and [FIDELITY.md](FIDELITY.md) records the
100-round fidelity pass that checks every library. The v8.0 file, HTTP, and
window calls and the v9.0 time, random, text, array, folder, and URL calls are
built in and do not change the number of libraries. The v10.0 `logging`
library is a full stateless module: it gives the full stateless core of
Python's logging module (levels, record templates, `%`-formatting, JSON
lines, filters, stream text, file handlers, and size-based rotating files).
It uses UTC time and has no global logger registry, so pass the settings to
each call. The v11.0 pass keeps the same 261 libraries and upgrades 16 of
them: `hashlib` (real SHA-256, SHA-1, and MD5), `hmac` (HMAC-SHA256 and
`verify_sha256`), `cs_crypto` digest wrappers, `cmath` complex arithmetic,
`statistics` list statistics, `random` choices and ranges, `json` unescape,
typed extractors, and array helpers, `pathlib` suffix helpers, `glob` folder
matching, `shutil` real text-file copy and move, `pyfiglet` block banners, and
`rich`, `tqdm`, `prettytable`, `terminaltables`, `tabulate` renderers.

The v12.0 pass expands **all 261 libraries** with **1,740 new public
functions** (1,823 before, 3,563 now; every library has at least 9 public
functions). New calls cover math and number theory (`math.factorial`,
`math.comb`, `math.is_prime`), regex and text helpers (`re.digits_only`,
`re.normalize_spaces`), CSV and JSON tools (`csv.field_index`,
`csv.row_sum_numeric`, `json.minify`), date and calendar arithmetic
(`datetime.month_name`, `datetime.add_months`, `calendar.quarter`), fractions
and validators, seeded utilities, C++-style algorithms
(`cpp_algorithm.clamp_decimal`, `cpp_string.is_palindrome`), and C#-style
collections (`cs_linq.sum_multiples`, `cs_collections.load_factor_percent`).
All new helpers stay scalar and pure Strix: there are no new generated
built-ins, no new libraries, and no arrays in public signatures; list-style
input uses comma-separated text where needed, and large algorithms are
bounded. [LIBRARIES.md](LIBRARIES.md) lists every public function.

```strix
use hashlib
use hmac
use statistics

print(hashlib.sha256_hex("abc"))
tag = hmac.hmac_sha256_hex("key", "abc")
print(hmac.verify_sha256("key", "abc", tag))
print(statistics.mean("1,2,3,4"), statistics.median("1,2,3,4"))
```

Output:

```text
ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad
true
2.5 2.5
```

v11.0 library call rules:

- Library calls still take and return single values; list-style input is
  comma-separated text. `statistics` ignores empty fields and trims spaces;
  `random.choice` and `weighted_index` trim items; table libraries use
  newline rows and comma cells (no quoting).
- `cmath` calls take a real and an imaginary part as two decimal numbers;
  division by the zero pair gives `0.0`, `pow_real`/`pow_imag` give `1` and
  `0` for a zero base with a zero exponent, and `sqrt_real`/`sqrt_imag` give
  the principal square root.
- `hashlib` and `hmac` hash the whole text in one call; `hmac.verify_sha256`
  is case-insensitive and ignores spaces in the hex tag. `json.escape_string`
  writes control bytes as `\u00XX`; `json.extract_string` unescapes text;
  `json.unescape_string` turns surrogate halves into `?` and drops a NUL code
  (Strix text cannot hold zero bytes); `json.array_length` and
  `json.array_item` read top-level arrays only, and `json.array_item` gives
  `""` for a malformed array, negative index, or index past the end.
- `glob.match_folder`, `count_folder`, and `first_folder` check one folder
  through `read_dir` (sorted, non-recursive) with `fnmatch` patterns.
  `shutil.copy_file`, `copy_if_exists`, `move_file`, and `touch_file` return
  `bool`; copies are for text files; moving a file to itself gives `true`.
  `shutil.copy_if_exists` gives `true` when the source is missing (it skips
  the copy). `shutil.touch_file` leaves an existing file alone and gives
  `false` for a folder or failed write.
- `random` stays stateless and repeatable: every call takes the seed; use
  `next_seed` to advance it. `shuffle_order` returns a comma list of unique
  indices; `gauss` uses Box-Muller; `randrange` uses a seed, start, stop, and
  stride (a zero stride returns start).
- `pyfiglet.banner` and `banner_with` draw a 4x5 ASCII block font for A-Z,
  0-9, space, and common punctuation; `rich`, `tqdm`, and the table libraries
  return plain text (no colors or terminal control).

v12.0 expanded-library example:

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

Output:

```text
120 10 true
122 a b
2 6.5
December 29 2024-02-29
18 120
```

Python's `struct` module is named **`pystruct`** here, because `struct` is a
Strix keyword. Use `use pystruct` and `pystruct.calcsize("3i")`.

The `logging` library:

```strix
use logging
print(logging.debug("app", "starting"))
print(logging.warning("app", "disk low"))
print(logging.format_message("port=%d", "8080"))
print(logging.format_record(logging.basic_format(), 20, "app", "ready", 0, "main", 1))
```

Output:

```text
DEBUG:app:starting
WARNING:app:disk low
port=8080
INFO:app:ready
```

Call rules and limits:

- `format_message(template, value)` fills only the first `%s`, `%r`, `%d`,
  `%i`, or `%f`; later placeholders stay written. `%%` gives a literal `%`.
- `format_values(template, values)` takes the values joined by `|`, in order.
  A value cannot contain `|`; missing values become empty text and extra
  values are ignored.
- Width and precision flags such as `%5d` or `%.2f` are not supported. `%d`
  and `%i` use whole-number text, `%f` uses decimal text, and unknown codes
  stay written.
- `%r` puts single quotes around text and escapes backslashes, quotes,
  newlines, tabs, carriage returns, and control bytes as `\xHH` (for example
  `\x01` or `\x7f`).
- Record templates accept conversions `s`, `d`, and `r` for `%(asctime)s`,
  `%(created)s`, `%(msecs)d`, `%(levelname)s`, `%(levelno)d`, `%(name)s`,
  `%(message)s`, `%(funcName)s`, and `%(lineno)d`; unknown fields stay
  written. `format_record_named` uses `NOTSET` for an unknown level name,
  while `emit_named_if` and `log_file_named` give `""` and `false` for
  unknown names.
- `created` prints seconds with three decimals and handles negative times
  (for example `-0.001` for -1 ms). All time text is UTC.
- `format_json` gives one compact line with `asctime`, `levelname`, `levelno`,
  `name`, `message`, `funcName`, and `lineno`. Quotes and backslashes are
  escaped, newline, carriage return, and tab use `\n`, `\r`, `\t`, and other
  bytes below 32 use `\u00XX`. Bytes above ASCII are copied as-is, so use
  UTF-8 text for valid JSON.
- File handlers return `true` when they write or filter out a record, and
  `false` for an unknown level name or a write error. `rotate_file` refuses
  `backups < 1` (returns `false`); `log_rotating` and `log_rotating_simple`
  turn rotation off when `max_bytes <= 0` or `backups <= 0` and append
  instead.

### Your own library file

Write `use "file.st"`, with the path in quotes. The module name is the file
name without `.st`.

```strix
// helpers.st
fn double(x: i32) -> i32:
    return x * 2

fn quadruple(x: i32) -> i32:
    return double(double(x))
```

```strix
// main.st
use "helpers.st"
print(helpers.double(5), helpers.quadruple(5))
```

Output:

```text
10 20
```

Inside a library, a function calls another function of the same library by
its plain name (`double(double(x))`). A library can also use bundled libraries:
write `use math` at its top, then call `math.gcd(...)`. Two libraries may have
functions with the same name; each library has its own namespace.

### Rules for library files

- A library file holds only top-level `fn` declarations, `use` lines, and
  `struct` declarations. Top-level statements (including `const` and `print`)
  are error E0505. Move the code into a `fn`.
- A library function cannot be named like a built-in (`sqrt`, `len`, `str`, ...).
  Built-ins are always there without a library, so the name is refused with
  E0508. Pick another name for the library function.
- Give library functions type notes, or call them in the program so Strix can
  work out the types. A library function that is never called and has no type
  notes gets E0357 (parameter) or E0358 (return). Every bundled library
  function has type notes.
- Library functions follow the normal Strix rules. They cannot take or return
  arrays, and they do not print. They see only their parameters and local
  variables.
- Structs from libraries share one global type name space with your program
  and with other libraries, so struct names must be unique.
- There is no import alias syntax: the module name comes from `use` or from
  the file name.
- Library functions are checked like every other function. Wrong types,
  missing returns, and the other normal errors also apply inside a library.

### Where `strixc` looks for libraries

For `use name` (no quotes), `strixc` searches **library folders first**, then
the plain folders:

1. The `lib` folders: the folder of the file you compile, the current folder
   and its parent folder, the folder named by the `STRIX_STD` environment
   variable, and the compiler's folder. Under each of those, `strixc` checks
   `lib`, `lib/python`, `lib/cpp`, and `lib/cs`.
2. The plain folders themselves (the same base folders, without `lib`), so a
   project can keep a library next to its code (`use helpers` finds
   `helpers.st` beside your program).

Library folders come first on purpose: in `examples/modules.st`, `use math`
loads the bundled `lib/python/math.st`, not `examples/math.st` (a program with
the same name that happens to sit beside it).

For `use "file.st"` (with quotes), `strixc` looks next to the file that has
the `use` line first, then in the same folders.

To use your own library folder, set `STRIX_STD` before you run `strixc`:

```bat
set STRIX_STD=C:\my-strix-libs
strixc app.st
```

In Git Bash or PowerShell the spelling is `STRIX_STD=/c/my-strix-libs` or
`$env:STRIX_STD = "C:\my-strix-libs"`.

### Listing the libraries: `strixc libs`

```bash
strixc libs
```

Shortened output (the real list has all 261 names):

```text
Strix libraries (v15.0.0)

Python-inspired (201):
aniso8601  anytree  argparse  array  arrow
attrs  base64  beautifulsoup  binascii  bisect
... (all 201 names) ...

C++-inspired (30):
cpp_algorithm  cpp_bitset  cpp_charconv  cpp_chrono  cpp_cmath
... (all 30 names) ...

C#-inspired (30):
cs_array  cs_bitconverter  cs_buffer  cs_char  cs_collections
... (all 30 names) ...

total: 261 libraries in lib/
```

`strixc libs python`, `strixc libs cpp`, and `strixc libs cs` show one group.
An unknown group name prints an error and exits with code 2.

### Library errors

A missing library (E0500):

```text
error[E0500]: cannot find library `no_such_library`
 --> missing.st:1:5
  |
1 | use no_such_library
  |     ^^^^^^^^^^^^^^^ help: add `no_such_library.st` to a `lib` folder, or set `STRIX_STD` to your library folder
  |
error: found 1 error in missing.st
```

A function that a library does not have (E0502):

```text
error[E0502]: library `math` has no function `mean3`
 --> wrongfn.st:2:12
  |
2 | print(math.mean3(1.0, 2.0, 3.0))
  |            ^^^^^ help: check the name in docs/LIBRARIES.md, or look at the functions `math` defines
  |
error: found 1 error in wrongfn.st
```

A library cycle (E0504): `cycle_a.st` uses `cycle_b.st` and `cycle_b.st` uses
`cycle_a.st`:

```text
error[E0504]: library cycle: cycle_a -> cycle_b -> cycle_a
 --> cycle_b.st:1:5
  |
1 | use "cycle_a.st"
  |     ^^^^^^^ help: remove one `use` line so libraries do not import each other in a loop
  |
error: found 1 error in cyc.st
```

Wrong types inside a library point at the library file. Errors about a library
call use the module name you wrote, such as `math.gcd` in "`math.gcd` expects 2
arguments, but 1 was given". The table of all library error codes (E0500 to
E0509) is in section 18.

---

# Part B: Building and Running

## 1. The two layers

Strix has two separate steps. Keep them apart in your head:

```text
LAYER 1: Build the compiler (do this once)

  Go source files                    go build -o strixc.exe .
  (main.go, lexer/, parser/, ...)  --------------------------->  strixc.exe
                                                                 (the compiler)


LAYER 2: Compile a Strix program (do this for each program)

  hello.st   --->   strixc.exe   --->   C code in a temp folder
                                         (generated, then deleted)
                                           |
                                           |  gcc -Wall -Wextra -O3 out.c -o hello -lm -lwinhttp -luser32 -lgdi32
                                           v
                                        hello.exe   (your program)
```

- **Layer 1** needs **Go 1.27 or newer**. You do it once. After that you have
  `strixc.exe`.
- **Layer 2** needs `strixc.exe` and **gcc** (the MinGW-w64 C compiler). You
  do it for every program you write.

`strixc.exe` writes the C code into a temporary folder, calls `gcc` on it, and
deletes the folder. You never need to touch the C code, but you can look at it
with `--emit-c`, or keep it with `--keep-c` (see below). For a short guide
about compiling, read [COMPILING.md](COMPILING.md).

## 2. What you need

| Tool | Why | Where it is on this computer |
|------|-----|------------------------------|
| Go 1.27+ | builds `strixc.exe` (Layer 1) | `C:\Program Files\Go\bin\go.exe` |
| gcc (MinGW-w64) | builds your `.exe` (Layer 2) | already on PATH (`gcc` in cmd, PowerShell, and Git Bash) |

Check them:

```text
go version
gcc --version
```

If `go version` fails in Git Bash, Git Bash's PATH does not have Go yet. Use
the full path, or add it to PATH for that window:

```bash
export PATH="$PATH:/c/Program Files/Go/bin"
go version
```

## 3. The easy way: `build.cmd`

The project has a file named `build.cmd` in its main folder. It builds the
compiler for you on Windows.

Use it in one of these ways:

- Open the project folder in File Explorer and double-click `build.cmd`.
- Or open a terminal in the project folder and type `build.cmd`.

What `build.cmd` does, step by step:

1. It turns the command echo off, so the screen stays clean.
2. It looks for `go` on PATH.
3. If `go` is not on PATH, it tries `C:\Program Files\Go\bin\go.exe`.
4. If Go is still not found, it tells you to install Go from
   `https://go.dev/dl/` and stops.
5. It runs `go build -o strixc.exe .` in the project folder.
6. If that fails, it prints an error and stops.
7. If it works, it prints `Built strixc.exe` and a hint for the next step.

```text
build.cmd
Built strixc.exe
Try it: strixc examples\hello.st -o hello
```

Run `build.cmd` again any time you change the Go source code.

## 4. The manual way

### cmd or PowerShell (from the project folder)

```bat
go build -o strixc.exe .
```

If `go` is not on PATH:

```bat
"C:\Program Files\Go\bin\go.exe" build -o strixc.exe .
```

### Git Bash (from the project folder)

```bash
"/c/Program Files/Go/bin/go.exe" build -o strixc.exe .
```

The quotes matter because the path has a space in `Program Files`.

## 5. Compile and run a Strix program

Make `hello.st`:

```strix
print("hello, world")
```

### cmd or PowerShell

```bat
strixc hello.st -o hello
hello
```

Output:

```text
compiled hello.st -> hello
hello, world
```

In cmd you can type `hello`. If you are in PowerShell, type `.\hello` (or
`.\hello.exe`).

### Git Bash

```bash
./strixc.exe hello.st -o hello
./hello.exe
```

Output:

```text
compiled hello.st -> hello
hello, world
```

If you do not give `-o`, the program is named after the `.st` file:
`strixc hello.st` makes `hello.exe`.

### Compile and run at once: `strixc run`

To compile and start the program right away, use `run`:

```bat
strixc run hello.st
```

```text
hello, world
```

`run` builds the program in a temp folder and runs it. The program's input
comes from your keyboard, and its output goes to the screen. You get no
`compiled ...` line, and no `.exe` is kept. `run` is the fastest way to test a
program. `-o`, `--keep-c`, `--emit-c`, and `--tokens` cannot be used with
`run`.

## 6. `strixc` command line flags

```text
strixc - the Strix compiler (v15.0)

usage:
  strixc <file.st> [options]     compile a Strix file to an .exe
  strixc run <file.st>           compile and run it at once
  strixc check <file.st>         check a file without building
  strixc libs [group]            list the bundled libraries (python, cpp, cs)

options:
  -o <name>     name of the output binary (default: the file name without .st)
  --keep-c      keep the generated C code next to the output (as <name>.c)
  --emit-c      print the generated C code and exit
  --tokens      print the token list and exit
  --opt <0-3>   gcc optimization level (default: 3)
  --native      tune the build for this CPU (-march=native; not portable)
  --debug       debug build: -O0 and -g (or use --opt to pick a level)
  --version     print the version and exit
  -h, --help    show this help

strixc turns the .st file into C, then calls gcc to make the .exe for you.
```

| Flag | What it does |
|------|--------------|
| `<file.st>` | the program to compile. The name must end with `.st` |
| `strixc run <file.st>` | compile in a temp folder and run the program at once. Input comes from the keyboard (stdin), output goes to the screen, and the exit code is the program's |
| `strixc check <file.st>` | check the file (lexer, parser, libraries, types) without calling gcc. Prints `ok <file>` and exits 0 when clean; shows the normal errors and exits 1 when not |
| `strixc libs [group]` | list the bundled libraries: all 261, or one group (`python`, `cpp`, `cs`). Needs no `.st` file |
| `-o <name>` | name of the output program (also accepted as `--output`) |
| `--keep-c` | also save the generated C next to the output, as `<name>.c` (for example `hello.c`) |
| `--emit-c` | print the C code on the screen and stop. `gcc` is not called |
| `--tokens` | print the list of tokens (words and symbols) from the lexer. For debugging the compiler |
| `--opt <0-3>` | gcc optimization level (default `3`). Invalid or missing level exits 2 |
| `--native` | add `-march=native` to gcc for this CPU. The program may not run on older or different CPUs |
| `--debug` | debug build with `-g`; sets `-O0` unless `--opt` is also given. Allowed with normal compile and with `run` |
| `--version` | print `strixc 15.0.0` |
| `-h`, `--help` | print the help text |

Exit codes: `0` = success, `1` = compile errors or C compile failed, `2` = bad
usage (unknown flag, missing file, file does not end with `.st`).

### Looking at the C code

```bash
./strixc.exe examples/hello.st --emit-c
```

```c
// Generated by Strix v15.0 from examples/hello.st. Do not edit by hand.
#include <stdint.h>
#include <stdbool.h>
#include <stdarg.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <ctype.h>
#include <math.h>

// Command-line arguments (v8.0): arg_count() and arg_at(i), 0-based.
static int strix_argc_value = 0;
static char **strix_argv_value = NULL;
static void strix_args_init(int argc, char **argv) {
    strix_argc_value = argc;
    strix_argv_value = argv;
}
static inline int32_t strix_arg_count(void) {
    return strix_argc_value > 1 ? (int32_t)(strix_argc_value - 1) : 0;
}
static inline const char *strix_arg_at(int32_t i) {
    if (strix_argv_value == NULL || i < 0 || i + 1 >= strix_argc_value) return "";
    return strix_argv_value[i + 1];
}

int main(int argc, char **argv) {
    strix_args_init(argc, argv);
    printf("hello, world\n");
    return 0;
}
```

`--emit-c` is useful to see what Strix made. You can also save it and compile
it yourself:

```bash
./strixc.exe examples/hello.st --emit-c > hello.c
gcc -Wall -Wextra -O3 hello.c -o hello -lm -lwinhttp -luser32 -lgdi32
```

On Windows, `strixc` adds `-lwinhttp -luser32 -lgdi32` for HTTP and window
programs. Other systems use only `-lm`.

Do you want `strixc` to keep the C file for you while it builds the `.exe`?
Use `--keep-c`:

```bash
./strixc.exe hello.st --keep-c
```

```text
kept C in hello.c
compiled hello.st -> hello
```

Now `hello.c` is next to `hello.exe`. Without `--keep-c`, the C goes to a temp
folder and is deleted after gcc finishes.

## 7. Run the tests

The tests check the compiler itself: the lexer, the parser, the checker, the C
code it makes, the error messages, and compiled programs that must print
exactly the right output.

```bash
"/c/Program Files/Go/bin/go.exe" test ./... -timeout 300s
```

or, when `go` is on PATH:

```text
go test ./... -timeout 300s
```

There are 41 golden cases: 30 clean programs and 11 error files. The clean cases
include `py_fn` (Python-style `fn` functions), `infer` (type inference),
`nested_if` (which `if` takes an `else` or `elif`), `modules` (using bundled
libraries), and `text_tools` (the new text built-ins); the error files include
`errors_py`, `errors_tab`, and `errors_def` (the hint that `def` is not Strix).
`tests/infer_test.go` also checks a long chain of 320 `fn` functions.
`tests/modules_test.go` checks the library catalog (201 Python-inspired,
30 C++-inspired, and 30 C#-inspired libraries), loads and compiles every
library, and checks local libraries and the library error messages.
`capabilities_test.go` tests the v8.0 file, argument, and environment calls, real
HTTP GET and POST through a local Go test server, safe GUI fallbacks, warning-free
compilation of every `gui_*` call, new built-in type errors, and type inference.
`toolkit_test.go` tests the v9.0 time, random, text, array, folder, URL, and path
calls, their type errors, and their type inference. `logging_test.go` builds and
runs a program that uses every function of the v10.0 `logging` library, checks
levels, templates, negative times, control-character escaping, JSON, file
handlers, and rotation, and checks 64 output lines. `library_architecture_test.go`
tests the v11.0 built-ins plus real digest, HMAC, glob, and shutil file
operations; `library_features_test.go` (`TestCLIv12LibraryFeatures`) builds and
runs a 27-library sample of the v12.0 expansion across all 10 batches;
`TestLibraryDocsMatchExports` in `tests/modules_test.go` checks that each
catalog entry's Functions list matches its public exports, and
`TestLibraryArchitectureScale` enforces the 3,500-public-function total and
9-per-library minimum. `language_features_test.go` (`TestCLIv13LanguageFeatures`
and `TestV13BuiltinChecks`) builds and runs the v13.0 syntax additions and all
16 new built-ins with real files, and checks their type errors and untyped
inference; `lexer/lexer_test.go` covers block comments, digit separators, and
binary/octal literals; `tests/cases/num_bases.st` checks them end to end.
`language_v14_test.go` tests the v14.0 features: `not in`, `++`/`--`, switch
ranges (with E0346 checks), and the 8 new built-ins with type-error cases.
`language_v15_test.go` tests the v15.0 features: text indexing, slices, and
conditional values, with E0320/E0347/E0259/E0306/E0326/E0325/E0213/E0304 error
checks. `talk_game_test.go` builds and runs the endless talking game example
`examples/talk_game.st` with a scripted conversation and checks the commands,
riddle round, name memory, and clean goodbye on quit and end of input.
`block_comment_err` and `base_digits_err` lock the new error goldens.

What is where:

| Folder | What it holds |
|--------|---------------|
| `tests/cases/` | one `.st` file per test. `name.out` is the expected output of the compiled program. `name.err` is the expected error text. `name.c` (optional) is the expected generated C |
| `tests/e2e_test.go` | runs every case: compile with gcc, run, compare output |
| `tests/infer_test.go` | generates a 320-deep chain of `fn` functions and checks that type inference reaches the top |
| `tests/modules_test.go` | checks the library catalog, loads and compiles all 261 libraries, checks local library files and library errors |
| `tools/fidelity/` | 100-round library and built-in fidelity pass (`go run ./tools/fidelity -rounds 100`); report in [FIDELITY.md](FIDELITY.md) |
| `benchmarks/` | equivalent Strix, C, and Python benchmarks (`python benchmarks/run_benchmarks.py`); results in [BENCHMARKS.md](BENCHMARKS.md) |
| `main_test.go`, `main_prompt_test.go`, `capabilities_test.go`, `toolkit_test.go`, `logging_test.go`, `library_architecture_test.go`, `library_features_test.go`, `language_features_test.go`, `language_v14_test.go`, `language_v15_test.go` | test the command line, flags, colors on a pipe, the build-anyway question, `strixc libs`, the v8.0/v9.0 built-ins, the v10.0 logging library, the v11.0 built-ins and upgraded libraries, the v12.0 library expansion across all 10 batches, and the v13.0/v14.0/v15.0 syntax and built-ins |
| `console_windows_test.go` | starts a real (hidden) Windows console and checks the error colors cell by cell and both prompt answers (`n` does not build; `y` builds a debug program that runs) |
| `lexer/lexer_test.go`, `diag/diag_test.go` | unit tests for the lexer and the error printer |

After you change the compiler output on purpose, rewrite the golden files:

```bash
STRIX_UPDATE=1 "/c/Program Files/Go/bin/go.exe" test ./tests/
```

This rewrites `tests/cases/*.c` and `*.err`. Always look at the changes with
`git diff` before you commit.

### Colors and the prompt in a real console

Colors and the build-anyway question are tested in a real console, not only in
theory. `console_windows_test.go` starts a copy of the test program in a new,
hidden Windows console window. It writes the compiler output to that console,
reads the screen buffer back, and checks the color of each part cell by cell:
the red error code, the bold message, the cyan `-->`, the blue line numbers and
`|`, the red `^` marks, the green `help:` label, and the summary. It also
checks the build-anyway question in both directions:

- An answer of `n` (or Enter) must not build and must not write the `.exe`.
- An answer of `y` must print `note: building with errors (debug build)`,
  compile the program, and the debug program must run.

To run only that test:

```bash
"/c/Program Files/Go/bin/go.exe" test -run TestConsoleColorsAndPrompt .
```

A pipe must stay plain: `main_test.go` checks that error output sent to a pipe
has no color codes at all.

## 8. Troubleshooting

| Message or problem | Cause | Fix |
|--------------------|-------|-----|
| `go : command not found` in Git Bash | Go is not on Git Bash's PATH | Use `"/c/Program Files/Go/bin/go.exe"` or `export PATH="$PATH:/c/Program Files/Go/bin"` |
| `error: cannot find 'gcc'` | gcc is not installed or not on PATH | Install MinGW-w64 gcc, put it on PATH, or use `--emit-c` to see the C code without gcc |
| No colors and no `Build anyway?` question in Git Bash | Git Bash uses pipes, not a real Windows terminal | Run `strixc` in cmd, PowerShell, or Windows Terminal |
| `error: 'notes.txt' is not a Strix file; the file name must end with '.st'` | wrong file extension | Rename the file to end with `.st` |
| `error: C compilation failed` | gcc could not compile the generated C | Read the gcc lines above it. For a debug build with errors, fix the errors and build again. To report a problem, build with `--keep-c` and keep both files |
| `strixc : The term 'strixc' is not recognized` in PowerShell | PowerShell does not look in the current folder for programs | Type `.\strixc.exe hello.st`. In cmd, `strixc hello.st` works |
| `error: '--emit-c' cannot be used with 'run'` | a flag that `run` does not take | Use the flag without `run`: `strixc hello.st --emit-c` |
| `error: unknown option '--foo'` | wrong flag | Run `strixc --help` |
| `errors were found` and nothing was built | errors stop a normal build | Fix the errors the compiler lists, then build again |
| `error: cannot read ...` | the file is missing or the path is wrong | Check the file name and the folder you are in |

## 9. Where the compiler code lives

| Folder | Job |
|--------|-----|
| `main.go` | the `strixc` command: flags, errors on screen, call gcc |
| `lexer/` | turns text into tokens (words and symbols) with line and column |
| `ast/` | the tree that describes a program: expressions, statements, types |
| `parser/` | turns tokens into the tree. Reports syntax errors and recovers; handles `use` lines and `mod.fn(...)` calls |
| `loader/` | finds library files, loads them (including their own `use` lines), renames their functions, and resolves `mod.fn(...)` calls before checking |
| `check/` | checks names, types, constants, returns, loops, structs, arrays; works out the types left out by `fn` (`check/infer.go`) |
| `diag/` | the error list and the nice printer with lines and `^` marks |
| `codegen/` | turns the tree into readable C |
| `driver/` | runs the whole pipeline in order, keeps all errors |
| `lib/` | the 261 bundled libraries: `lib/python/` (201), `lib/cpp/` (30), `lib/cs/` (30) |
| `examples/` | ready-to-run Strix programs to try |
| `tests/` | the test cases and golden files |
| `docs/` | this guide, the compile guide (`COMPILING.md`), the library catalog (`LIBRARIES.md`), and the old v0.1 plan |
| `AGENT.md` | the project memory: status, decisions, error log, roadmap |

To learn more about how the compiler is built, read `AGENT.md`.

# The Strix Guide (v0.9)

Strix is a small programming language. It is easy to read, and it is fast.
A Strix program lives in a file that ends with `.st`.
The Strix compiler (`strixc`) turns your `.st` file into C code, and `gcc` turns
the C code into a normal program (`.exe` on Windows).

This guide has two parts:

- **Part A** teaches the language, with many small examples.
- **Part B** explains how to build the compiler and how to compile and run your
  programs.

Every example in this guide was compiled and run with `strixc` v0.9, and the
output shown is the real output.

---

# Part A: The Language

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
| `pi = 3.14`      | `f64` | number with a decimal   |
| `name = "strix"` | `str` | text                    |
| `ok = true`      | `bool`| `true` or `false`       |

```strix
n = 5
pi = 3.14
name = "strix"
ok = true
print("{n} is i32, {pi} is f64, {name} is str, {ok} is bool")
```

Output:

```text
5 is i32, 3.14 is f64, strix is str, true is bool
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
price: f64 = 10.0
age: i32 = 30
print(price)
print(age)
```

Output:

```text
10
30
```

**There is no `let` and no `mut` anymore.** Strix v0.9 removed them. If you
write them, the compiler reminds you what to write instead:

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

**Shadowing (a new variable in a block).** `{ }` makes a block. Inside a block:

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

---

## 3. Types

| Type      | C type       | Holds                                   |
|-----------|--------------|-----------------------------------------|
| `i32`     | `int32_t`    | whole number, about -2 billion to +2 billion |
| `i64`     | `int64_t`    | much bigger whole number                |
| `f64`     | `double`     | number with a decimal point             |
| `bool`    | `bool`       | `true` or `false`                       |
| `str`     | `const char *` | text                                  |
| `[T]`     | C array      | list of values of type `T`              |
| `struct`  | C struct     | a group of named fields                 |

**Types do not mix by themselves.** `i32 + f64` is an error:

```strix
x = 5
print(x + 1.0)
```

```text
error[E0314]: cannot use `+` between `i32` and `f64`
 --> mix.st:2:9
  |
2 | print(x + 1.0)
  |         ^ help: both sides must have the same type: convert one side with `f64(x)`, `i32(x)`, or `i64(x)`
  |
error: found 1 error in mix.st
```

**Casts change the type.** Write `f64(x)`, `i32(x)`, or `i64(x)`:

```strix
x = 5
print(f64(x) + 1.0)
y = f64(x) + 1.0
print(i32(y))
print(i64(7) * 1000000000)
```

Output:

```text
6
6
7000000000
```

`i32(y)` cuts off the decimal part. `i32(6.0)` is `6`.

---

## 4. Operators

From low precedence to high precedence (higher groups are done first):

| Group | Operators        | Notes                                              |
|-------|------------------|----------------------------------------------------|
| 1     | `\|\|`           | `or`: true if the left or the right side is true   |
| 2     | `&&`             | `and`: true if both sides are true                 |
| 3     | `== !=`          | equal / not equal                                  |
| 4     | `< <= > >=`      | less, less or equal, greater, greater or equal     |
| 5     | `+ -`            | add, subtract                                      |
| 6     | `* / %`          | multiply, divide, remainder                        |
| 7     | `- !`            | unary minus, `not`                                 |

Use `( )` to change the order.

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
- `==` and `!=` compare text for `str`. `<` and `>` do not work on `str`.
- `&&`, `||`, and `!` work on `bool` only.
- `==` and `!=` work on numbers, `bool`, and `str`. They do not work on
  arrays or structs.

---

## 5. Compound assignment

`+=`, `-=`, `*=`, `/=` and `%=` change a value using the old value.
They work on variables, fields, and array items.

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
- `==` and `!=` compare the text of two strings.
- `.len` gives the number of characters, as an `i32`.
- `\{` and `\}` print real braces without interpolation.

**Two forms of `print`:**

1. `print("text {expr} ...")` prints a string. Inside a string, `{expr}` is
   replaced by the value of the expression.
2. `print(value)` prints one value, for example a variable or a number.

```strix
print("a string")
print(42)
print(3.5)
print(true)
total = 7
print(total)
```

```text
a string
42
3.5
true
7
```

`bool` values print as `true` and `false`. Each `print` adds a new line.

```strix
x = 3.5
print("x = {x}")
name = "sam"
print("hi {name}")
```

```text
x = 3.5
hi sam
```

**Limits to know:**

- `print("text" + more)` does not work. `print("...")` needs a plain string in
  quotes. Use `{...}` inside the string (`print("I like {fruit}")`), or join
  the strings in a variable first (`msg = "I like " + fruit` then `print(msg)`).
- A string inside `{...}` cannot contain quote marks yet. Put the text in a
  variable first.
- Strings made with `+` are not freed from memory. For small programs this is
  fine.

---

## 7. if / else if / else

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

A function is a named piece of code. Make one with `fn`:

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

Rules:

- `fn name(param: type, ...) -> type { ... }` makes a function that gives a
  value back with `return`.
- With no `-> type`, the function gives nothing back. Use `return` with no
  value to leave early.
- Every parameter needs a type. Arguments must have the same type as the
  parameter.
- A whole number literal fits an `i64` parameter by itself:
  `big(5000000000)` works.
- A function with a return type must `return` on every path.
- Functions are declared at the top level, not inside other blocks.
- You can call a function before the line that declares it, or after it.
- Functions cannot see top-level variables. Give them values as parameters.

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
- `nums.len` is the number of items (an `i32`).
- `nums[i] = value` and `nums[i] += value` change an item.
- `for n in nums { ... }` visits each item. `n` is a copy.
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

These come with Strix:

| Call          | Works on               | Gives back          | Example              |
|---------------|------------------------|---------------------|----------------------|
| `abs(x)`      | `i32`, `i64`, `f64`    | the value without a minus sign | `abs(-5)` is `5` |
| `min(a, b)`   | `i32`, `i64`, `f64`    | the smaller value   | `min(3, 8)` is `3`   |
| `max(a, b)`   | `i32`, `i64`, `f64`    | the bigger value    | `max(3, 8)` is `8`   |
| `sqrt(x)`     | `f64`                  | square root (`f64`) | `sqrt(16.0)` is `4`  |

```strix
print("{abs(-5)} {abs(-2.5)} {min(3, 8)} {max(3, 8)} {min(2.5, 1.5)}")
print("{sqrt(16.0)} {sqrt(2.0) > 1.4}")
```

Output:

```text
5 2.5 3 8 1.5
4 true
```

`sqrt` needs an `f64`. Write `sqrt(f64(x))` for an `i32` value.
For `min` and `max`, both values must have the same type. All numbers in one
call should be the same type.

---

## 14. Comments

`//` starts a comment. The rest of the line is ignored by the compiler.

```strix
// This is a comment.
x = 5 // a comment can also come after code.
```

There are no `/* ... */` block comments in v0.9.

---

## 15. Errors

Strix does not stop at the first mistake. It finds **all** errors in the file
and shows them at once. Each error has a code, a clear message, the file name,
the line, the column, the source line, `^` marks under the bad part, and a
`help:` note that tells you how to fix it.

Example file `errors.st`:

```strix
x = 5
print(x + 1.0)
total = 0
total = true
print("value: {y}")
```

The compiler prints:

```text
error[E0314]: cannot use `+` between `i32` and `f64`
 --> errors.st:2:9
  |
2 | print(x + 1.0)
  |         ^ help: both sides must have the same type: convert one side with `f64(x)`, `i32(x)`, or `i64(x)`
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
- In a real terminal (cmd, PowerShell, Windows Terminal) the output has colors.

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

Exit codes: `0` means success, `1` means compile errors or C compile failed,
`2` means wrong command line usage.

---

## 16. A complete example program

This program uses structs, arrays, functions, a `for ... in` loop, string
interpolation, `if`/`else`, and `f64` math.

```strix
// A small report: arrays, structs, functions, loops, and strings.
struct Item {
    name: str
    price: f64
    count: i32
}

fn item_total(item: Item) -> f64 {
    return item.price * f64(item.count)
}

items = [
    Item { name: "pen", price: 1.5, count: 3 },
    Item { name: "book", price: 12.0, count: 1 },
    Item { name: "bag", price: 25.5, count: 2 },
]

grand = 0.0
for item in items {
    total = item_total(item)
    grand += total
    print("{item.name}: {item.count} x {item.price} = {total}")
}
print("grand total: {grand}")
if grand > 50.0 {
    print("big order")
} else {
    print("small order")
}
```

Output:

```text
pen: 3 x 1.5 = 4.5
book: 1 x 12 = 12
bag: 2 x 25.5 = 51
grand total: 67.5
big order
```

---

## 17. Things Strix v0.9 does not do yet

| Not ready yet | What to do instead |
|---------------|--------------------|
| Array function parameters and returns | Pass single values, or use a struct |
| Copying a whole array with `b = a` | Write the items out: `b = [a[0], a[1]]` |
| Printing a struct | Print the fields: `print("{p.x} {p.y}")` |
| Comparing structs with `==` | Compare the fields one by one |
| Struct fields that are arrays | Use separate variables |
| Array bounds checks | Keep indexes between `0` and `len - 1` |
| `print("text" + more)` | Use `print("text {more}")`, or join into a variable first |
| Quote marks inside `{...}` in a print string | Store the text in a variable first |
| `/* block comments */` | Use `//` on each line |
| Freeing memory from string `+` | Fine for small programs |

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
                                           |  gcc -Wall -Wextra -O2 out.c -o hello -lm
                                           v
                                        hello.exe   (your program)
```

- **Layer 1** needs **Go 1.27 or newer**. You do it once. After that you have
  `strixc.exe`.
- **Layer 2** needs `strixc.exe` and **gcc** (the MinGW-w64 C compiler). You
  do it for every program you write.

`strixc.exe` writes the C code into a temporary folder, calls `gcc` on it, and
deletes the folder. You never need to touch the C code, but you can look at it
with `--emit-c` (see below).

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

## 6. `strixc` command line flags

```text
strixc - the Strix compiler (v0.9)

usage:
  strixc <file.st> [options]

options:
  -o <name>     name of the output binary (default: the file name without .st)
  --emit-c      print the generated C code and exit
  --tokens      print the token list and exit
  --version     print the version and exit
  -h, --help    show this help
```

| Flag | What it does |
|------|--------------|
| `<file.st>` | the program to compile. The name must end with `.st` |
| `-o <name>` | name of the output program (also accepted as `--output`) |
| `--emit-c` | print the C code on the screen and stop. `gcc` is not called |
| `--tokens` | print the list of tokens (words and symbols) from the lexer. For debugging the compiler |
| `--version` | print `strixc 0.9.0` |
| `-h`, `--help` | print the help text |

Exit codes: `0` = success, `1` = compile errors or C compile failed, `2` = bad
usage (unknown flag, missing file, file does not end with `.st`).

### Looking at the C code

```bash
./strixc.exe examples/hello.st --emit-c
```

```c
// Generated by Strix v0.9 from examples/hello.st. Do not edit by hand.
#include <stdint.h>
#include <stdbool.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <math.h>

int main(void) {
    printf("hello, world\n");
    return 0;
}
```

`--emit-c` is useful to see what Strix made. You can also save it and compile
it yourself:

```bash
./strixc.exe examples/hello.st --emit-c > hello.c
gcc -Wall -Wextra -O2 hello.c -o hello -lm
```

## 7. Run the tests

The tests check the compiler itself: the lexer, the parser, the checker, the C
code it makes, the error messages, and compiled programs that must print
exactly the right output.

```bash
"/c/Program Files/Go/bin/go.exe" test ./... -timeout 180s
```

or, when `go` is on PATH:

```text
go test ./... -timeout 180s
```

What is where:

| Folder | What it holds |
|--------|---------------|
| `tests/cases/` | one `.st` file per test. `name.out` is the expected output of the compiled program. `name.err` is the expected error text. `name.c` (optional) is the expected generated C |
| `tests/e2e_test.go` | runs every case: compile with gcc, run, compare output |
| `main_test.go`, `main_prompt_test.go` | test the command line, flags, and the build-anyway question |
| `lexer/lexer_test.go`, `diag/diag_test.go` | unit tests for the lexer and the error printer |

After you change the compiler output on purpose, rewrite the golden files:

```bash
STRIX_UPDATE=1 "/c/Program Files/Go/bin/go.exe" test ./tests/
```

This rewrites `tests/cases/*.c` and `*.err`. Always look at the changes with
`git diff` before you commit.

## 8. Troubleshooting

| Message or problem | Cause | Fix |
|--------------------|-------|-----|
| `go : command not found` in Git Bash | Go is not on Git Bash's PATH | Use `"/c/Program Files/Go/bin/go.exe"` or `export PATH="$PATH:/c/Program Files/Go/bin"` |
| `error: cannot find 'gcc'` | gcc is not installed or not on PATH | Install MinGW-w64 gcc, put it on PATH, or use `--emit-c` to see the C code without gcc |
| No colors and no `Build anyway?` question in Git Bash | Git Bash uses pipes, not a real Windows terminal | Run `strixc` in cmd, PowerShell, or Windows Terminal |
| `error: 'notes.txt' is not a Strix file; the file name must end with '.st'` | wrong file extension | Rename the file to end with `.st` |
| `error: C compilation failed` | gcc could not compile the generated C | Read the gcc lines above it. For a debug build with errors, fix the errors and build again |
| `error: unknown option '--foo'` | wrong flag | Run `strixc --help` |
| `errors were found` and nothing was built | errors stop a normal build | Fix the errors the compiler lists, then build again |
| `error: cannot read ...` | the file is missing or the path is wrong | Check the file name and the folder you are in |

## 9. Where the compiler code lives

| Folder | Job |
|--------|-----|
| `main.go` | the `strixc` command: flags, errors on screen, call gcc |
| `lexer/` | turns text into tokens (words and symbols) with line and column |
| `ast/` | the tree that describes a program: expressions, statements, types |
| `parser/` | turns tokens into the tree. Reports syntax errors and recovers |
| `check/` | checks names, types, constants, returns, loops, structs, arrays |
| `diag/` | the error list and the nice printer with lines and `^` marks |
| `codegen/` | turns the tree into readable C |
| `driver/` | runs the whole pipeline in order, keeps all errors |
| `examples/` | ready-to-run Strix programs to try |
| `tests/` | the test cases and golden files |
| `docs/` | this guide |
| `AGENT.md` | the project memory: status, decisions, error log, roadmap |

To learn more about how the compiler is built, read `AGENT.md`.

# Compiling Strix Programs (v15.0)

This guide shows how to compile a Strix program with `strixc`.

## The short answer

**Yes.** `strixc` gives the C file to `gcc` right away, by itself. You do not
call `gcc` yourself.

One command does all the work:

```bat
strixc hello.st
```

That command:

1. Reads `hello.st`, loads any libraries it `use`s, and checks everything.
2. Makes C code and writes it to a file in a temp folder.
3. Calls `gcc` on that C file at once.
4. Gives you `hello.exe` in your current folder.
5. Deletes the temp folder, so the temp C file is gone.

`gcc` runs with these flags on Windows:

```text
gcc -Wall -Wextra -O3 <temp>\out.c -o hello -lm -lwinhttp -luser32 -lgdi32
```

- `-Wall -Wextra` tells gcc to show warnings. Strix C code should have none.
- `-O3` makes the program fast. Change it with `--opt <0-3>`, add
  `-march=native` with `--native` (this CPU only), or make a debug build with
  `--debug` (`-O0 -g`).
- Benchmarks against equivalent C and Python programs are in
  [BENCHMARKS.md](BENCHMARKS.md). Strix runs at C speed on the scalar tests;
  the array benchmark is about 1.2x faster (17% less time) than the old `-O2` default.
- `-lm` links the math library (for `sqrt`, `pow`, `sin`, and other math).
- On Windows, `-lwinhttp` links the HTTP/HTTPS client used by `http_get` and
  `http_post`. `-luser32` and `-lgdi32` link the Win32 calls used by the
  `gui_*` window kit. Other systems use only `-lm`.
- `-o hello` is the name of the output program.

Do you want to see or keep the C file? Use `--emit-c` to print it, or
`--keep-c` to save it as `hello.c`. See section 6.

---

## 1. The compile flow

```text
  hello.st
     |
     |  1. strixc reads and checks the .st file
     v
  C code  (in a temp folder: <temp>\out.c)
     |
     |  2. strixc calls gcc right away:
     |     gcc -Wall -Wextra -O3 out.c -o hello -lm -lwinhttp -luser32 -lgdi32
     v
  hello.exe   (in your current folder)
     |
     |  3. strixc deletes the temp folder (the C code is gone)
     v
  done: "compiled hello.st -> hello"
```

This is one step for you. Two tools work behind the scenes:

| Tool | Job | Written in |
|------|-----|------------|
| `strixc.exe` | reads `.st`, checks it, makes C, calls gcc, deletes temp files | Go |
| `gcc` | turns the C into a native `.exe` | C compiler (MinGW-w64) |

### Two layers: do not mix them up

```text
LAYER 1: Build the compiler (do this once)

  Go source files                    go build -o strixc.exe .
  (main.go, lexer/, parser/, ...)  --------------------------->  strixc.exe


LAYER 2: Compile your Strix program (do this for each program)

  hello.st   --->   strixc.exe   --->   C code in a temp folder
                                         (generated, then deleted)
                                           |
                                           |  gcc ... out.c -o hello -lm -lwinhttp -luser32 -lgdi32
                                           v
                                        hello.exe   (your program)
```

Layer 1 needs Go. You do it once. After that, you only use Layer 2, and it
needs `strixc.exe` and `gcc`.

---

## 2. Before your first compile

You need these two tools:

| Tool | Why | Check it with |
|------|-----|---------------|
| Go 1.27 or newer | builds `strixc.exe` once (Layer 1) | `go version` |
| gcc (MinGW-w64) | builds your `.exe` (Layer 2) | `gcc --version` |

### Build the compiler once

Open the project folder and run `build.cmd` (cmd or PowerShell):

```bat
build.cmd
```

Or double-click `build.cmd` in File Explorer.

It prints:

```text
Built strixc.exe
Try it: strixc examples\hello.st -o hello
```

`build.cmd` finds Go for you. It uses `go` from PATH, or
`C:\Program Files\Go\bin\go.exe` if Go is not on PATH.

If you want to build by hand, see Part B of [GUIDE.md](GUIDE.md).

> **PowerShell note.** PowerShell does not look in the current folder for
> programs. In PowerShell, type `.\strixc.exe hello.st` and `.\hello.exe`.
> In cmd you can type `strixc hello.st` and `hello`.

---

## 3. Compile your first program

Make a file named `hello.st`:

```strix
print("hello, world")
```

Open a terminal in the folder that holds `hello.st`.

**cmd or PowerShell:**

```bat
strixc hello.st
```

**Git Bash (from the project folder, or with the full path to strixc.exe):**

```bash
./strixc.exe hello.st
```

What you see:

```text
compiled hello.st -> hello
```

Now run the program:

```bat
hello
```

```text
hello, world
```

The new file `hello.exe` is in the same folder where you ran the command
(your current folder). The name comes from the `.st` file: `hello.st` makes
`hello.exe`, `my_game.st` makes `my_game.exe`, and so on.

### Pick your own output name

```bat
strixc hello.st -o myapp
```

```text
compiled hello.st -> myapp
```

This makes `myapp.exe`.

---

## 4. Compile and run in one step: `strixc run`

Do you want to compile and start the program at once? Use `run`:

```bat
strixc run hello.st
```

```text
hello, world
```

`strixc run` makes the program in a temp folder and runs it right away. You
get:

- Only the program's own output on the screen. No `compiled ...` line.
- The program's input from your keyboard (stdin). For interactive programs,
  just type and press Enter.
- The program's exit code as the exit code of `strixc run`.

Use it while you learn and test. Use `strixc hello.st` when you want to keep
the `.exe` and give it to someone.

### An interactive example

The project has a number guessing game in `examples/guess.st`. From the
project folder:

```bat
strixc run examples\guess.st
```

```text
Guess a number from 1 to 10 (0 to stop):
5
Too low. Try again.
Guess a number from 1 to 10 (0 to stop):
7
Correct! You needed 2 tries.
```

Input can also come from a pipe. This is useful for testing:

```bash
printf '5\n7\n' | ./strixc.exe run examples/guess.st
```

`--keep-c`, `--emit-c`, `--tokens`, and `-o` cannot be used with `run`.

---

## 5. All flags

The real help text (`strixc --help`):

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

| Command or flag | What it does |
|-----------------|--------------|
| `strixc <file.st>` | compile to `<name>.exe` in the current folder |
| `strixc <file.st> -o <name>` | compile to `<name>.exe` (also `--output`) |
| `strixc run <file.st>` | compile in a temp folder and run at once |
| `strixc check <file.st>` | check the file without calling gcc. Prints `ok <file>` on success; shows the normal errors and exits 1 when the file has errors |
| `strixc libs` | list all 261 bundled libraries, grouped (`python`, `cpp`, `cs`) |
| `strixc libs python` | list only one group: `python`, `cpp`, or `cs`. No `.st` file is needed |
| `--keep-c` | also save the C as `<output>.c` (for example `hello.c`) |
| `--emit-c` | print the C on the screen and stop. gcc is not called |
| `--tokens` | print the tokens (words and symbols) and stop. For compiler work |
| `--opt <0-3>` | gcc optimization level (default `3`). A missing or invalid level exits 2 |
| `--native` | add `-march=native` so gcc uses this CPU's instructions. The program may not run on another CPU |
| `--debug` | build with `-g` and `-O0` (unless `--opt` is also given). Allowed with normal compile and with `run` |
| `--version` | print `strixc 15.0.0` |
| `-h`, `--help` | print the help text |

Rules:

- The input file name must end with `.st`.
- Only one input file is allowed.
- `-o` needs a file name after it: `-o myapp`.
- `--opt` needs a level from 0 to 3: `--opt 2`.
- `--opt`, `--native`, and `--debug` work with normal compile and with `strixc run`. `-o`, `--keep-c`, `--emit-c`, and `--tokens` do not work with `run`.
- `strixc check file.st` needs one `.st` file and no other flags. It does not call gcc.

### Libraries and modules

A program can load libraries with `use` at the top of the file. `strixc`
reads every library, checks it with the rest of the program, and compiles it
into the same `.exe`. You still compile only your own file:

```strix
use math
use base64

print(math.gcd(48, 18), math.isqrt(50))
print(base64.encode("strix"))
```

```text
6 7
c3RyaXg=
```

Two forms of `use`:

| Form | Loads | Example |
|------|-------|---------|
| `use name` | a bundled or installed library: `name.st` | `use math`, then `math.gcd(48, 18)` |
| `use "file.st"` | a library file by path; the module name is the file name without `.st` | `use "helpers.st"`, then `helpers.double(5)` |

Call library functions with the module name in front. A bare `gcd(12, 8)` does
not find library functions.

**Where `strixc` looks for `use name`:**

1. Library folders first: under the folder of the compiled file, the current
   folder and its parent, the `STRIX_STD` folder, and the compiler folder,
   `strixc` checks `lib`, `lib/python`, `lib/cpp`, and `lib/cs`.
2. Then the plain folders themselves (the same base folders without `lib`),
   for project libraries kept next to your code.

**Where `strixc` looks for `use "file.st"`:** next to the file that has the
`use` line first, then in the same folders as above.

Set `STRIX_STD` to add your own library folder:

```bat
set STRIX_STD=C:\my-strix-libs
strixc app.st
```

In Git Bash: `STRIX_STD=/c/my-strix-libs ./strixc.exe app.st`. In PowerShell:
`$env:STRIX_STD = "C:\my-strix-libs"; .\strixc.exe app.st`.

The bundled libraries live in `lib/python/` (201 Python-inspired), `lib/cpp/`
(30 C++-inspired, names start with `cpp_`), and `lib/cs/` (30 C#-inspired, names
start with `cs_`). Most libraries are compact ports, not full copies; the v10.0
`logging` library is a full stateless logging toolkit, v11.0 upgraded 16
libraries (real SHA-256/SHA-1/MD5 and HMAC-SHA256, complex numbers, statistics,
random choices, JSON extractors, path/glob/shutil file calls, block banners,
and table/progress renderers), v12.0 expanded all 261 libraries with 1,740
new public functions (1,823 -> 3,563 public exports; every library has at
least 9 public functions), v13.0 added 16 compiler built-ins (decimal math,
`random_float`, `last_index_of`, and path/file helpers), block comments,
digit separators, and binary/octal literals, and v14.0 adds 8 compiler
built-ins (`asinh`, `acosh`, `atanh`, `dist`, `logn`, `parse_long`,
`replace_once`, `cap_first`) plus `not in`, `++`/`--`, and switch range cases,
and v15.0 adds text indexing `text[i]`, text slices `text[start:end]`, and
conditional values `a if cond else b` with no new built-ins or libraries. See [LIBRARIES.md](LIBRARIES.md) for details and
limits. Python's `struct` port is named `pystruct` because `struct`
is a keyword: `use pystruct`, then `pystruct.calcsize("3i")`. The full list
and every function are in [LIBRARIES.md](LIBRARIES.md).

List the bundled libraries without compiling anything:

```bash
strixc libs
strixc libs python
strixc libs cpp
strixc libs cs
```

`strixc libs` prints the three groups with their counts and ends with
`total: 261 libraries in lib/`. An unknown group name prints
`error: unknown library group ...` and exits with code 2.

Rules for library files: a library holds only top-level `fn`, `use`, and
`struct` declarations (top-level statements are E0505), and a library function
cannot use a built-in name such as `sqrt` or `len` (E0508). Library functions
cannot take or return arrays. Struct names from libraries share one global
name space with your program. Section 23 of [GUIDE.md](GUIDE.md) explains the
rules with examples.

Strix v9.0 added built-in calls for time and sleep, random numbers, more text
and array tools, folders and paths, and URL text (section 21 of
[GUIDE.md](GUIDE.md)), plus the v8.0 calls for files, command-line arguments,
environment variables, HTTP/HTTPS (Windows), and small windows (Windows).
They need no library and no link step from you: `strixc` adds the Windows
link libraries when it calls gcc. See section 20 of [GUIDE.md](GUIDE.md).
The v10.0 addition is a library module, not a built-in: `use logging` gives
the full stateless logging toolkit (levels, thresholds, filters, UTC time
text, record templates, `%`-style formatting, JSON lines, stream text, file
handlers, and size-based rotating files); pass the settings to each call.
The v11.0 addition is a set of 11 compiler built-ins (`atan`, `asin`, `acos`,
`sinh`, `cosh`, `tanh`, `atan2`, `degrees`, `radians`, `trim_start`, and
`trim_end`) plus the 16 upgraded libraries listed above. The v12.0 addition
adds 1,740 new public functions across all 261 libraries (1,823 -> 3,563
public exports; each library has at least 9 public functions) with no new
built-ins or libraries. The v13.0 addition is language syntax and compiler
built-ins: block comments `/* ... */`, `_` digit separators, `0b` binary and
`0o` octal literals, and 16 new built-ins (`trunc`, `cbrt`, `log1p`, `expm1`,
`fmod`, `fmin`, `fmax`, `copysign`, `random_float`, `last_index_of`,
`path_name`, `path_folder`, `path_extension`, `dir_exists`, `copy_path`,
`move_path`); the library catalog stays at 261. The v14.0 addition is language
syntax and compiler built-ins: `not in`, `++`/`--` statements, switch range
cases `case lo..hi` / `case lo..=hi`, and 8 new built-ins (`asinh`, `acosh`,
`atanh`, `dist`, `logn`, `parse_long`, `replace_once`, `cap_first`). The
v15.0 addition is language syntax only: text indexing `text[i]`, text slices
`text[start:end]`, and conditional values `a if cond else b`; the library
catalog stays at 261. Sections
4, 5, 6, 13, 14, 15, 17, and 23 of [GUIDE.md](GUIDE.md) and
[LIBRARIES.md](LIBRARIES.md) describe them and their call rules. There are 21 examples in `examples/`, including
`files.st`, `web.st`, `gui.st`, `data_tools.st`, and the endless interactive
`talk_game.st`.

---

## 6. Where is the C code?

| You want | Use | Result |
|----------|-----|--------|
| A normal `.exe` (most of the time) | `strixc hello.st` | C is made in a temp folder, gcc uses it, the temp folder is deleted |
| To read the C on screen | `strixc hello.st --emit-c` | C is printed. No gcc, no `.exe` |
| To keep the C file | `strixc hello.st --keep-c` | C is saved as `hello.c`, gcc builds `hello.exe`, and `hello.c` stays |

### Default: no C file left behind

`strixc hello.st` writes the C to a temp folder (for example
`C:\Users\you\AppData\Local\Temp\strix-1234\out.c`), calls gcc, and deletes
the folder. Your folder only gets `hello.exe`.

### `--emit-c`: look at the C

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

### `--keep-c`: keep `hello.c`

```bat
strixc hello.st --keep-c
```

```text
kept C in hello.c
compiled hello.st -> hello
```

Now your folder has `hello.st`, `hello.c`, and `hello.exe`. The name of the C
file follows the output name: `-o myapp --keep-c` saves `myapp.c`.

You can compile the saved C file yourself:

```bash
gcc -Wall -Wextra -O3 hello.c -o hello -lm -lwinhttp -luser32 -lgdi32
```

On Linux or macOS, leave off the three Windows libraries. A generated C
file that uses HTTP or the window kit also has Windows-only code parts with
stub versions for other systems.

Why keep the C file?

- To learn how Strix code turns into C.
- To see the C helper functions (for example `strix_str_concat`).
- To report a compiler problem. Keep the C file and the `.st` file together.

---

## 7. Errors and messages

### Compile errors

Strix finds **all** errors in the file and shows them at once. Each error has
a code, the file name, line, and column, the source line, `^` marks, and a
`help:` note.

File `bad.st`:

```strix
x = 5
print(x + "text")
total = 0
total = true
print("value: {y}")
```

`strixc bad.st` prints:

```text
error[E0314]: cannot use `+` between `i32` and `str`
 --> bad.st:2:9
  |
2 | print(x + "text")
  |         ^ help: `+` joins two `str` values; to mix text and numbers, write a string with `{...}`, like `"x = {x}"`, or use `str(x)`
  |
error[E0303]: cannot store a value of type `bool` in `total`, which has type `i32`
 --> bad.st:4:9
  |
4 | total = true
  |         ^ help: the value must have type `i32`
  |
error[E0300]: undefined name `y`
 --> bad.st:5:16
  |
5 | print("value: {y}")
  |                ^ help: create it first with `y = ...`
  |
error: found 3 errors in bad.st
```

Nothing is built. The exit code is `1`. Fix the errors and compile again.

Version 1.1 adds errors for the Python style: E0107 (tab in indentation),
E0250 (`def` was used: write `fn`), E0255/E0256/E0257/E0258 (missing or wrong
indentation, `elif`/`else` without `if` or not lined up with it), and
E0355/E0357/E0358 (a function type that cannot be worked out).

Version 3.0 adds library errors E0500 to E0509: E0500 (library not found),
E0501 (name not imported, or a plain call to a library function), E0502 (library has no such function), E0504 (library
cycle), E0505 (top-level statement in a library), E0506 (`use` not at the top
level), E0507 (bad library path or file name, including two files with the same base name), E0508 (library function named
like a built-in), and E0509 (library cannot be read). Errors inside a library
point at the library file. For example, when `badlib.st` adds a whole number
and text:

```text
error[E0314]: cannot use `+` between `i32` and `str`
 --> badlib.st:2:14
  |
2 |     return x + "no"
  |              ^ help: `+` joins two `str` values; to mix text and numbers, write a string with `{...}`, like `"x = {x}"`, or use `str(x)`
  |
error: found 1 error in main.st
```

Here `main.st` has `use "badlib.st"`. The last line names the file you asked
`strixc` to compile. The full list with examples is in section 18 of
[GUIDE.md](GUIDE.md).

### Colors

Error messages have colors in a real terminal: cmd, PowerShell, or Windows
Terminal. In Git Bash or a pipe you get plain text and no colors. The message
text is the same. Set `NO_COLOR=1` (or `TERM=dumb`) to turn colors off.

| Part of the error | Color |
|-------------------|-------|
| the error code, like `error[E0300]` | bold red |
| the message after it | bold |
| `-->` | cyan |
| the line number and `|` | blue |
| the `^` marks | red |
| the `help:` label | green |
| `error:` in the last summary line | bold red |

On a real Windows console, `strixc` turns on virtual terminal processing for
that console before it prints. That is what makes the colors show in cmd,
PowerShell, and Windows Terminal instead of raw color codes like `←[1;31m`.

### The "build anyway" question

Some errors are about types or names only. The C code can still be made. In a
real terminal, `strixc` then asks:

```text
Errors were found. Build anyway? [y/N]
```

- Press Enter or type `n` to stop. Nothing is built. **This is the default.**
- Type `y` or `yes` to build a debug version from the code as written. It
  prints `note: building with errors (debug build)` and then compiles.
- From a script, a pipe, or Git Bash, the question does not appear and the
  build stops.
- Syntax errors (like a missing `)`) do not get the question at all. The C
  code cannot be made.
- There is no `--yes` flag. The question is only for a person at a console.

**How this is tested.** `console_windows_test.go` starts a copy of the test
program in a real, hidden Windows console window. It reads the console screen
back and checks each color cell by cell, and it answers the question both
ways: `n` must not build and must not write the `.exe`; `y` must build a debug
program that runs and prints the right output. A pipe is tested too: error
output sent to a pipe must have no color codes.

To run only the real-console test (Windows):

```bash
go test -run TestConsoleColorsAndPrompt .
```

### `compiled hello.st -> hello`

This is the success message. Your `.exe` is ready.

---

## 8. Recipes

### Compile one file

```bat
strixc hello.st
hello
```

### Compile with your own name

```bat
strixc hello.st -o hello_v2
hello_v2
```

### Use a library

```bat
strixc lib_demo.st --keep-c
strixc run lib_demo.st
```

With `use math` and `use base64` at the top of `lib_demo.st`, `strixc` loads
`lib/python/math.st` and `lib/python/base64.st` from the project's `lib`
folder and compiles them into your program. You do not compile the library
files yourself.

See `examples/modules.st` for a longer example, or run `strixc libs` to see
every bundled library.

### Compile and run at once (best for testing)

```bat
strixc run hello.st
```

### Check a file without building

```bat
strixc check hello.st
```

```text
ok hello.st
```

### Pick an optimization level, tune for this CPU, or make a debug build

```bat
strixc hello.st --opt 2
strixc hello.st --native
strixc hello.st --debug
strixc run hello.st --opt 3 --native
```

### Compile and run an interactive program

```bat
strixc run examples\guess.st
```

### Compile, run, and send input from a file

```bash
./strixc.exe run examples/guess.st < answers.txt
```

Make `answers.txt` with one answer per line (for `guess.st`: `5`, then `7`).

### Show the C on screen

```bat
strixc hello.st --emit-c
```

### Save the C file

```bat
strixc hello.st --keep-c
```

### Save the C file with another output name

```bat
strixc hello.st -o myapp --keep-c
```

This makes `myapp.c` and `myapp.exe`.

### See the tokens (for compiler work)

```bat
strixc hello.st --tokens
```

```text
1:1     15    print
1:6     29    (
1:7     5     hello, world
1:21    30    )
1:22    1     \n
2:1     0     EOF
```

### Check the version

```bat
strixc --version
```

```text
strixc 15.0.0
```

---

## 9. Troubleshooting

| What you see or ask | Cause | Fix |
|---------------------|-------|-----|
| `'strixc' is not recognized as an internal or external command` (cmd) | `strixc.exe` is not in this folder and not on PATH | Go to the folder that has `strixc.exe`, or use its full path: `C:\path\to\strixc.exe hello.st` |
| `strixc : The term 'strixc' is not recognized` (PowerShell) | PowerShell does not look in the current folder | Type `.\strixc.exe hello.st` |
| `error: cannot find 'gcc'` | gcc is not installed, or not on PATH | Install MinGW-w64 gcc and add its `bin` folder to PATH. Check with `gcc --version`. To see the C without gcc, use `--emit-c` |
| `error: 'notes.txt' is not a Strix file; the file name must end with '.st'` | wrong file ending | Rename the file so it ends with `.st` |
| `error: cannot read 'hello.st': ...` | file is missing, or wrong folder | Check the name and the folder you are in (`dir` in cmd, `ls` in Git Bash) |
| `error: only one input file is allowed (got ...)` | you gave two files | Compile one file at a time |
| `error: unknown option '--foo'` | wrong flag | Run `strixc --help` |
| `error: '-o' needs a file name` | `-o` has no name after it | Write `-o myapp` after the file |
| `error: '--opt' needs a level from 0 to 3` | `--opt` is missing its level or has a bad one | Write `--opt 0`, `--opt 1`, `--opt 2`, or `--opt 3` |
| `error: 'strixc check' needs one .st file` | no file or too many files after `check` | Write `strixc check hello.st` |
| Program built with `--native` crashes on another computer | `-march=native` uses this CPU's instructions and is not portable | Rebuild without `--native` for other computers |
| `error: '-o' cannot be used with 'run': 'run' makes no output file` | you used `-o` with `run` | Remove `-o` and its name. `strixc run` makes no output file |
| `error: '--emit-c' cannot be used with 'run'` (also `--keep-c`, `--tokens`) | a flag that `run` does not take | Use the flag with `strixc hello.st` instead |
| `error: C compilation failed` | gcc could not compile the C that Strix made | Read the gcc lines above the error. Keep the C with `--keep-c` and report the problem with both files |
| `error[E0500]: cannot find library ...` | the library is not in any `lib` folder `strixc` searches, or the name is wrong | Check the name with `strixc libs`, put the library in a `lib` folder, or set `STRIX_STD` to your library folder |
| `error[E0502]: library ... has no function ...` | the library exists but the function name is not in it | Check the function names in `docs/LIBRARIES.md`, or in the library file |
| `error[E0505]: library ... cannot have top-level statements` | a library file has code outside a `fn` | Move the code into a function; a library holds only `fn`, `use`, and structs |
| `error: unknown library group ...` from `strixc libs` | the group name is not `python`, `cpp`, or `cs` | Write `strixc libs`, `strixc libs python`, `strixc libs cpp`, or `strixc libs cs` |
| No colors, and no "Build anyway?" question | Git Bash uses pipes, not a real Windows terminal. `NO_COLOR=1` or `TERM=dumb` also turns colors off | Run `strixc` in cmd, PowerShell, or Windows Terminal. Check that `NO_COLOR` is not set |
| The input program loops forever on `read_line` / `read_int` | no input is left (end of input) | `read_line` gives `""`, `read_int` gives `0` at end of input. Add a stop check, as in `examples/guess.st` |
| `http_get` returns `""` and `http_status()` is `0` | the URL is bad, the network is down, the TLS connection failed, or you are not on Windows | Check `http_error()`. Use a full `http://` or `https://` URL. HTTP calls in v8.0 work on Windows only; other systems get stubs |
| `gui_open` returns `false`, or `gui_wait()` returns `-1` | no window is open (or the call before it failed), or you are not on Windows | Call `gui_open` first and check it. The window kit works on Windows only; other systems get stubs |
| `file_exists(path)` is `false` for a folder | it checks files only | Test a file inside the folder, or use `write_file` / `make_dir` and check the `bool` they return |
| HTTP status looks wrong inside `print(http_get(...), http_status())` | C computes `print` arguments right to left, so `http_status()` can run before `http_get` | Call `http_get` in its own statement, then read `http_status()` or `http_error()` in the next statement |

---

## 10. Exit codes

| Code | Meaning |
|------|---------|
| `0` | success. For `strixc run`, the program finished with code 0 |
| `1` | compile errors, file read error, gcc missing, or C compilation failed. For `strixc run`, the program's own non-zero exit code |
| `2` | wrong command line (no file, unknown flag, file does not end with `.st`, two files, unknown group name after `libs`) |

---

## 11. One-page cheat sheet

```text
FIRST TIME (once)
  build.cmd                         builds strixc.exe

EVERY PROGRAM
  strixc hello.st                   hello.st  ->  hello.exe   (current folder)
  strixc hello.st -o myapp          hello.st  ->  myapp.exe
  strixc run hello.st               compile and run at once (no .exe kept)

LOOK INSIDE
  strixc hello.st --keep-c          keep hello.c next to hello.exe
  strixc hello.st --emit-c          print the C on screen, no build
  strixc hello.st --tokens          print the tokens, no build
  strixc libs                       list all 261 bundled libraries
  strixc libs python                list one group (python, cpp, or cs)
  strixc check hello.st             check only; print ok <file>, no build
  strixc --version                  strixc 15.0.0
  strixc --help                     show all flags

WHAT STRIXC DOES
  hello.st -> check -> C code (temp) -> gcc -Wall -Wextra -O3 out.c -o hello -lm -lwinhttp -luser32 -lgdi32 -> hello.exe
  The temp C file is deleted after gcc, unless you use --keep-c.

POWERSHELL
  .\strixc.exe hello.st
  .\hello.exe

LIBRARIES
  use math           load a bundled library (lib/python/math.st)
  use "helpers.st"   load a library file; call helpers.fn(...)
  math.gcd(48, 18)   call a library function with the module name
  docs/LIBRARIES.md  all 261 libraries and their functions

LEARN MORE
  docs/GUIDE.md      the language and examples
  examples/          ready-to-run programs (try examples/modules.st)
```

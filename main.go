// Command strixc compiles Strix (.st) source files to C, then to a native
// binary with gcc.
package main

import (
	"bufio"
	"bytes"
	"errors"
	"fmt"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"sort"
	"strconv"
	"strings"

	"strix/diag"
	"strix/driver"
	"strix/loader"
)

// version is the Strix version. Keep it in step with codegen.Version.
const version = "10.0.0"

const usage = `strixc - the Strix compiler (v10.0)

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
`

func main() {
	os.Exit(run(os.Args[1:], os.Stdin, isTerminal(os.Stdin), os.Stdout, os.Stderr))
}

// run does the work and returns the exit code: 0 ok, 1 compile errors, 2 bad
// usage. For `strixc run`, the exit code of the program is returned.
// stdinTTY says whether stdin is a real terminal; the build-anyway prompt is
// shown only when it is.
func run(args []string, stdin io.Reader, stdinTTY bool, stdout, stderr io.Writer) int {
	var input, out string
	runMode, emitC, tokens, keepC, wantHelp, wantVersion := false, false, false, false, false, false
	optLevel, optSet, native, debug := 3, false, false, false

	if len(args) > 0 && args[0] == "libs" {
		return runLibs(args[1:], stdout, stderr)
	}
	if len(args) > 0 && args[0] == "check" {
		return runCheck(args[1:], stdout, stderr)
	}

	for i := 0; i < len(args); i++ {
		a := args[i]
		if i == 0 && a == "run" {
			runMode = true
			continue
		}
		switch {
		case a == "-h" || a == "--help":
			wantHelp = true
		case a == "--version":
			wantVersion = true
		case a == "-o" || a == "--output":
			if runMode {
				fmt.Fprintln(stderr, "error: `-o` cannot be used with `run`: `run` makes no output file")
				fmt.Fprint(stderr, usage)
				return 2
			}
			if i+1 >= len(args) {
				fmt.Fprintln(stderr, "error: `-o` needs a file name")
				fmt.Fprint(stderr, usage)
				return 2
			}
			i++
			out = args[i]
		case a == "--emit-c":
			if runMode {
				fmt.Fprintln(stderr, "error: `--emit-c` cannot be used with `run`")
				fmt.Fprint(stderr, usage)
				return 2
			}
			emitC = true
		case a == "--tokens":
			if runMode {
				fmt.Fprintln(stderr, "error: `--tokens` cannot be used with `run`")
				fmt.Fprint(stderr, usage)
				return 2
			}
			tokens = true
		case a == "--keep-c":
			if runMode {
				fmt.Fprintln(stderr, "error: `--keep-c` cannot be used with `run`")
				fmt.Fprint(stderr, usage)
				return 2
			}
			keepC = true
		case a == "--opt":
			if i+1 >= len(args) {
				fmt.Fprintln(stderr, "error: `--opt` needs a level from 0 to 3")
				fmt.Fprint(stderr, usage)
				return 2
			}
			i++
			n, err := strconv.Atoi(args[i])
			if err != nil || n < 0 || n > 3 {
				fmt.Fprintf(stderr, "error: `--opt` needs a level from 0 to 3 (got `%s`)\n", args[i])
				fmt.Fprint(stderr, usage)
				return 2
			}
			optLevel = n
			optSet = true
		case a == "--native":
			native = true
		case a == "--debug":
			debug = true
			if !optSet {
				optLevel = 0
			}
		case strings.HasPrefix(a, "-"):
			fmt.Fprintf(stderr, "error: unknown option `%s`\n\n", a)
			fmt.Fprint(stderr, usage)
			return 2
		case input == "":
			input = a
		default:
			fmt.Fprintf(stderr, "error: only one input file is allowed (got `%s`)\n", a)
			return 2
		}
	}

	if wantVersion {
		fmt.Fprintf(stdout, "strixc %s\n", version)
		return 0
	}
	if wantHelp {
		fmt.Fprint(stdout, usage)
		return 0
	}
	if input == "" {
		fmt.Fprint(stderr, usage)
		return 2
	}
	if !strings.HasSuffix(input, ".st") {
		fmt.Fprintf(stderr, "error: `%s` is not a Strix file; the file name must end with `.st`\n", input)
		return 2
	}

	srcBytes, err := os.ReadFile(input)
	if err != nil {
		fmt.Fprintf(stderr, "error: cannot read `%s`: %v\n", input, err)
		return 1
	}

	res := driver.Run(input, string(srcBytes))

	if tokens {
		for _, t := range res.Tokens {
			text := t.Text
			if t.Kind == 0 {
				text = "EOF"
			}
			fmt.Fprintf(stdout, "%d:%d\t%-6d\t%s\n", t.Pos.Line, t.Pos.Col, int(t.Kind), strings.ReplaceAll(text, "\n", `\n`))
		}
		if res.Errors.HasErrors() {
			printErrors(stderr, res, input)
			return 1
		}
		return 0
	}

	if res.Errors.HasErrors() {
		printErrors(stderr, res, input)
	}

	if emitC {
		if res.CanBuild {
			fmt.Fprint(stdout, res.C)
		}
		if res.Errors.HasErrors() {
			return 1
		}
		return 0
	}

	if res.Errors.HasErrors() {
		if !res.CanBuild {
			return 1
		}
		// Build anyway? Only ask in a real terminal. Enter means no.
		if !stdinTTY {
			return 1
		}
		fmt.Fprint(stderr, "Errors were found. Build anyway? [y/N] ")
		line, _ := bufio.NewReader(stdin).ReadString('\n')
		ans := strings.ToLower(strings.TrimSpace(line))
		if ans != "y" && ans != "yes" {
			return 1
		}
		fmt.Fprintln(stderr, "note: building with errors (debug build)")
	}

	opts := buildOpts{level: optLevel, native: native, debug: debug}
	if runMode {
		return runBuilt(res.C, input, stdin, stdout, stderr, opts)
	}

	if out == "" {
		base := filepath.Base(input)
		out = strings.TrimSuffix(base, filepath.Ext(base))
	}
	return buildC(res.C, input, out, keepC, stdout, stderr, opts)
}

// runCheck checks one Strix file without calling gcc.
func runCheck(args []string, stdout, stderr io.Writer) int {
	if len(args) != 1 {
		fmt.Fprintln(stderr, "error: `strixc check` needs one .st file")
		return 2
	}
	input := args[0]
	if !strings.HasSuffix(input, ".st") {
		fmt.Fprintf(stderr, "error: `%s` is not a Strix file; the file name must end with `.st`\n", input)
		return 2
	}
	srcBytes, err := os.ReadFile(input)
	if err != nil {
		fmt.Fprintf(stderr, "error: cannot read `%s`: %v\n", input, err)
		return 1
	}
	res := driver.Run(input, string(srcBytes))
	if res.Errors.HasErrors() {
		printErrors(stderr, res, input)
		return 1
	}
	fmt.Fprintf(stdout, "ok %s\n", input)
	return 0
}

// buildOpts holds the gcc optimization choices.
type buildOpts struct {
	level  int  // 0..3
	native bool // add -march=native
	debug  bool // add -g
}

// gccArgs builds the gcc command line used for every build.
func gccArgs(o buildOpts, cPath, out string) []string {
	args := []string{"-Wall", "-Wextra", fmt.Sprintf("-O%d", o.level)}
	if o.native {
		args = append(args, "-march=native")
	}
	if o.debug {
		args = append(args, "-g")
	}
	args = append(args, cPath, "-o", out, "-lm")
	if runtime.GOOS == "windows" {
		// WinHTTP for http_get/http_post, and Win32 user/gdi for the gui_* kit.
		args = append(args, "-lwinhttp", "-luser32", "-lgdi32")
	}
	return args
}

// libraryGroups maps a group name to its folder and display label.
var libraryGroups = []struct {
	key, dir, label string
}{
	{"python", "python", "Python-inspired"},
	{"cpp", "cpp", "C++-inspired"},
	{"cs", "cs", "C#-inspired"},
}

// runLibs lists the bundled libraries. With no argument it shows all groups;
// `python`, `cpp`, or `cs` shows one group.
func runLibs(args []string, stdout, stderr io.Writer) int {
	filter := ""
	if len(args) > 1 {
		fmt.Fprintln(stderr, "error: `strixc libs` takes at most one group name (python, cpp, or cs)")
		return 2
	}
	if len(args) == 1 {
		filter = strings.ToLower(args[0])
		ok := false
		for _, g := range libraryGroups {
			if g.key == filter {
				ok = true
			}
		}
		if !ok {
			fmt.Fprintf(stderr, "error: unknown library group `%s`; use python, cpp, or cs\n", args[0])
			return 2
		}
	}
	bases := loader.LibraryBases("")
	total := 0
	fmt.Fprintf(stdout, "Strix libraries (v%s)\n", version)
	for _, g := range libraryGroups {
		if filter != "" && g.key != filter {
			continue
		}
		seen := map[string]bool{}
		var names []string
		for _, base := range bases {
			dir := filepath.Join(base, "lib", g.dir)
			entries, err := os.ReadDir(dir)
			if err != nil {
				continue
			}
			for _, e := range entries {
				if e.IsDir() || !strings.HasSuffix(e.Name(), ".st") {
					continue
				}
				name := strings.TrimSuffix(e.Name(), ".st")
				if !seen[name] {
					seen[name] = true
					names = append(names, name)
				}
			}
		}
		sort.Strings(names)
		total += len(names)
		fmt.Fprintf(stdout, "\n%s (%d):\n", g.label, len(names))
		for i, name := range names {
			if i > 0 && i%5 == 0 {
				fmt.Fprintln(stdout)
			}
			if i%5 != 0 {
				fmt.Fprint(stdout, "  ")
			}
			fmt.Fprint(stdout, name)
		}
		if len(names) > 0 {
			fmt.Fprintln(stdout)
		}
	}
	if filter == "" {
		fmt.Fprintf(stdout, "\ntotal: %d libraries in lib/\n", total)
	}
	return 0
}

// printErrors shows every error with its source line, then the summary.
// Colors are used only when stderr is a console that can show them and
// NO_COLOR is not set.
func printErrors(stderr io.Writer, res *driver.Result, input string) {
	color := false
	if f, ok := stderr.(*os.File); ok {
		color = colorSupported(f) && os.Getenv("NO_COLOR") == "" && os.Getenv("TERM") != "dumb"
	}
	fmt.Fprint(stderr, res.Errors.Format(color))
	fmt.Fprintln(stderr, diag.Summary(res.Errors.Count(), input, color))
}

// gccPath finds gcc, or reports a helpful error.
func gccPath(stderr io.Writer) (string, bool) {
	gcc, err := exec.LookPath("gcc")
	if err != nil {
		fmt.Fprintln(stderr, "error: cannot find `gcc`. Install gcc, or use `--emit-c` to see the C code.")
		return "", false
	}
	return gcc, true
}

// buildC writes the C to a temp folder, runs gcc to make the .exe, and
// reports the result. With keepC, a copy of the C is also saved next to the
// output as <out>.c.
func buildC(cCode, input, out string, keepC bool, stdout, stderr io.Writer, opts buildOpts) int {
	tmpDir, err := os.MkdirTemp("", "strix-*")
	if err != nil {
		fmt.Fprintf(stderr, "error: cannot make a temp folder: %v\n", err)
		return 1
	}
	defer os.RemoveAll(tmpDir)

	cPath := filepath.Join(tmpDir, "out.c")
	if err := os.WriteFile(cPath, []byte(cCode), 0o644); err != nil {
		fmt.Fprintf(stderr, "error: cannot write the generated C: %v\n", err)
		return 1
	}
	if keepC {
		cOut := out + ".c"
		if err := os.WriteFile(cOut, []byte(cCode), 0o644); err != nil {
			fmt.Fprintf(stderr, "error: cannot write `%s`: %v\n", cOut, err)
		} else {
			fmt.Fprintf(stdout, "kept C in %s\n", cOut)
		}
	}

	gcc, ok := gccPath(stderr)
	if !ok {
		return 1
	}

	cmd := exec.Command(gcc, gccArgs(opts, cPath, out)...)
	var gccOut bytes.Buffer
	cmd.Stdout = &gccOut
	cmd.Stderr = &gccOut
	if err := cmd.Run(); err != nil {
		if gccOut.Len() > 0 {
			fmt.Fprint(stderr, gccOut.String())
		}
		var exitErr *exec.ExitError
		if errors.As(err, &exitErr) {
			fmt.Fprintln(stderr, "error: C compilation failed")
		} else {
			fmt.Fprintf(stderr, "error: cannot run gcc: %v\n", err)
		}
		return 1
	}
	if gccOut.Len() > 0 {
		// gcc warnings, if any. The generated C should be warning-free.
		fmt.Fprint(stderr, gccOut.String())
	}
	fmt.Fprintf(stdout, "compiled %s -> %s\n", input, out)
	return 0
}

// runBuilt makes the program in a temp folder and runs it right away. The
// program's own output goes straight to stdout, and its input comes from
// stdin. The exit code of the program is returned.
func runBuilt(cCode, input string, stdin io.Reader, stdout, stderr io.Writer, opts buildOpts) int {
	tmpDir, err := os.MkdirTemp("", "strix-run-*")
	if err != nil {
		fmt.Fprintf(stderr, "error: cannot make a temp folder: %v\n", err)
		return 1
	}
	defer os.RemoveAll(tmpDir)

	cPath := filepath.Join(tmpDir, "out.c")
	if err := os.WriteFile(cPath, []byte(cCode), 0o644); err != nil {
		fmt.Fprintf(stderr, "error: cannot write the generated C: %v\n", err)
		return 1
	}
	gcc, ok := gccPath(stderr)
	if !ok {
		return 1
	}
	exe := filepath.Join(tmpDir, "program")
	if runtime.GOOS == "windows" {
		exe += ".exe"
	}
	cmd := exec.Command(gcc, gccArgs(opts, cPath, exe)...)
	var gccOut bytes.Buffer
	cmd.Stdout = &gccOut
	cmd.Stderr = &gccOut
	if err := cmd.Run(); err != nil {
		if gccOut.Len() > 0 {
			fmt.Fprint(stderr, gccOut.String())
		}
		fmt.Fprintln(stderr, "error: C compilation failed")
		return 1
	}
	if gccOut.Len() > 0 {
		fmt.Fprint(stderr, gccOut.String())
	}
	prog := exec.Command(exe)
	prog.Stdin = stdin
	prog.Stdout = stdout
	prog.Stderr = stderr
	if err := prog.Run(); err != nil {
		var exitErr *exec.ExitError
		if errors.As(err, &exitErr) {
			return exitErr.ExitCode()
		}
		fmt.Fprintf(stderr, "error: cannot run the program: %v\n", err)
		return 1
	}
	return 0
}

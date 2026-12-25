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
	"strings"

	"strix/diag"
	"strix/driver"
)

// version is the Strix version. Keep it in step with codegen.Version.
const version = "0.9.0"

const usage = `strixc - the Strix compiler (v0.9)

usage:
  strixc <file.st> [options]

options:
  -o <name>     name of the output binary (default: the file name without .st)
  --emit-c      print the generated C code and exit
  --tokens      print the token list and exit
  --version     print the version and exit
  -h, --help    show this help
`

func main() {
	os.Exit(run(os.Args[1:], os.Stdin, isTerminal(os.Stdin), os.Stdout, os.Stderr))
}

// run does the work and returns the exit code: 0 ok, 1 compile errors, 2 bad usage.
// stdinTTY says whether stdin is a real terminal; the build-anyway prompt is
// shown only when it is.
func run(args []string, stdin io.Reader, stdinTTY bool, stdout, stderr io.Writer) int {
	var input, out string
	emitC, tokens, wantHelp, wantVersion := false, false, false, false

	for i := 0; i < len(args); i++ {
		a := args[i]
		switch {
		case a == "-h" || a == "--help":
			wantHelp = true
		case a == "--version":
			wantVersion = true
		case a == "-o" || a == "--output":
			if i+1 >= len(args) {
				fmt.Fprintln(stderr, "error: `-o` needs a file name")
				fmt.Fprint(stderr, usage)
				return 2
			}
			i++
			out = args[i]
		case a == "--emit-c":
			emitC = true
		case a == "--tokens":
			tokens = true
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

	if out == "" {
		base := filepath.Base(input)
		out = strings.TrimSuffix(base, filepath.Ext(base))
	}
	return buildC(res.C, input, out, stdout, stderr)
}

// printErrors shows every error with its source line, then the summary.
// Colors are used only when stderr is a terminal and NO_COLOR is not set.
func printErrors(stderr io.Writer, res *driver.Result, input string) {
	color := false
	if f, ok := stderr.(*os.File); ok {
		color = isTerminal(f) && os.Getenv("NO_COLOR") == "" && os.Getenv("TERM") != "dumb"
	}
	fmt.Fprint(stderr, res.Errors.Format(color))
	fmt.Fprintln(stderr, diag.Summary(res.Errors.Count(), input, color))
}

// buildC writes the C to a temp folder, runs gcc, and reports the result.
func buildC(cCode, input, out string, stdout, stderr io.Writer) int {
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

	gcc, err := exec.LookPath("gcc")
	if err != nil {
		fmt.Fprintln(stderr, "error: cannot find `gcc`. Install gcc, or use `--emit-c` to see the C code.")
		return 1
	}

	cmd := exec.Command(gcc, "-Wall", "-Wextra", "-O2", cPath, "-o", out, "-lm")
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

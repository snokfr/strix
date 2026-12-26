package main

import (
	"bytes"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"testing"
)

// runCLI runs the compiler in-process with stdin set to a non-terminal file,
// so the build-anyway prompt is never shown.
func runCLI(t *testing.T, args ...string) (code int, stdout, stderr string) {
	t.Helper()
	devNull, err := os.Open(os.DevNull)
	if err != nil {
		t.Fatal(err)
	}
	defer devNull.Close()
	var out, errBuf bytes.Buffer
	code = run(args, devNull, false, &out, &errBuf)
	return code, out.String(), errBuf.String()
}

// runCLITerminal runs the compiler as if stdin were a real terminal, with the
// given text as the user's answer to the build-anyway prompt.
func runCLITerminal(t *testing.T, answer string, args ...string) (code int, stdout, stderr string) {
	t.Helper()
	var out, errBuf bytes.Buffer
	code = run(args, strings.NewReader(answer), true, &out, &errBuf)
	return code, out.String(), errBuf.String()
}

func writeFile(t *testing.T, dir, name, content string) string {
	t.Helper()
	path := filepath.Join(dir, name)
	if err := os.WriteFile(path, []byte(content), 0o644); err != nil {
		t.Fatal(err)
	}
	return path
}

func TestCLIUsage(t *testing.T) {
	if code, out, _ := runCLI(t, "--help"); code != 0 || !strings.Contains(out, "usage:") || !strings.Contains(out, "v12.0") {
		t.Errorf("--help: code=%d out=%q", code, out)
	}
	if code, out, _ := runCLI(t, "--version"); code != 0 || strings.TrimSpace(out) != "strixc 12.0.0" {
		t.Errorf("--version: code=%d out=%q", code, out)
	}
	if code, _, _ := runCLI(t); code != 2 {
		t.Errorf("no args: code=%d, want 2", code)
	}
	if code, _, errOut := runCLI(t, "notes.txt"); code != 2 || !strings.Contains(errOut, ".st") {
		t.Errorf("bad extension: code=%d stderr=%q, want 2", code, errOut)
	}
	if code, _, _ := runCLI(t, "--bogus", "x.st"); code != 2 {
		t.Errorf("unknown option: code=%d, want 2", code)
	}
}

func TestCLITokensAndEmitC(t *testing.T) {
	dir := t.TempDir()
	src := writeFile(t, dir, "p.st", "x = 1\nprint(\"x = {x}\")\n")

	code, out, errOut := runCLI(t, src, "--tokens")
	if code != 0 || errOut != "" || !strings.Contains(out, "x") {
		t.Errorf("--tokens: code=%d out=%q stderr=%q", code, out, errOut)
	}
	code, out, errOut = runCLI(t, src, "--emit-c")
	if code != 0 || errOut != "" || !strings.Contains(out, "int main(int argc, char **argv)") ||
		!strings.Contains(out, "int32_t x = 1;") || !strings.Contains(out, `printf("x = %d\n", x);`) {
		t.Errorf("--emit-c: code=%d stderr=%q out:\n%s", code, errOut, out)
	}
}

func TestCLICompileAndRun(t *testing.T) {
	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found")
	}
	dir := t.TempDir()
	src := writeFile(t, dir, "p.st", "n = 0\nwhile n < 3 {\n    print(\"n = {n}\")\n    n += 1\n}\n")
	exe := filepath.Join(dir, "prog")
	code, out, errOut := runCLI(t, src, "-o", exe)
	if code != 0 || errOut != "" {
		t.Fatalf("compile: code=%d stderr=%q", code, errOut)
	}
	if !strings.Contains(out, "compiled") {
		t.Errorf("missing compiled message: %q", out)
	}
	if runtime.GOOS == "windows" {
		exe += ".exe"
	}
	got, err := exec.Command(exe).CombinedOutput()
	if err != nil {
		t.Fatalf("run: %v\n%s", err, got)
	}
	want := "n = 0\nn = 1\nn = 2\n"
	if strings.ReplaceAll(string(got), "\r\n", "\n") != want {
		t.Errorf("output:\n%s\nwant:\n%s", got, want)
	}
}

// TestCLIRun checks `strixc run file.st`: it compiles the file, runs it at
// once, passes stdin to the program, and prints only the program's output.
func TestCLIRun(t *testing.T) {
	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found")
	}
	dir := t.TempDir()
	src := writeFile(t, dir, "greet.st", "name = read_line()\nn = read_int()\nprint(\"Hi {name}!\", n * 2)\n")
	var out, errBuf bytes.Buffer
	code := run([]string{"run", src}, strings.NewReader("Sam\n21\n"), false, &out, &errBuf)
	if code != 0 {
		t.Fatalf("run: code=%d stderr=%q", code, errBuf.String())
	}
	if strings.ReplaceAll(out.String(), "\r\n", "\n") != "Hi Sam! 42\n" {
		t.Errorf("run output = %q, want %q", out.String(), "Hi Sam! 42\n")
	}
	if errBuf.Len() != 0 {
		t.Errorf("run stderr = %q, want empty", errBuf.String())
	}
	if code, _, _ := runCLI(t, "run"); code != 2 {
		t.Errorf("run without a file: code=%d, want 2", code)
	}
	if code, _, errOut := runCLI(t, "run", src, "--emit-c"); code != 2 || !strings.Contains(errOut, "run") {
		t.Errorf("run with --emit-c: code=%d stderr=%q, want 2", code, errOut)
	}
	bad := writeFile(t, dir, "bad.st", "x = 1\nconst y = 2\ny = 3\n")
	code, out2, errOut := runCLI(t, "run", bad)
	if code != 1 || out2 != "" || !strings.Contains(errOut, "error[E0301]") {
		t.Errorf("run with errors: code=%d out=%q stderr=%q", code, out2, errOut)
	}
}

// TestCLIKeepC checks `strixc file.st --keep-c`: the C file is saved next to
// the output binary and matches the code that gcc builds.
func TestCLIKeepC(t *testing.T) {
	dir := t.TempDir()
	src := writeFile(t, dir, "p.st", "x = 1\nprint(x)\n")
	exe := filepath.Join(dir, "out")
	code, out, errOut := runCLI(t, src, "-o", exe, "--keep-c")
	if code != 0 || errOut != "" {
		t.Fatalf("compile: code=%d stderr=%q", code, errOut)
	}
	cFile := exe + ".c"
	if !strings.Contains(out, "kept C in "+cFile) {
		t.Errorf("stdout missing kept-C message: %q", out)
	}
	cBytes, err := os.ReadFile(cFile)
	if err != nil {
		t.Fatalf("C file not written: %v", err)
	}
	if !strings.Contains(string(cBytes), "int main(int argc, char **argv)") || !strings.Contains(string(cBytes), "Generated by Strix v12.0") {
		t.Errorf("unexpected C file contents:\n%s", cBytes)
	}
}

func TestCLILibs(t *testing.T) {
	code, out, errOut := runCLI(t, "libs")
	if code != 0 {
		t.Fatalf("libs: code=%d stderr=%q", code, errOut)
	}
	for _, want := range []string{"Strix libraries (v12.0.0)", "Python-inspired (201):", "C++-inspired (30):", "C#-inspired (30):", "total: 261 libraries in lib/", "math", "cpp_algorithm", "cs_linq", "pystruct", "logging"} {
		if !strings.Contains(out, want) {
			t.Errorf("libs output missing %q:\n%s", want, out)
		}
	}
	code, out, errOut = runCLI(t, "libs", "cpp")
	if code != 0 || !strings.Contains(out, "C++-inspired (30):") || strings.Contains(out, "Python-inspired") {
		t.Errorf("libs cpp: code=%d out=%q stderr=%q", code, out, errOut)
	}
	if code, _, _ := runCLI(t, "libs", "rust"); code != 2 {
		t.Errorf("libs rust: code=%d, want 2", code)
	}
	if code, _, _ := runCLI(t, "libs", "cpp", "extra"); code != 2 {
		t.Errorf("libs with too many args: code=%d, want 2", code)
	}
}

func TestGCCArgs(t *testing.T) {
	got := gccArgs(buildOpts{level: 3}, "in.c", "out")
	want := []string{"-Wall", "-Wextra", "-O3", "in.c", "-o", "out", "-lm"}
	if runtime.GOOS == "windows" {
		want = append(want, "-lwinhttp", "-luser32", "-lgdi32")
	}
	if strings.Join(got, " ") != strings.Join(want, " ") {
		t.Errorf("default gccArgs = %v, want %v", got, want)
	}
	got = gccArgs(buildOpts{level: 0, debug: true}, "in.c", "out")
	if !strings.Contains(strings.Join(got, " "), "-O0 -g") {
		t.Errorf("debug gccArgs = %v, want -O0 -g", got)
	}
	got = gccArgs(buildOpts{level: 2, native: true, debug: true}, "in.c", "out")
	if !strings.Contains(strings.Join(got, " "), "-O2 -march=native -g") {
		t.Errorf("native+debug+opt gccArgs = %v, want -O2 -march=native -g", got)
	}
}

func TestCLIOptCheckAndBuildFlags(t *testing.T) {
	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found")
	}
	dir := t.TempDir()
	src := writeFile(t, dir, "p.st", "print(\"ok\")\n")

	// strixc check: clean file is ok, bad file shows errors and exits 1.
	code, out, errOut := runCLI(t, "check", src)
	if code != 0 || errOut != "" || !strings.Contains(out, "ok ") {
		t.Errorf("check clean: code=%d out=%q stderr=%q", code, out, errOut)
	}
	bad := writeFile(t, dir, "bad.st", "x = 1\nconst y = 2\ny = 3\n")
	code, _, errOut = runCLI(t, "check", bad)
	if code != 1 || !strings.Contains(errOut, "error[E0301]") {
		t.Errorf("check bad: code=%d stderr=%q", code, errOut)
	}
	if code, _, _ := runCLI(t, "check"); code != 2 {
		t.Errorf("check without file: code=%d, want 2", code)
	}
	if code, _, _ := runCLI(t, "check", "notes.txt"); code != 2 {
		t.Errorf("check without .st: code=%d, want 2", code)
	}

	// Build flags: --opt N, --native, --debug.
	exe := filepath.Join(dir, "out")
	code, _, errOut = runCLI(t, src, "-o", exe, "--opt", "2")
	if code != 0 || errOut != "" {
		t.Errorf("--opt 2: code=%d stderr=%q", code, errOut)
	}
	if runtime.GOOS == "windows" {
		exe += ".exe"
	}
	if got, err := exec.Command(exe).CombinedOutput(); err != nil || strings.TrimSpace(string(got)) != "ok" {
		t.Errorf("--opt 2 program: out=%q err=%v", got, err)
	}
	code, _, errOut = runCLI(t, src, "-o", filepath.Join(dir, "dbg"), "--debug", "--keep-c")
	if code != 0 || errOut != "" {
		t.Errorf("--debug: code=%d stderr=%q", code, errOut)
	}
	if code, _, _ := runCLI(t, src, "--opt", "9"); code != 2 {
		t.Errorf("--opt 9: code=%d, want 2", code)
	}
	if code, _, _ := runCLI(t, src, "--opt"); code != 2 {
		t.Errorf("--opt without value: code=%d, want 2", code)
	}
	// --debug with --opt 2, in both orders, keeps level 2 and adds -g.
	for _, flags := range [][]string{{"--debug", "--opt", "2"}, {"--opt", "2", "--debug"}} {
		args := append([]string{src, "-o", filepath.Join(dir, "dbg2")}, flags...)
		if code, _, errOut := runCLI(t, args...); code != 0 || errOut != "" {
			t.Errorf("%v: code=%d stderr=%q", flags, code, errOut)
		}
	}
	// --native compiles for this machine; the result must run here.
	nexe := filepath.Join(dir, "nat")
	code, _, errOut = runCLI(t, src, "-o", nexe, "--native", "--opt", "3")
	if code != 0 || errOut != "" {
		t.Errorf("--native: code=%d stderr=%q", code, errOut)
	}
}

func TestCLIExitBuiltin(t *testing.T) {
	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found")
	}
	dir := t.TempDir()
	src := writeFile(t, dir, "ex.st", "print(\"before\")\nexit(7)\nprint(\"after\")\n")
	code, out, errOut := runCLI(t, "run", src)
	if code != 7 || strings.TrimSpace(out) != "before" || errOut != "" {
		t.Errorf("run exit(7): code=%d out=%q stderr=%q", code, out, errOut)
	}
	bad := writeFile(t, dir, "bad_exit.st", "exit(\"x\")\n")
	code, _, errOut = runCLI(t, "check", bad)
	if code != 1 || !strings.Contains(errOut, "error[E0353]") {
		t.Errorf("exit with text arg: code=%d stderr=%q", code, errOut)
	}
	voidUse := writeFile(t, dir, "void_exit.st", "print(exit(1))\n")
	code, _, errOut = runCLI(t, "check", voidUse)
	if code != 1 || !strings.Contains(errOut, "error[E0341]") {
		t.Errorf("exit used as value: code=%d stderr=%q", code, errOut)
	}
}

func TestCLIErrorsDoNotBuildWithoutTerminal(t *testing.T) {
	dir := t.TempDir()
	src := writeFile(t, dir, "bad.st", "x = 1\nconst y = 2\ny = 3\n")
	exe := filepath.Join(dir, "badout")
	code, out, errOut := runCLI(t, src, "-o", exe)
	if code != 1 {
		t.Errorf("code=%d, want 1", code)
	}
	if out != "" {
		t.Errorf("stdout should be empty, got %q", out)
	}
	if !strings.Contains(errOut, "error[E0301]") || !strings.Contains(errOut, "y = 3") ||
		!strings.Contains(errOut, "found 1 error") {
		t.Errorf("stderr missing error details:\n%s", errOut)
	}
	if strings.Contains(errOut, "Build anyway?") {
		t.Errorf("prompt must not show when stdin is not a terminal:\n%s", errOut)
	}
	if _, err := os.Stat(exe); err == nil {
		t.Errorf("binary must not be written when the user does not confirm")
	}

	// --emit-c still prints the C for a semantic error, and exits 1.
	code, out, _ = runCLI(t, src, "--emit-c")
	if code != 1 || !strings.Contains(out, "int main(int argc, char **argv)") {
		t.Errorf("--emit-c with checker error: code=%d out=%q", code, out)
	}

	// A parse error means no C at all.
	bad := writeFile(t, dir, "parse.st", "x =\n")
	code, out, _ = runCLI(t, bad, "--emit-c")
	if code != 1 || out != "" {
		t.Errorf("--emit-c with parse error: code=%d out=%q", code, out)
	}
}

// TestCLIColorsOffWhenPiped checks that error output sent to a pipe has no
// color codes. The real-console colors are checked in console_windows_test.go.
func TestCLIColorsOffWhenPiped(t *testing.T) {
	dir := t.TempDir()
	src := writeFile(t, dir, "bad.st", "x = 1\nconst y = 2\ny = 3\n")
	code, _, errOut := runCLI(t, src)
	if code != 1 {
		t.Fatalf("code=%d, want 1", code)
	}
	if strings.Contains(errOut, "\x1b[") {
		t.Errorf("piped error output must not contain color codes:\n%q", errOut)
	}
	if !strings.Contains(errOut, "error[E0301]") || !strings.Contains(errOut, "error: found 1 error") {
		t.Errorf("piped error output missing plain error text:\n%s", errOut)
	}
}

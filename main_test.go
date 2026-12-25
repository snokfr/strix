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
	if code, out, _ := runCLI(t, "--help"); code != 0 || !strings.Contains(out, "usage:") || !strings.Contains(out, "v0.9") {
		t.Errorf("--help: code=%d out=%q", code, out)
	}
	if code, out, _ := runCLI(t, "--version"); code != 0 || strings.TrimSpace(out) != "strixc 0.9.0" {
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
	if code != 0 || errOut != "" || !strings.Contains(out, "int main(void)") ||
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
	if code != 1 || !strings.Contains(out, "int main(void)") {
		t.Errorf("--emit-c with checker error: code=%d out=%q", code, out)
	}

	// A parse error means no C at all.
	bad := writeFile(t, dir, "parse.st", "x =\n")
	code, out, _ = runCLI(t, bad, "--emit-c")
	if code != 1 || out != "" {
		t.Errorf("--emit-c with parse error: code=%d out=%q", code, out)
	}
}

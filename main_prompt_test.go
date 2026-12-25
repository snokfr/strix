package main

import (
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"testing"
)

// TestCLIPromptBuildAnyway checks the build-anyway prompt for a file with only
// semantic errors: "n" and Enter do not build, "y" builds a debug binary.
func TestCLIPromptBuildAnyway(t *testing.T) {
	dir := t.TempDir()
	// `x` is a constant, so `x = 2` is an error, but the code can still be built.
	src := writeFile(t, dir, "bad.st", "const x = 1\nx = 2\nprint(\"x = {x}\")\n")

	for _, answer := range []string{"n\n", "\n", "no\n", ""} {
		exe := filepath.Join(dir, "out-"+strings.TrimSpace(answer))
		code, _, errOut := runCLITerminal(t, answer, src, "-o", exe)
		if code != 1 {
			t.Errorf("answer %q: code=%d, want 1", answer, code)
		}
		if !strings.Contains(errOut, "Errors were found. Build anyway? [y/N]") {
			t.Errorf("answer %q: prompt missing:\n%s", answer, errOut)
		}
		if strings.Contains(errOut, "debug build") {
			t.Errorf("answer %q: must not build", answer)
		}
		if _, err := os.Stat(exe); err == nil {
			t.Errorf("answer %q: binary was written", answer)
		}
	}

	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found; cannot check the y answer end to end")
	}
	exe := filepath.Join(dir, "yesout")
	code, out, errOut := runCLITerminal(t, "y\n", src, "-o", exe)
	if code != 0 {
		t.Fatalf("answer y: code=%d stderr=%q", code, errOut)
	}
	if !strings.Contains(errOut, "debug build") || !strings.Contains(out, "compiled") {
		t.Errorf("answer y: missing debug-build note or compiled message:\nstdout: %s\nstderr: %s", out, errOut)
	}
	if runtime.GOOS == "windows" {
		exe += ".exe"
	}
	got, err := exec.Command(exe).CombinedOutput()
	if err != nil {
		t.Fatalf("run debug build: %v\n%s", err, got)
	}
	// The debug build runs the code as written, including `x = 2`.
	if strings.TrimSpace(string(got)) != "x = 2" {
		t.Errorf("debug build output = %q, want %q", string(got), "x = 2")
	}
}

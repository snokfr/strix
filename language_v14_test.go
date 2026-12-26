package main

import (
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"testing"
)

// TestCLIv14NotIn builds and runs a program that uses the `not in` operator
// with arrays, array literals, text, precedence, and a variable named `not`.
func TestCLIv14NotIn(t *testing.T) {
	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found")
	}
	dir := t.TempDir()
	src := `nums = [10, 20, 30]
print(5 not in nums, 20 not in nums, 5 not in [5, 6])
print("xyz" not in "hello", "ell" not in "hello")
print(1 + 2 not in [3], 2 + 2 not in [3])
print(true && 2 not in [1], false || "a" not in "abc")
if "cat" not in "the dog":
    print("no cat")
not = 7
print(not in [7, 8], not not in [1, 2])
`
	srcPath := writeFile(t, dir, "v14_notin.st", src)
	exe := filepath.Join(dir, "v14_notin.exe")
	if runtime.GOOS != "windows" {
		exe = filepath.Join(dir, "v14_notin")
	}
	code, _, errOut := runCLI(t, srcPath, "-o", exe)
	if code != 0 || errOut != "" {
		t.Fatalf("build: code=%d stderr=%q", code, errOut)
	}
	cmd := exec.Command(exe)
	out, err := cmd.CombinedOutput()
	if err != nil {
		t.Fatalf("run: %v\n%s", err, out)
	}
	got := strings.ReplaceAll(string(out), "\r\n", "\n")
	want := strings.Join([]string{
		"true false false",
		"true false",
		"false true",
		"true false",
		"no cat",
		"true true",
	}, "\n") + "\n"
	if got != want {
		t.Errorf("output mismatch\n--- got ---\n%s--- want ---\n%s", got, want)
	}
}

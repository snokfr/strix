package main

import (
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"testing"
)

// TestCLIv14IncDec builds and runs a program that uses prefix and postfix
// `++` and `--` on variables, array items, fields, and i64 values.
func TestCLIv14IncDec(t *testing.T) {
	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found")
	}
	dir := t.TempDir()
	src := `x = 5
x++
++x
print(x)
y = 10
y--
--y
print(y)
nums = [1, 2, 3]
nums[1]++
print(nums[0], nums[1], nums[2])
struct Pair {
    v: i32
}
p = Pair { v: 4 }
p.v++
++p.v
print(p.v)
big: i64 = 5000000000
big++
print(big)
i = 0
while i < 3:
    print(i)
    i++
`
	srcPath := writeFile(t, dir, "v14_incdec.st", src)
	exe := filepath.Join(dir, "v14_incdec.exe")
	if runtime.GOOS != "windows" {
		exe = filepath.Join(dir, "v14_incdec")
	}
	code, _, errOut := runCLI(t, srcPath, "-o", exe)
	if code != 0 || errOut != "" {
		t.Fatalf("build: code=%d stderr=%q", code, errOut)
	}
	out, err := exec.Command(exe).CombinedOutput()
	if err != nil {
		t.Fatalf("run: %v\n%s", err, out)
	}
	got := strings.ReplaceAll(string(out), "\r\n", "\n")
	want := strings.Join([]string{"7", "8", "1 3 3", "6", "5000000001", "0", "1", "2"}, "\n") + "\n"
	if got != want {
		t.Errorf("output mismatch\n--- got ---\n%s--- want ---\n%s", got, want)
	}
	for name, bad := range map[string]string{
		"const": "const C = 1\nC++\n",
		"loop":  "for i in 0..3:\n    i++\n",
		"float": "f = 1.5\nf++\n",
	} {
		path := writeFile(t, dir, "v14_bad_"+name+".st", bad)
		c, _, _ := runCLI(t, "check", path)
		if c == 0 {
			t.Errorf("%s: expected an error", name)
		}
	}
}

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

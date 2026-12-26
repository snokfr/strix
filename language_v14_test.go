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

// TestCLIv14SwitchRanges builds and runs a program that uses `case lo..hi`
// and `case lo..=hi` ranges in brace and Python-style switches, with i32 and
// i64 values, mixed single values, and a range type error.
func TestCLIv14SwitchRanges(t *testing.T) {
	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found")
	}
	dir := t.TempDir()
	src := `fn kind(n: i32) -> str:
    switch n {
        case 1..4 { return "low" }
        case 4..=6 { return "mid" }
        case 7, 8 { return "high" }
        case 20..30 { return "range" }
        else { return "other" }
    }
print(kind(1), kind(3), kind(4), kind(6), kind(7), kind(8), kind(20), kind(29), kind(30))
fn py_kind(n: i32) -> str:
    switch n:
        case 0..2, 10:
            return "small"
        case 2..=4:
            return "few"
        else:
            return "many"
print(py_kind(0), py_kind(1), py_kind(2), py_kind(4), py_kind(10), py_kind(5))
big: i64 = 5000000000
switch big:
    case 4000000000..6000000000:
        print("big in range")
    else:
        print("big out")
fn bad_range(n: i32) -> str:
    switch n:
        case 5..1:
            return "empty"
        case 0..=2:
            return "small"
        else:
            return "other"
print(bad_range(3), bad_range(1))
`
	srcPath := writeFile(t, dir, "v14_switch_range.st", src)
	exe := filepath.Join(dir, "v14_switch_range.exe")
	if runtime.GOOS != "windows" {
		exe = filepath.Join(dir, "v14_switch_range")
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
	want := strings.Join([]string{
		"low low mid mid high high range range other",
		"small small few few small many",
		"big in range",
		"other small",
	}, "\n") + "\n"
	if got != want {
		t.Errorf("output mismatch\n--- got ---\n%s--- want ---\n%s", got, want)
	}
	bad := writeFile(t, dir, "v14_switch_bad.st", "fn bad(s: str):\n    switch s:\n        case \"a\"..\"z\":\n            print(s)\n")
	c, out1, err1 := runCLI(t, "check", bad)
	if c == 0 || !strings.Contains(out1+err1, "E0346") {
		t.Errorf("range on str: code=%d out=%q err=%q, want E0346", c, out1, err1)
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

package main

import (
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"testing"
)

func runV15Program(t *testing.T, dir, name, src string, want []string) {
	t.Helper()
	srcPath := writeFile(t, dir, name+".st", src)
	exe := filepath.Join(dir, name+".exe")
	if runtime.GOOS != "windows" {
		exe = filepath.Join(dir, name)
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
	wantText := strings.Join(want, "\n") + "\n"
	if got != wantText {
		t.Errorf("output mismatch\n--- got ---\n%s--- want ---\n%s", got, wantText)
	}
}

// TestCLIv15TextIndexSlice builds and runs a program that reads characters
// with `text[i]` and takes slices with `text[start:end]`.
func TestCLIv15TextIndexSlice(t *testing.T) {
	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found")
	}
	dir := t.TempDir()
	src := `s = "hello"
print(s[0], s[4], "[" + s[99] + "]", s[-1] == "")
a = [1, 2, 3]
print(a[1], a[0] + a[2])
print("[" + s[1:4] + "]", "[" + s[:3] + "]", "[" + s[2:] + "]", "[" + s[:] + "]")
print("[" + s[3:1] + "]", s[-2:2] == "he", s[1:1] == "")
i = 1
j = 4
print(s[i:j], s[0] + s[1:3] + s[5:])
print("ab"[1], "xy"[0:1] + "z")
print(s[1 if j > 2 else 0:j])
print(s[1:5][1:3], s[1:5].len, s[2:5][0])
mn: i32 = -2147483647
mn = mn - 1
print(s[:mn] == "", s[mn:] == s, s[mn:1] == s[0])
`
	runV15Program(t, dir, "v15_text", src, []string{
		"h o [] true",
		"2 4",
		"[ell] [hel] [llo] [hello]",
		"[] true true",
		"ell hel",
		"b xz",
		"ell",
		"ll 4 l",
		"true true true",
	})
}

// TestCLIv15CondExpr builds and runs a program that uses `a if cond else b`
// with statements, calls, strings, parentheses, chained conditionals, and i64
// literal adaptation.
func TestCLIv15CondExpr(t *testing.T) {
	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found")
	}
	dir := t.TempDir()
	src := `x = 5
print(x if x > 3 else 0, 0 if x > 3 else 1)
print(1 if false else 2 if false else 3)
fn sign(n: i32) -> str:
    return "pos" if n > 0 else ("neg" if n < 0 else "zero")
print(sign(2), sign(-1), sign(0))
fn pick(a, b):
    return a if a > b else b
print(pick(3, 8), pick(10, 2))
big: i64 = 5000000000
v = 2 if true else big
print(v + 1)
y = -3
y = y if y > 0 else -y
print(y)
print("val={x if x > 0 else 0}", 10 if x == 5 else 20)
print((1 if true else 0) if false else 7)
fn noisy(tag: str, val: i32) -> i32:
    print(tag)
    return val
print(noisy("then", 1) if true else noisy("else", 2))
print(noisy("then2", 1) if false else noisy("else2", 2))
`
	runV15Program(t, dir, "v15_cond", src, []string{
		"5 0",
		"3",
		"pos neg zero",
		"8 10",
		"3",
		"3",
		"val=5 10",
		"7",
		"then",
		"1",
		"else2",
		"2",
	})
}

// TestCLIv15Errors checks the diagnostics for bad text indexes, slices, and
// conditional values.
func TestCLIv15Errors(t *testing.T) {
	dir := t.TempDir()
	cases := []struct {
		name, src, wantCode string
	}{
		{"cond_not_bool", "x = 1 if 5 else 2\n", "E0320"},
		{"cond_types", "x = 1 if true else \"a\"\n", "E0347"},
		{"cond_missing_else", "x = 1 if true\n", "E0259"},
		{"cond_empty_else", "x = 1 if true else\n", "E0259"},
		{"cond_empty_else_paren", "print(1 if true else)\n", "E0259"},
		{"cond_empty_else_bracket", "x = [1 if true else]\n", "E0259"},
		{"cond_empty_else_comma", "print(1 if true else, 2)\n", "E0259"},
		{"str_assign", "s = \"hi\"\ns[0] = \"x\"\n", "E0306"},
		{"str_assign_idx_type", "s = \"hi\"\ni: i64 = 1\ns[i] = \"x\"\n", "E0326"},
		{"str_idx_type", "s = \"hi\"\ni: i64 = 1\nprint(s[i])\n", "E0326"},
		{"index_int", "print((5)[0])\n", "E0325"},
		{"slice_int", "print((5)[0:1])\n", "E0325"},
		{"slice_type", "s = \"hi\"\nprint(s[1:true])\n", "E0326"},
		{"slice_step", "s = \"hi\"\nprint(s[1:2:3])\n", "E0213"},
		{"slice_assign", "s = \"hi\"\ns[1:2] = \"x\"\n", "E0304"},
	}
	for _, tc := range cases {
		path := writeFile(t, dir, "v15_bad_"+tc.name+".st", tc.src)
		code, out, errOut := runCLI(t, "check", path)
		if code == 0 {
			t.Errorf("%s: expected an error", tc.name)
			continue
		}
		if !strings.Contains(out+errOut, tc.wantCode) {
			t.Errorf("%s: want %s, got out=%q err=%q", tc.name, tc.wantCode, out, errOut)
		}
	}
}

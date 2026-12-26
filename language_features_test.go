package main

import (
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"testing"

	"strix/driver"
)

// TestCLIv13LanguageFeatures builds and runs a program that uses the v13.0
// syntax additions (block comments, digit separators, binary and octal
// literals) and all 16 v13.0 compiler built-ins with real files. It checks
// exact output lines.
func TestCLIv13LanguageFeatures(t *testing.T) {
	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found")
	}
	dir := t.TempDir()
	dataDir := t.TempDir()
	src := `/* block comment
   over two lines */
/* lead */ d = env("STRIX_V13_DIR")
p1 = path_join(d, "a.txt")
p2 = path_join(d, "b.txt")
p3 = path_join(d, "c.txt")
x = 1_000_000 + 0b1010 + 0o17 + 0xFF_FF
print(x, 1_234.5_6)
print(trunc(-2.7), cbrt(27.0), log1p(0.0), expm1(0.0))
print(fmod(7.0, 3.0), fmin(2.0, 5.0), fmax(2.0, 5.0), copysign(2.0, -1.0))
print(last_index_of("aXbXc", "X"), last_index_of("abc", "z"), last_index_of("abc", ""))
print(path_name("a/b/c.txt"), path_folder("a/b/c.txt"), path_extension("a/b/c.txt"))
print(path_name("/"), path_folder("/a"), path_extension(".bashrc"), path_extension("a.tar.gz"))
random_seed(42)
r = random_float(1.5, 2.5)
print(r >= 1.5 && r < 2.5)
w = write_file(p1, "hello v13")
c = copy_path(p1, p2)
m = move_path(p2, p3)
print(w, c, m, file_exists(p1), file_exists(p2), file_exists(p3), read_file(p3))
print(dir_exists(d), dir_exists(path_join(d, "missing")), remove_file(p1), remove_file(p3))
w2 = write_file(p1, "same path")
c2 = copy_path(p1, p1)
m2 = move_path(p1, p1)
rd2 = read_file(p1)
print(w2, c2, m2, rd2, remove_file(p1))
print(random_float(0.0, 0.0), random_float(3.0, 1.0))
fn v13_double(n: i32) -> i32:
    /* inner */ return n * 2
print(v13_double(4))
`
	srcPath := writeFile(t, dir, "v13_use.st", src)
	exe := filepath.Join(dir, "v13_use.exe")
	if runtime.GOOS != "windows" {
		exe = filepath.Join(dir, "v13_use")
	}
	code, _, errOut := runCLI(t, srcPath, "-o", exe)
	if code != 0 || errOut != "" {
		t.Fatalf("build: code=%d stderr=%q", code, errOut)
	}
	cmd := exec.Command(exe)
	cmd.Env = append(os.Environ(), "STRIX_V13_DIR="+filepath.ToSlash(dataDir))
	out, err := cmd.CombinedOutput()
	if err != nil {
		t.Fatalf("run: %v\n%s", err, out)
	}
	got := strings.ReplaceAll(string(out), "\r\n", "\n")
	want := strings.Join([]string{
		"1065560 1234.56",
		"-2 3 0 0",
		"1 2 5 -2",
		"3 -1 3",
		"c.txt a/b .txt",
		" /  .gz",
		"true",
		"true true true true false true hello v13",
		"true false true true",
		"true true true same path true",
		"0 3",
		"8",
	}, "\n") + "\n"
	if got != want {
		t.Errorf("output differs\n--- got ---\n%s--- want ---\n%s", got, want)
	}
}

// TestV13BuiltinChecks covers argument count/type diagnostics and untyped
// function inference for the v13.0 built-ins.
func TestV13BuiltinChecks(t *testing.T) {
	bad := []struct {
		src  string
		want string
	}{
		{"print(trunc())\n", "trunc"},
		{"print(trunc(1))\n", "trunc"},
		{"print(cbrt(\"x\"))\n", "cbrt"},
		{"print(log1p(1))\n", "log1p"},
		{"print(expm1())\n", "expm1"},
		{"print(fmod(1.0))\n", "fmod"},
		{"print(fmin(1.0, 2))\n", "fmin"},
		{"print(fmax(\"a\", 1.0))\n", "fmax"},
		{"print(copysign(1.0, 2))\n", "copysign"},
		{"print(random_float(0.0, 1))\n", "random_float"},
		{"print(random_float(0.0))\n", "random_float"},
		{"print(last_index_of(\"a\", 1))\n", "last_index_of"},
		{"print(last_index_of(\"a\"))\n", "last_index_of"},
		{"print(path_name(1))\n", "path_name"},
		{"print(path_folder())\n", "path_folder"},
		{"print(path_extension(true))\n", "path_extension"},
		{"print(dir_exists(1))\n", "dir_exists"},
		{"print(copy_path(\"a\"))\n", "copy_path"},
		{"print(move_path(\"a\", 1))\n", "move_path"},
		{"print(1__0)\n", "1__0"},
		{"print(0b102)\n", "binary"},
		{"print(0o78)\n", "octal"},
		{"print(/* open)\n", "unterminated block comment"},
	}
	for _, tc := range bad {
		res := driver.Run("v13_check.st", tc.src)
		if res.Errors.Count() == 0 {
			t.Errorf("%q: expected an error", tc.src)
			continue
		}
		if text := res.Errors.Format(false); !strings.Contains(text, tc.want) {
			t.Errorf("%q: error text does not mention %s:\n%s", tc.src, tc.want, text)
		}
	}
	good := `fn a(x):
    return trunc(x)
fn b(x):
    return cbrt(x)
fn c(x):
    return log1p(x)
fn d(x):
    return expm1(x)
fn e(x, y):
    return fmod(x, y)
fn f(x, y):
    return fmin(x, y)
fn g(x, y):
    return fmax(x, y)
fn h(x, y):
    return copysign(x, y)
fn i(lo, hi):
    return random_float(lo, hi)
fn j(s):
    return last_index_of(s, "x")
fn k(s):
    return path_name(s)
fn l(s):
    return path_folder(s)
fn m(s):
    return path_extension(s)
fn n(s):
    return dir_exists(s)
fn o(a, b):
    return copy_path(a, b)
fn p(a, b):
    return move_path(a, b)
print(a(1.5), b(8.0), c(0.0), d(0.0), e(7.0, 3.0), f(1.0, 2.0), g(1.0, 2.0), h(2.0, -1.0), i(0.0, 1.0), j("ax"), k("a/b"), l("a/b"), m("a.txt"), n("."), o("no", "no"), p("no", "no"))
`
	res := driver.Run("v13_infer.st", good)
	if res.Errors.Count() > 0 {
		t.Fatalf("untyped inference for v13 built-ins failed:\n%s", res.Errors.Format(false))
	}
	if !res.CanBuild {
		t.Fatal("untyped inference for v13 built-ins did not build")
	}
}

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

// TestCLIv11BuiltinsAndLibraries builds and runs a program that uses the v11.0
// compiler built-ins plus the upgraded digest, HMAC, glob, and shutil
// libraries with real files. It checks exact output lines.
func TestCLIv11BuiltinsAndLibraries(t *testing.T) {
	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found")
	}
	dir := t.TempDir()
	dataDir := t.TempDir()
	src := `use glob
use shutil
use hashlib
use hmac
d = env("STRIX_V11_DIR")
p1 = path_join(d, "a.txt")
p2 = path_join(d, "b.txt")
p3 = path_join(d, "c.txt")
print(round(degrees(atan2(1.0, 1.0))) == 45.0 && abs(asin(0.0)) < 0.0001 && abs(acos(1.0)) < 0.0001 && abs(atan(1.0) - 0.785398) < 0.0001)
print(sinh(0.0) == 0.0 && cosh(0.0) == 1.0 && tanh(0.0) == 0.0 && abs(radians(180.0) - 3.141592653589793) < 0.0001)
print(trim_start("  hi  ") == "hi  " && trim_end("  hi  ") == "  hi" && trim_start("   ") == "" && trim_end("   ") == "")
fn as_deg(x):
    return degrees(x)
fn as_angle(y, x):
    return atan2(y, x)
fn clean_left(s):
    return trim_start(s)
print(round(as_deg(3.141592653589793)) == 180.0 && abs(as_angle(1.0, 1.0) - atan2(1.0, 1.0)) < 0.0001 && clean_left("  ok  ") == "ok  ")
print(hashlib.sha256_hex("abc"), hashlib.sha1_hex("abc"), hashlib.md5_hex("abc"))
print(hmac.verify_sha256("key", "abc", hmac.hmac_sha256_hex("key", "abc")), hmac.verify_sha256("key", "abc", "bad"))
wr = write_file(p1, "hello")
cp = shutil.copy_file(p1, p2)
rd = read_file(p2)
sz = shutil.file_bytes(p2)
print(wr, cp, rd, sz)
mv = shutil.move_file(p2, p3)
ex2 = file_exists(p2)
rd3 = read_file(p3)
print(mv, ex2, rd3)
cx = shutil.copy_if_exists(path_join(d, "nope.txt"), path_join(d, "x.txt"))
ex = file_exists(path_join(d, "x.txt"))
print(cx, ex)
tt = shutil.touch_file(path_join(d, "t.txt"))
et = file_exists(path_join(d, "t.txt"))
tf = shutil.touch_file(d)
print(tt, et, tf)
gc = glob.count_folder(d, "*.txt")
gm = contains(glob.match_folder(d, "*.txt"), "c.txt")
gf = glob.first_folder(d, "*.txt") == "a.txt"
print(gc == 3, gm, gf)
print(shutil.copy_name("report.txt"), shutil.duplicate_name("report.txt", 2), shutil.disk_usage_text(2048), shutil.disk_usage_text(1048576), shutil.exists_in("a,b,c", "b"))
`
	srcPath := writeFile(t, dir, "v11_use.st", src)
	exe := filepath.Join(dir, "v11_use.exe")
	if runtime.GOOS != "windows" {
		exe = filepath.Join(dir, "v11_use")
	}
	code, _, errOut := runCLI(t, srcPath, "-o", exe)
	if code != 0 || errOut != "" {
		t.Fatalf("build: code=%d stderr=%q", code, errOut)
	}
	cmd := exec.Command(exe)
	cmd.Env = append(os.Environ(), "STRIX_V11_DIR="+filepath.ToSlash(dataDir))
	out, err := cmd.CombinedOutput()
	if err != nil {
		t.Fatalf("run: %v\n%s", err, out)
	}
	got := strings.ReplaceAll(string(out), "\r\n", "\n")
	want := strings.Join([]string{
		"true",
		"true",
		"true",
		"true",
		"ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad a9993e364706816aba3e25717850c26c9cd0d89d 900150983cd24fb0d6963f7d28e17f72",
		"true false",
		"true true hello 5",
		"true false hello",
		"true false",
		"true true false",
		"true true true",
		"report (copy).txt report (2).txt 2 KB 1 MB true",
	}, "\n") + "\n"
	if got != want {
		t.Errorf("output differs\n--- got ---\n%s--- want ---\n%s", got, want)
	}
}

// TestV11BuiltinChecks covers argument count/type diagnostics and untyped
// function inference for the 11 v11.0 built-ins.
func TestV11BuiltinChecks(t *testing.T) {
	bad := []struct {
		src  string
		want string
	}{
		{"print(atan())\n", "atan"},
		{"print(atan(\"x\"))\n", "atan"},
		{"print(atan2(1.0))\n", "atan2"},
		{"print(atan2(1.0, 2))\n", "atan2"},
		{"print(degrees(\"x\"))\n", "degrees"},
		{"print(radians())\n", "radians"},
		{"print(sinh(1))\n", "sinh"},
		{"print(trim_start(1))\n", "trim_start"},
		{"print(trim_end())\n", "trim_end"},
		{"fn f(x):\n    return degrees(x)\nprint(f(\"x\"))\n", "degrees"},
	}
	for _, tc := range bad {
		res := driver.Run("v11_check.st", tc.src)
		if res.Errors.Count() == 0 {
			t.Errorf("%q: expected an error", tc.src)
			continue
		}
		if text := res.Errors.Format(false); !strings.Contains(text, tc.want) {
			t.Errorf("%q: error text does not mention %s:\n%s", tc.src, tc.want, text)
		}
	}
	good := `fn a(x):
    return atan(x)
fn b(x):
    return asin(x)
fn c(x):
    return acos(x)
fn d(x):
    return sinh(x)
fn e(x):
    return cosh(x)
fn f(x):
    return tanh(x)
fn g(x):
    return degrees(x)
fn h(x):
    return radians(x)
fn i(y, x):
    return atan2(y, x)
fn j(s):
    return trim_start(s)
fn k(s):
    return trim_end(s)
print(a(1.0), b(0.5), c(0.5), d(0.5), e(0.5), f(0.5), g(180.0), h(1.0), i(1.0, 1.0), j(" x "), k(" y "))
`
	res := driver.Run("v11_infer.st", good)
	if res.Errors.Count() > 0 {
		t.Fatalf("untyped inference for v11 built-ins failed:\n%s", res.Errors.Format(false))
	}
	if !res.CanBuild {
		t.Fatal("untyped inference for v11 built-ins did not build")
	}
}

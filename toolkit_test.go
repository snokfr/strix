package main

import (
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"testing"
)

func TestCLIToolkitRuntime(t *testing.T) {
	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found")
	}
	dir := t.TempDir()
	dataDir := t.TempDir()
	src := writeFile(t, dir, "toolkit.st", `fn slug(s):
    return replace(trim(s), " ", "-")
print(slug("  hello world  "))
print(replace("a-b-a", "a", "X"), count("a-b-a", "a"), count("aaaa", "aa"))
print(split_count("red,green,blue", ","), split_get("red,green,blue", ",", 1), split_get("red,green,blue", ",", 9) == "")
print(split_count("abc", ""), split_get("abc", "", 0), split_get("abc", "", 1) == "")
print(replace("abc", "", "X"), count("abc", ""))
print(pad_start("7", 3, "0"), pad_end("hi", 5, "."), pad_start("long", 2, "0"))
print(join_text(["a", "b", "c"], "-"), join_text(["one"], ","))
nums = [5, 2, 9, 1]
sort(nums)
print(nums[0], nums[1], nums[2], nums[3], sum(nums))
texts = ["pear", "apple", "fig"]
sort(texts)
print(join_text(texts, "|"))
decs = [2.5, 1.0]
sort(decs)
print(sum(decs))
print(url_escape("a b+c/d?e=f&g"), url_unescape("a%20b+c%2Fd"))
d = env("STRIX_TOOLKIT_DIR")
p = path_join(d, "a.txt")
print(path_join("", p) == p, path_join(d, "/x") == d + "/x", path_join("a/", "/b") == "a/b", path_join("a", "//b") == "a/b")
write_file(p, "hello")
print(file_size(p), file_size(d))
make_dir(path_join(d, "sub"))
write_file(path_join(d, "sub/b.txt"), "x")
write_file(path_join(d, "z.txt"), "x")
print(read_dir(d) == "a.txt\nsub\nz.txt")
print(read_dir(path_join(d, "nope")) == "")
remove_file(p)
remove_file(path_join(d, "z.txt"))
remove_file(path_join(d, "sub/b.txt"))
r1 = remove_dir(d)
r2 = remove_dir(path_join(d, "sub"))
r3 = remove_dir(d)
print(r1 == false, r2, r3)
print(current_dir() != "")
random_seed(123)
a = random()
b = random()
random_seed(123)
c = random()
e = random()
print(a == c, b == e, a >= 0)
random_seed(99)
lo = 1000
ok = true
for i in 0..20:
    x = random_int(lo, 1005)
    if x < 1000 || x > 1005:
        ok = false
lo_min = i32(-2147483648)
print(ok, random_int(7, 7) == 7, random_int(9, 3) == 9, random_int(lo_min, 2147483647) >= lo_min)
print(time_now() > 1700000000, time_ms() > time_now() * 1000 - 5000)
sleep_ms(5)
print("done")
`)
	exe := filepath.Join(dir, "toolkit.exe")
	if runtime.GOOS != "windows" {
		exe = filepath.Join(dir, "toolkit")
	}
	code, _, errOut := runCLI(t, src, "-o", exe)
	if code != 0 || errOut != "" {
		t.Fatalf("build: code=%d stderr=%q", code, errOut)
	}
	cmd := exec.Command(exe)
	cmd.Env = append(os.Environ(), "STRIX_TOOLKIT_DIR="+filepath.ToSlash(dataDir))
	out, err := cmd.CombinedOutput()
	if err != nil {
		t.Fatalf("run: %v\n%s", err, out)
	}
	got := strings.ReplaceAll(string(out), "\r\n", "\n")
	want := strings.Join([]string{
		"hello-world",
		"X-b-X 2 2",
		"3 green true",
		"1 abc true",
		"abc 0",
		"007 hi... long",
		"a-b-c one",
		"1 2 5 9 17",
		"apple|fig|pear",
		"3.5",
		"a%20b%2Bc%2Fd%3Fe%3Df%26g a b c/d",
		"true true true true",
		"5 -1",
		"true",
		"true",
		"true true true",
		"true",
		"true true true",
		"true true true true",
		"true true",
		"done",
	}, "\n") + "\n"
	if got != want {
		t.Errorf("output differs\n--- got ---\n%s--- want ---\n%s", got, want)
	}
}

func TestCLIToolkitChecks(t *testing.T) {
	dir := t.TempDir()
	cases := []struct {
		name string
		line string
		want string
	}{
		{"replace-type", `x = replace("a", "b", 3)`, "argument 3 of `replace` must be `str`"},
		{"count-type", `x = count("a", 3)`, "argument 2 of `count` must be `str`"},
		{"split-get-index", `x = split_get("a,b", ",", "x")`, "argument 3 of `split_get` must be `i32`"},
		{"pad-width", `x = pad_start("7", "3", "0")`, "argument 2 of `pad_start` must be `i32`"},
		{"pad-fill", `x = pad_end("7", 3, 5)`, "argument 3 of `pad_end` must be `str`"},
		{"join-not-array", `x = join_text("abc", ",")`, "`join_text` needs an array of `str`"},
		{"join-wrong-item", `x = join_text([1, 2], ",")`, "`join_text` needs an array of `str`"},
		{"join-sep", `x = join_text(["a"], 5)`, "separator of `join_text` must be `str`"},
		{"sum-text", `x = sum(["a"])`, "`sum` needs an array of numbers"},
		{"sum-number", `x = sum(5)`, "`sum` needs an array of numbers"},
		{"sort-bool", `x = sort([true, false])`, "`sort` works on arrays of numbers or `str`"},
		{"sort-number", `x = sort(5)`, "`sort` needs an array"},
		{"sleep-type", `sleep_ms("x")`, "argument 1 of `sleep_ms` must be `i32`"},
		{"seed-type", `random_seed("x")`, "argument 1 of `random_seed` must be `i32`"},
		{"random-int-type", `x = random_int("a", 2)`, "argument 1 of `random_int` must be `i32`"},
		{"file-size-type", `x = file_size(1)`, "argument 1 of `file_size` must be `str`"},
		{"url-encode-type", `x = url_escape(5)`, "argument 1 of `url_escape` must be `str`"},
		{"path-join-type", `x = path_join("a", 5)`, "argument 2 of `path_join` must be `str`"},
		{"sort-void-use", `x = sort([1, 2])`, "void"},
	}
	for _, tc := range cases {
		src := writeFile(t, dir, tc.name+".st", tc.line+"\n")
		code, _, errOut := runCLI(t, "check", src)
		if code != 1 {
			t.Errorf("%s: code=%d, want 1; stderr=%q", tc.name, code, errOut)
			continue
		}
		if !strings.Contains(errOut, tc.want) {
			t.Errorf("%s: stderr missing %q:\n%s", tc.name, tc.want, errOut)
		}
	}
}

func TestCLIToolkitEmitIncludes(t *testing.T) {
	dir := t.TempDir()
	src := writeFile(t, dir, "both.st", "random_seed(1)\nprint(time_now(), random())\n")
	code, out, errOut := runCLI(t, src, "--emit-c")
	if code != 0 || errOut != "" {
		t.Fatalf("emit-c: code=%d stderr=%q", code, errOut)
	}
	if got := strings.Count(out, "#include <time.h>"); got != 1 {
		t.Errorf("time+random program has %d time.h includes, want 1", got)
	}
}

func TestCLIToolkitInference(t *testing.T) {
	src := "fn clean(s):\n    return replace(trim(s), \" \", \"_\")\nfn pick(s):\n    return split_get(s, \",\", 0)\nfn score(s):\n    return count(s, \",\") + 1\nprint(clean(\" a b \"), pick(\"x,y\"), score(\"a,b,c\"))\n"
	out := t.TempDir()
	srcPath := writeFile(t, out, "infer9.st", src)
	code, stdout, stderr := runCLI(t, srcPath, "--emit-c")
	if code != 0 || !strings.Contains(stdout, "const char * clean(const char * s)") ||
		!strings.Contains(stdout, "int32_t score(const char * s)") {
		t.Fatalf("inference emit-c: code=%d stderr=%q stdout:\n%s", code, stderr, stdout)
	}
}

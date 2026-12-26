package main

import (
	"fmt"
	"io"
	"net/http"
	"net/http/httptest"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"testing"
)

func TestCLIFileArgsEnvBuiltins(t *testing.T) {
	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found")
	}
	dir := t.TempDir()
	dataDir := t.TempDir()
	src := writeFile(t, dir, "tools.st", `print(arg_count())
print(arg_at(0), arg_at(1), arg_at(2) == "")
print(arg_at(2147483647) == "", arg_at(2147483646) == "", arg_at(-1) == "")
d = env("STRIX_TEST_DIR")
print(d != "")
p = d + "/note.txt"
m = make_dir(d + "/sub")
print("dir", m)
df = file_exists(d + "/sub")
print("dirfile", df)
w = write_file(d + "/sub/in.txt", "x")
s = read_file(d + "/sub/in.txt")
print("sub", w, s)
w = write_file(p, "hello")
e = file_exists(p)
print("write", w, e)
r = read_file(p)
print("read", r)
a = append_file(p, " world")
r2 = read_file(p)
print("append", a, r2)
rm = remove_file(p)
e2 = file_exists(p)
print("remove", rm, e2)
miss = read_file(p)
print("missing", miss == "")
`)
	exe := filepath.Join(dir, "tools.exe")
	if runtime.GOOS != "windows" {
		exe = filepath.Join(dir, "tools")
	}
	code, _, errOut := runCLI(t, src, "-o", exe)
	if code != 0 || errOut != "" {
		t.Fatalf("build: code=%d stderr=%q", code, errOut)
	}
	cmd := exec.Command(exe, "first", "two words")
	cmd.Env = append(os.Environ(), "STRIX_TEST_DIR="+dataDir)
	out, err := cmd.CombinedOutput()
	if err != nil {
		t.Fatalf("run: %v\n%s", err, out)
	}
	got := strings.ReplaceAll(string(out), "\r\n", "\n")
	want := strings.Join([]string{
		"2",
		"first two words true",
		"true true true",
		"true",
		"dir true",
		"dirfile false",
		"sub true x",
		"write true true",
		"read hello",
		"append true hello world",
		"remove true false",
		"missing true",
	}, "\n") + "\n"
	if got != want {
		t.Errorf("output differs\n--- got ---\n%s--- want ---\n%s", got, want)
	}
}

func TestCLIHTTPBuiltins(t *testing.T) {
	if runtime.GOOS != "windows" {
		t.Skip("HTTP built-ins use WinHTTP on Windows")
	}
	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found")
	}
	mux := http.NewServeMux()
	mux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != "/" {
			w.WriteHeader(http.StatusNotFound)
			fmt.Fprint(w, "missing page")
			return
		}
		fmt.Fprint(w, "root page")
	})
	mux.HandleFunc("/hello", func(w http.ResponseWriter, r *http.Request) {
		fmt.Fprint(w, "hello from server")
	})
	mux.HandleFunc("/query", func(w http.ResponseWriter, r *http.Request) {
		if r.URL.RawQuery != "x=1&y=2" {
			w.WriteHeader(http.StatusBadRequest)
			fmt.Fprintf(w, "bad query: %s", r.URL.RawQuery)
			return
		}
		fmt.Fprint(w, "query ok")
	})
	mux.HandleFunc("/echo", func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodPost {
			w.WriteHeader(http.StatusMethodNotAllowed)
			return
		}
		body, _ := io.ReadAll(r.Body)
		w.Header().Set("Content-Type", "text/plain")
		fmt.Fprintf(w, "ct=%s|body=%s", r.Header.Get("Content-Type"), body)
	})
	srv := httptest.NewServer(mux)
	defer srv.Close()

	dir := t.TempDir()
	src := writeFile(t, dir, "web.st", `u = env("STRIX_HTTP_URL")
r0 = http_get(u)
s0 = http_status()
print("root", s0, r0)
q = http_get(u + "/query?x=1&y=2")
sq = http_status()
print("query", sq, q)
b = http_get(u + "/hello")
s = http_status()
e = http_error()
print("get", s, b, e == "")
p = http_post(u + "/echo", "a=1&b=2", "application/x-test")
s2 = http_status()
print("post", s2, p)
m = http_get(u + "/missing")
s3 = http_status()
print("404", s3, m)
f = http_get("http://127.0.0.1:1/")
s4 = http_status()
er = http_error()
print("bad", s4, f == "", er != "")
`)
	exe := filepath.Join(dir, "web.exe")
	code, _, errOut := runCLI(t, src, "-o", exe)
	if code != 0 || errOut != "" {
		t.Fatalf("build: code=%d stderr=%q", code, errOut)
	}
	cmd := exec.Command(exe)
	cmd.Env = append(os.Environ(), "STRIX_HTTP_URL="+srv.URL)
	out, err := cmd.CombinedOutput()
	if err != nil {
		t.Fatalf("run: %v\n%s", err, out)
	}
	got := strings.ReplaceAll(string(out), "\r\n", "\n")
	want := strings.Join([]string{
		"root 200 root page",
		"query 200 query ok",
		"get 200 hello from server true",
		"post 200 ct=application/x-test|body=a=1&b=2",
		"404 404 missing page",
		"bad 0 true true",
	}, "\n") + "\n"
	if got != want {
		t.Errorf("output differs\n--- got ---\n%s--- want ---\n%s", got, want)
	}
}

func TestCLIGUIBuiltinsCompile(t *testing.T) {
	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found")
	}
	dir := t.TempDir()

	// Safe calls without opening a window: invalid ids return "", false, and -1.
	safe := writeFile(t, dir, "safe.st", `print(gui_text(-1) == "", gui_set_text(-1, "x") == false, gui_wait() == -1)
gui_close()
`)
	code, out, errOut := runCLI(t, "run", safe)
	if code != 0 || strings.TrimSpace(out) != "true true true" || errOut != "" {
		t.Errorf("safe gui run: code=%d out=%q stderr=%q", code, out, errOut)
	}

	// A program that uses every gui_* built-in must build warning-free. It is
	// never run, so no window opens on the user's screen.
	full := writeFile(t, dir, "full.st", `skip = false
if skip:
    ok = gui_open("Test", 400, 300)
    lbl = gui_label(10, 10, "Name")
    ent = gui_entry(10, 40, 200, "")
    btn = gui_button(10, 80, 100, 30, "OK")
    st = gui_set_text(lbl, "Hi")
    tx = gui_text(ent)
    print(ok, lbl, ent, btn, st, tx)
gui_close()
`)
	exe := filepath.Join(dir, "full")
	code, _, errOut = runCLI(t, full, "-o", exe)
	if code != 0 || errOut != "" {
		t.Errorf("full gui build: code=%d stderr=%q", code, errOut)
	}

	// The event loop must not leave a posted quit message behind after a
	// click or a window close, or the next gui_wait() would return -1 early.
	code, csrc, errOut := runCLI(t, full, "--emit-c")
	if code != 0 || errOut != "" {
		t.Errorf("full gui emit-c: code=%d stderr=%q", code, errOut)
	}
	if strings.Contains(csrc, "PostQuitMessage") {
		t.Errorf("gui helper must not post WM_QUIT (stale quit breaks the next gui_wait)")
	}
	if !strings.Contains(csrc, "PeekMessageA") {
		t.Errorf("gui_close should drain leftover messages")
	}
}

func TestCLINewBuiltinChecks(t *testing.T) {
	dir := t.TempDir()
	cases := []struct {
		name string
		src  string
		want string
	}{
		{"read_file type", "x = read_file(1)\n", "argument 1 of `read_file` must be `str`, found `i32`"},
		{"http_get args", "x = http_get(\"a\", \"b\")\n", "`http_get` expects 1 argument, but 2 were given"},
		{"write_file type", "x = write_file(\"p\", 2)\n", "argument 2 of `write_file` must be `str`, found `i32`"},
		{"gui_label type", "x = gui_label(\"x\", 2, \"t\")\n", "argument 1 of `gui_label` must be `i32`, found `str`"},
		{"gui_close value", "print(gui_close())\n", "E0341"},
	}
	for _, tc := range cases {
		src := writeFile(t, dir, strings.ReplaceAll(tc.name, " ", "_")+".st", tc.src)
		code, _, errOut := runCLI(t, "check", src)
		if code != 1 || !strings.Contains(errOut, tc.want) {
			t.Errorf("%s: code=%d stderr=%q, want %q", tc.name, code, errOut, tc.want)
		}
	}

	// Untyped functions infer the new built-in return types.
	inferDir := t.TempDir()
	inferSrc := writeFile(t, inferDir, "infer.st", `fn has_file(p):
    return file_exists(p)
fn load(p):
    return read_file(p)
fn how_many():
    return arg_count()
print(has_file("/nope_xyz"), load("/nope_xyz") == "", how_many())
`)
	code, out, errOut := runCLI(t, "run", inferSrc)
	if code != 0 || strings.TrimSpace(out) != "false true 0" || errOut != "" {
		t.Errorf("inferred builtins: code=%d out=%q stderr=%q", code, out, errOut)
	}
}

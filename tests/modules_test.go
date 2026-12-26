// Package tests holds end-to-end tests for the Strix compiler.
//
// modules_test.go covers the v7.0 library system: the bundled library folders,
// loading every library, local library files, and library errors.
package tests

import (
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"testing"

	"strix/driver"
)

func libFiles(t *testing.T, group string) []string {
	t.Helper()
	files, err := filepath.Glob(filepath.Join("..", "lib", group, "*.st"))
	if err != nil {
		t.Fatal(err)
	}
	return files
}

func writes(t *testing.T, dir, name, src string) string {
	t.Helper()
	path := filepath.Join(dir, name)
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(path, []byte(src), 0o644); err != nil {
		t.Fatal(err)
	}
	return path
}

func compileAndRun(t *testing.T, res *driver.Result) string {
	t.Helper()
	gcc, err := exec.LookPath("gcc")
	if err != nil {
		t.Logf("gcc not found; skipping compile and run (%v)", err)
		return ""
	}
	tmp := t.TempDir()
	cFile := filepath.Join(tmp, "out.c")
	if err := os.WriteFile(cFile, []byte(res.C), 0o644); err != nil {
		t.Fatal(err)
	}
	exe := filepath.Join(tmp, "out")
	if runtime.GOOS == "windows" {
		exe += ".exe"
	}
	build := exec.Command(gcc, "-Wall", "-Wextra", "-O2", cFile, "-o", exe, "-lm")
	if out, err := build.CombinedOutput(); err != nil {
		t.Fatalf("gcc failed: %v\n%s", err, out)
	} else if len(out) > 0 {
		t.Fatalf("gcc printed warnings:\n%s", out)
	}
	out, err := exec.Command(exe).CombinedOutput()
	if err != nil {
		t.Fatalf("running the program failed: %v\n%s", err, out)
	}
	return strings.ReplaceAll(string(out), "\r\n", "\n")
}

// TestLibraryCatalog checks that the three library groups are present with the
// promised counts, valid names, and description headers.
func TestLibraryCatalog(t *testing.T) {
	want := map[string]int{"python": 201, "cpp": 30, "cs": 30}
	seen := map[string]string{}
	for _, group := range []string{"python", "cpp", "cs"} {
		files := libFiles(t, group)
		if len(files) < want[group] {
			t.Errorf("%s libraries: got %d, want at least %d", group, len(files), want[group])
		}
		for _, f := range files {
			name := strings.TrimSuffix(filepath.Base(f), ".st")
			if !strings.HasPrefix(name, "cpp_") && group == "cpp" {
				t.Errorf("C++ library %s should start with cpp_", name)
			}
			if !strings.HasPrefix(name, "cs_") && group == "cs" {
				t.Errorf("C# library %s should start with cs_", name)
			}
			if prev, dup := seen[name]; dup {
				t.Errorf("library name %s is used by %s and %s", name, prev, f)
			}
			seen[name] = f
			data, err := os.ReadFile(f)
			if err != nil {
				t.Fatal(err)
			}
			firstLine := strings.SplitN(string(data), "\n", 2)[0]
			if !strings.HasPrefix(firstLine, "// "+name+" - ") {
				t.Errorf("%s: first line should be `// %s - description`, got %q", f, name, firstLine)
			}
			if strings.Contains(string(data), "\t") {
				t.Errorf("%s: library files must not contain tabs", f)
			}
		}
	}
}

// TestAllLibrariesLoad imports every bundled library in one program per group,
// generates C (which type-checks every function), compiles it with warnings as
// errors, and runs it. This proves every library parses, checks, and produces
// warning-free C.
func TestAllLibrariesLoad(t *testing.T) {
	for _, group := range []string{"python", "cpp", "cs"} {
		group := group
		t.Run(group, func(t *testing.T) {
			files := libFiles(t, group)
			if len(files) == 0 {
				t.Fatalf("no libraries in lib/%s", group)
			}
			var sb strings.Builder
			for _, f := range files {
				name := strings.TrimSuffix(filepath.Base(f), ".st")
				sb.WriteString("use " + name + "\n")
			}
			res := driver.Run("all_"+group+".st", sb.String())
			if res.Errors.Len() > 0 {
				t.Fatalf("loading all %s libraries reported errors:\n%s", group, res.Errors.Format(false))
			}
			if !res.CanBuild {
				t.Fatal("compiler did not generate C for the library set")
			}
			if out := compileAndRun(t, res); out != "" {
				t.Errorf("library-only program printed output: %q", out)
			}
		})
	}
}

// TestLocalLibraries covers `use "file.st"` libraries kept next to the program:
// same function names in two libraries, calls inside a library, and a library
// that uses a bundled library.
func TestLocalLibraries(t *testing.T) {
	dir := t.TempDir()
	writes(t, dir, "twice.st", "fn double(x: i32) -> i32:\n    return x * 2\n\nfn quadruple(x: i32) -> i32:\n    return double(double(x))\n")
	writes(t, dir, "triple.st", "fn double(x: i32) -> i32:\n    return x * 3\n")
	writes(t, dir, "uses_math.st", "use math\n\nfn gcd_twice(a: i32, b: i32) -> i32:\n    return math.gcd(a, b) * 2\n")
	mainPath := writes(t, dir, "main.st", "use \"twice.st\"\nuse \"triple.st\"\nuse \"uses_math.st\"\nprint(twice.double(5), twice.quadruple(5), triple.double(5), uses_math.gcd_twice(12, 18))\n")
	src, err := os.ReadFile(mainPath)
	if err != nil {
		t.Fatal(err)
	}
	res := driver.Run(filepath.ToSlash(mainPath), string(src))
	if res.Errors.Len() > 0 {
		t.Fatalf("unexpected errors:\n%s", res.Errors.Format(false))
	}
	for _, sym := range []string{"strixm$twice$double", "strixm$twice$quadruple", "strixm$triple$double", "strixm$uses_math$gcd_twice", "strixm$math$gcd"} {
		if !strings.Contains(res.C, sym) {
			t.Errorf("generated C is missing library symbol %s", sym)
		}
	}
	if got, want := compileAndRun(t, res), "10 20 15 12\n"; got != want {
		t.Errorf("program output = %q, want %q", got, want)
	}
}

func oneError(t *testing.T, res *driver.Result, code string) string {
	t.Helper()
	text := res.Errors.Format(false)
	if res.Errors.Count() != 1 {
		t.Fatalf("want 1 error, got %d:\n%s", res.Errors.Count(), text)
	}
	if !strings.Contains(text, "error["+code+"]") {
		t.Fatalf("want error code %s, got:\n%s", code, text)
	}
	return text
}

// TestLibraryErrors checks the v7.0 library error messages: missing library,
// missing function, not imported, cycle, top-level statements, built-in name,
// path rules, and errors inside a library file.
func TestLibraryErrors(t *testing.T) {
	t.Run("missing library", func(t *testing.T) {
		res := driver.Run("main.st", "use no_such_library\n")
		text := oneError(t, res, "E0500")
		if !strings.Contains(text, "cannot find library `no_such_library`") {
			t.Errorf("message:\n%s", text)
		}
	})
	t.Run("missing function", func(t *testing.T) {
		res := driver.Run("main.st", "use math\nprint(math.not_a_function(1))\n")
		text := oneError(t, res, "E0502")
		if !strings.Contains(text, "library `math` has no function `not_a_function`") {
			t.Errorf("message:\n%s", text)
		}
	})
	t.Run("not imported", func(t *testing.T) {
		res := driver.Run("main.st", "print(math.gcd(12, 8))\n")
		text := oneError(t, res, "E0501")
		if !strings.Contains(text, "`math` is not an imported library") || !strings.Contains(text, "add `use math`") {
			t.Errorf("message:\n%s", text)
		}
	})
	t.Run("unqualified call to a library function", func(t *testing.T) {
		res := driver.Run("main.st", "use math\nprint(gcd(12, 8))\n")
		text := oneError(t, res, "E0501")
		if !strings.Contains(text, "`gcd` is a function of library `math`") || !strings.Contains(text, "math.gcd(...)") {
			t.Errorf("message:\n%s", text)
		}
	})
	t.Run("wrong argument count uses module name", func(t *testing.T) {
		res := driver.Run("main.st", "use math\nprint(math.gcd(1))\n")
		text := oneError(t, res, "E0351")
		if !strings.Contains(text, "`math.gcd` expects 2 arguments, but 1 was given") {
			t.Errorf("message should use the library display name:\n%s", text)
		}
		if strings.Contains(text, "strixm$") || strings.Contains(text, "strixm_") {
			t.Errorf("internal symbol leaked into the error:\n%s", text)
		}
	})
	t.Run("two library files with the same base name", func(t *testing.T) {
		dir := t.TempDir()
		writes(t, dir, "a/shared.st", "fn f() -> i32:\n    return 1\n")
		writes(t, dir, "a/uses.st", "use \"shared.st\"\nfn via_a() -> i32:\n    return shared.f()\n")
		writes(t, dir, "b/shared.st", "fn g() -> i32:\n    return 2\n")
		mainPath := writes(t, dir, "main.st", "use \"a/uses.st\"\nuse \"b/shared.st\"\nprint(uses.via_a(), shared.g())\n")
		src := "use \"a/uses.st\"\nuse \"b/shared.st\"\nprint(uses.via_a(), shared.g())\n"
		res := driver.Run(filepath.ToSlash(mainPath), src)
		text := oneError(t, res, "E0507")
		if !strings.Contains(text, "two library files are named `shared`") || !strings.Contains(text, "rename one") {
			t.Errorf("message:\n%s", text)
		}
	})
	t.Run("cycle", func(t *testing.T) {
		dir := t.TempDir()
		writes(t, dir, "a.st", "use \"b.st\"\nfn a() -> i32:\n    return b.b()\n")
		writes(t, dir, "b.st", "use \"a.st\"\nfn b() -> i32:\n    return a.a()\n")
		mainPath := writes(t, dir, "main.st", "use \"a.st\"\nprint(a.a())\n")
		res := driver.Run(filepath.ToSlash(mainPath), "use \"a.st\"\nprint(a.a())\n")
		text := oneError(t, res, "E0504")
		if !strings.Contains(text, "library cycle: a -> b -> a") {
			t.Errorf("message:\n%s", text)
		}
	})
	t.Run("top-level statement in library", func(t *testing.T) {
		dir := t.TempDir()
		writes(t, dir, "bad.st", "x = 1\nfn f() -> i32:\n    return 2\n")
		mainPath := writes(t, dir, "main.st", "use \"bad.st\"\nprint(bad.f())\n")
		res := driver.Run(filepath.ToSlash(mainPath), "use \"bad.st\"\nprint(bad.f())\n")
		text := oneError(t, res, "E0505")
		if !strings.Contains(text, "library `bad` cannot have top-level statements") || !strings.Contains(text, "bad.st:1:1") {
			t.Errorf("message:\n%s", text)
		}
	})
	t.Run("builtin function name in library", func(t *testing.T) {
		dir := t.TempDir()
		writes(t, dir, "bad.st", "fn sqrt(x: f64) -> f64:\n    return x\n")
		mainPath := writes(t, dir, "main.st", "use \"bad.st\"\nprint(1)\n")
		res := driver.Run(filepath.ToSlash(mainPath), "use \"bad.st\"\nprint(1)\n")
		text := oneError(t, res, "E0508")
		if !strings.Contains(text, "library function name `sqrt` is built in") {
			t.Errorf("message:\n%s", text)
		}
	})
	t.Run("library path must be .st", func(t *testing.T) {
		res := driver.Run("main.st", "use \"helpers.txt\"\n")
		oneError(t, res, "E0507")
	})
	t.Run("use inside a function", func(t *testing.T) {
		res := driver.Run("main.st", "fn f() -> i32:\n    use math\n    return 1\n")
		if res.Errors.Count() == 0 || !strings.Contains(res.Errors.Format(false), "error[E0506]") {
			t.Errorf("want E0506, got:\n%s", res.Errors.Format(false))
		}
		if !res.LexParse {
			t.Error("a misplaced `use` must be a parse error")
		}
	})
	t.Run("error inside a library shows the library file", func(t *testing.T) {
		dir := t.TempDir()
		writes(t, dir, "bad.st", "fn broken(x: i32) -> i32:\n    return x + \"no\"\n")
		mainPath := writes(t, dir, "main.st", "use \"bad.st\"\nprint(bad.broken(1))\n")
		res := driver.Run(filepath.ToSlash(mainPath), "use \"bad.st\"\nprint(bad.broken(1))\n")
		text := oneError(t, res, "E0314")
		badPath := filepath.ToSlash(filepath.Join(dir, "bad.st"))
		if !strings.Contains(text, "--> "+badPath+":2:") {
			t.Errorf("error should point at the library file %s:\n%s", badPath, text)
		}
		if !strings.Contains(text, `return x + "no"`) {
			t.Errorf("error should show the library source line:\n%s", text)
		}
	})
	t.Run("parse error in a library stops the build", func(t *testing.T) {
		dir := t.TempDir()
		writes(t, dir, "bad.st", "fn broken( -> i32:\n    return 1\n")
		mainPath := writes(t, dir, "main.st", "use \"bad.st\"\nprint(bad.broken(1))\n")
		res := driver.Run(filepath.ToSlash(mainPath), "use \"bad.st\"\nprint(bad.broken(1))\n")
		if res.Errors.Len() == 0 || !res.LexParse || res.CanBuild {
			t.Errorf("parse error in a library must stop the build (errors=%d lexparse=%v canbuild=%v)", res.Errors.Count(), res.LexParse, res.CanBuild)
		}
	})
}

// TestLibraryDocsMatchExports checks the library architecture catalog: every
// bundled library appears once in docs/LIBRARIES.md, and the Functions list of
// each entry is exactly the set of public (non-underscore) functions exported
// by that library file. Private helpers start with `_` and are not catalogued.
func TestLibraryDocsMatchExports(t *testing.T) {
	docBytes, err := os.ReadFile(filepath.Join("..", "docs", "LIBRARIES.md"))
	if err != nil {
		t.Fatal(err)
	}
	docs := map[string]map[string]bool{}
	for _, line := range strings.Split(string(docBytes), "\n") {
		line = strings.TrimRight(line, "\r")
		if !strings.HasPrefix(line, "- **`") {
			continue
		}
		rest := line[len("- **`"):]
		end := strings.Index(rest, "`**")
		if end < 0 {
			continue
		}
		name := rest[:end]
		fi := strings.Index(line, "Functions: ")
		if fi < 0 {
			t.Errorf("docs/LIBRARIES.md entry for %s has no Functions list", name)
			continue
		}
		list := strings.TrimSuffix(line[fi+len("Functions: "):], ".")
		set := map[string]bool{}
		for _, part := range strings.Split(list, ", ") {
			fn := strings.Trim(strings.TrimSpace(part), "`")
			if fn != "" {
				if set[fn] {
					t.Errorf("docs/LIBRARIES.md entry for %s lists function %s more than once", name, fn)
				}
				set[fn] = true
			}
		}
		if _, dup := docs[name]; dup {
			t.Errorf("docs/LIBRARIES.md lists %s more than once", name)
		}
		docs[name] = set
	}
	count := 0
	for _, group := range []string{"python", "cpp", "cs"} {
		for _, f := range libFiles(t, group) {
			count++
			name := strings.TrimSuffix(filepath.Base(f), ".st")
			data, err := os.ReadFile(f)
			if err != nil {
				t.Fatal(err)
			}
			exports := map[string]bool{}
			for _, line := range strings.Split(string(data), "\n") {
				line = strings.TrimRight(line, "\r")
				if !strings.HasPrefix(line, "fn ") {
					continue
				}
				rest := line[len("fn "):]
				p := strings.Index(rest, "(")
				if p < 0 {
					continue
				}
				fn := strings.TrimSpace(rest[:p])
				if fn != "" && !strings.HasPrefix(fn, "_") {
					exports[fn] = true
				}
			}
			docSet, ok := docs[name]
			if !ok {
				t.Errorf("docs/LIBRARIES.md has no entry for %s", name)
				continue
			}
			for fn := range exports {
				if !docSet[fn] {
					t.Errorf("docs/LIBRARIES.md entry for %s is missing function %s", name, fn)
				}
			}
			for fn := range docSet {
				if !exports[fn] {
					t.Errorf("docs/LIBRARIES.md entry for %s lists extra function %s", name, fn)
				}
			}
		}
	}
	if count != len(docs) {
		t.Errorf("found %d library files but %d docs/LIBRARIES.md entries", count, len(docs))
	}
}

// TestLibraryArchitectureScale guards the v12.0 expansion: every bundled
// library must expose at least 9 public functions (4-6 before v12 plus at
// least 5 new ones), and the catalog must expose at least 3,500 public
// functions in total (1,823 before v12, so this is over 1,000 new features).
func TestLibraryArchitectureScale(t *testing.T) {
	total := 0
	minExports := 0
	minLib := ""
	for _, group := range []string{"python", "cpp", "cs"} {
		for _, f := range libFiles(t, group) {
			data, err := os.ReadFile(f)
			if err != nil {
				t.Fatal(err)
			}
			count := 0
			for _, line := range strings.Split(string(data), "\n") {
				line = strings.TrimRight(line, "\r")
				if !strings.HasPrefix(line, "fn ") {
					continue
				}
				rest := line[len("fn "):]
				p := strings.Index(rest, "(")
				if p < 0 {
					continue
				}
				fn := strings.TrimSpace(rest[:p])
				if fn != "" && !strings.HasPrefix(fn, "_") {
					count++
				}
			}
			if count < 9 {
				t.Errorf("%s has %d public functions, want at least 9", f, count)
			}
			if minLib == "" || count < minExports {
				minExports = count
				minLib = f
			}
			total += count
		}
	}
	if total < 3500 {
		t.Errorf("catalog has %d public functions, want at least 3500 (over 1000 new over the v11 baseline of 1823)", total)
	}
	if total < 1823+1000 {
		t.Errorf("catalog has %d public functions, want more than 1000 new over the 1823 baseline", total)
	}
	t.Logf("catalog: %d public functions, smallest library %s with %d", total, minLib, minExports)
}

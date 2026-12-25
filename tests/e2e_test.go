// Package tests holds end-to-end tests for the Strix compiler.
//
// Each case in tests/cases has a .st file and one of:
//   - name.out : the program must compile cleanly, run, and print this output
//   - name.err : the compiler must report exactly these errors (colors off)
//
// A file may also have name.c: the expected generated C, compared exactly.
//
// Set STRIX_UPDATE=1 to rewrite the .c, .out, and .err golden files.
package tests

import (
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"testing"

	"strix/diag"
	"strix/driver"
)

func errorText(file, src string, res *driver.Result) string {
	return res.Errors.Format(false) +
		diag.Summary(res.Errors.Count(), file, false) + "\n"
}

func exists(path string) bool {
	_, err := os.Stat(path)
	return err == nil
}

func TestCases(t *testing.T) {
	files, err := filepath.Glob("cases/*.st")
	if err != nil {
		t.Fatal(err)
	}
	if len(files) == 0 {
		t.Fatal("no test cases found in tests/cases")
	}
	update := os.Getenv("STRIX_UPDATE") == "1"
	gccPath, gccErr := exec.LookPath("gcc")

	for _, path := range files {
		path := path
		name := strings.TrimSuffix(path, ".st")
		t.Run(filepath.Base(name), func(t *testing.T) {
			srcBytes, err := os.ReadFile(path)
			if err != nil {
				t.Fatal(err)
			}
			file := filepath.ToSlash(path)
			src := string(srcBytes)
			res := driver.Run(file, src)

			outPath := name + ".out"
			errPath := name + ".err"
			cPath := name + ".c"
			isErrorCase := exists(errPath) || !exists(outPath)

			if isErrorCase {
				if res.Errors.Count() == 0 && res.Errors.Len() == 0 {
					t.Fatalf("expected errors, but the compiler reported none")
				}
				got := errorText(file, src, res)
				if update {
					if err := os.WriteFile(errPath, []byte(got), 0o644); err != nil {
						t.Fatal(err)
					}
				}
				wantBytes, err := os.ReadFile(errPath)
				if err != nil {
					t.Fatalf("missing golden file %s (run with STRIX_UPDATE=1): %v", errPath, err)
				}
				if got != string(wantBytes) {
					t.Errorf("error output differs from %s\n--- got ---\n%s\n--- want ---\n%s",
						errPath, got, string(wantBytes))
				}
				return
			}

			// Clean program: no errors allowed.
			if res.Errors.Len() > 0 {
				t.Fatalf("unexpected compiler errors:\n%s", errorText(file, src, res))
			}
			if !res.CanBuild {
				t.Fatalf("compiler did not generate C for a clean program")
			}

			// Generated C golden, when present.
			if update {
				if err := os.WriteFile(cPath, []byte(res.C), 0o644); err != nil {
					t.Fatal(err)
				}
			}
			if exists(cPath) {
				wantBytes, err := os.ReadFile(cPath)
				if err != nil {
					t.Fatal(err)
				}
				if res.C != string(wantBytes) {
					t.Errorf("generated C differs from %s\n--- got ---\n%s\n--- want ---\n%s",
						cPath, res.C, string(wantBytes))
				}
			}

			// Compile and run the generated C.
			if gccErr != nil {
				t.Logf("gcc not found; skipping compile and run (%v)", gccErr)
				return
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
			build := exec.Command(gccPath, "-Wall", "-Wextra", "-O2", cFile, "-o", exe, "-lm")
			if out, err := build.CombinedOutput(); err != nil {
				t.Fatalf("gcc failed: %v\n%s\n--- generated C ---\n%s", err, out, res.C)
			} else if len(out) > 0 {
				t.Errorf("gcc printed warnings:\n%s", out)
			}

			runOut, err := exec.Command(exe).CombinedOutput()
			if err != nil {
				t.Fatalf("running the program failed: %v\n%s", err, runOut)
			}
			gotOut := strings.ReplaceAll(string(runOut), "\r\n", "\n")
			wantOutBytes, err := os.ReadFile(outPath)
			if err != nil {
				t.Fatalf("missing golden file %s: %v", outPath, err)
			}
			wantOut := strings.ReplaceAll(string(wantOutBytes), "\r\n", "\n")
			if gotOut != wantOut {
				t.Errorf("program output differs\n--- got ---\n%s\n--- want ---\n%s", gotOut, wantOut)
			}
		})
	}
}

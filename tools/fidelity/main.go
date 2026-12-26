// Command fidelity runs the Strix library fidelity pass.
//
// Each round checks:
//   - the catalog: 201 Python-inspired, 30 C++-inspired, 30 C#-inspired files
//   - every library file: name, header, origin line, no tabs, no bad exports
//   - every library loads, checks, and generates C with the current compiler
//   - docs/LIBRARIES.md lists every library exactly once
//   - the runtime fixture (tools/fidelity/fixture.st) builds and prints
//     FIDELITY OK with the expected library results
//
// The checks run in a different order each round. Use -rounds 100 (or more) for
// a full fidelity pass, and -report docs/FIDELITY.md to save a report.
package main

import (
	"flag"
	"fmt"
	"io"
	"math/rand"
	"net/http"
	"net/http/httptest"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"runtime"
	"sort"
	"strings"
	"time"

	"strix/check"
	"strix/driver"
)

var groups = []struct {
	key   string
	dir   string
	count int
}{
	{"python", "python", 201},
	{"cpp", "cpp", 30},
	{"cs", "cs", 30},
}

type lib struct {
	group string
	name  string
	path  string
	src   string
	fns   []string
}

var keywords = map[string]bool{
	"fn": true, "return": true, "if": true, "elif": true, "else": true,
	"while": true, "for": true, "in": true, "step": true, "break": true,
	"continue": true, "print": true, "const": true, "struct": true,
	"switch": true, "case": true, "true": true, "false": true,
	"i32": true, "i64": true, "f64": true, "bool": true, "str": true,
	"use": true, "def": true, "let": true, "mut": true,
}

var fnRE = regexp.MustCompile(`(?m)^fn\s+([A-Za-z_][A-Za-z0-9_]*)\s*\(`)

type report struct {
	rounds       int
	libs         int
	checks       int
	failures     []string
	roundTimes   []time.Duration
	fixtureCalls int
}

func main() {
	rootFlag := flag.String("root", ".", "Strix project root")
	roundsFlag := flag.Int("rounds", 100, "number of fidelity rounds (100 for a full pass)")
	reportPath := flag.String("report", "", "write a Markdown report to this file")
	flag.Parse()

	root, err := filepath.Abs(*rootFlag)
	if err != nil {
		fail("root: %v", err)
	}
	if *roundsFlag < 1 {
		fail("-rounds must be at least 1")
	}
	libs, rootErrs := loadCatalog(root)
	if len(rootErrs) > 0 {
		for _, e := range rootErrs {
			fmt.Fprintln(os.Stderr, "FAIL:", e)
		}
		os.Exit(1)
	}
	docsPath := filepath.Join(root, "docs", "LIBRARIES.md")
	docsBytes, err := os.ReadFile(docsPath)
	if err != nil {
		fail("cannot read %s: %v", docsPath, err)
	}
	docs := string(docsBytes)

	// Build the runtime fixture once, then run it in every round.
	fixturePath := filepath.Join(root, "tools", "fidelity", "fixture.st")
	fixtureSrc, err := os.ReadFile(fixturePath)
	if err != nil {
		fail("cannot read fixture: %v", err)
	}
	fixtureCalls := 0
	for _, line := range strings.Split(string(fixtureSrc), "\n") {
		if strings.HasPrefix(strings.TrimSpace(line), "check(") {
			fixtureCalls++
		}
	}
	fixtureExe, err := buildFixture(root, string(fixtureSrc))
	if err != nil {
		fail("fixture build: %v", err)
	}
	defer os.RemoveAll(filepath.Dir(fixtureExe))

	// Local HTTP server for the runtime fixture. The compiler's http_get and
	// http_post use WinHTTP, which is only wired up on Windows; other systems
	// skip the network checks through an empty STRIX_TEST_URL.
	testURL := ""
	if runtime.GOOS == "windows" {
		srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			switch r.URL.Path {
			case "/":
				fmt.Fprint(w, "hello from server")
			case "/echo":
				body, _ := io.ReadAll(r.Body)
				w.Header().Set("Content-Type", "text/plain")
				fmt.Fprintf(w, "ct=%s|body=%s", r.Header.Get("Content-Type"), body)
			default:
				w.WriteHeader(http.StatusNotFound)
				fmt.Fprint(w, "missing page")
			}
		}))
		defer srv.Close()
		testURL = srv.URL
	}

	rep := &report{rounds: *roundsFlag, libs: len(libs), fixtureCalls: fixtureCalls}
	startAll := time.Now()
	for round := 1; round <= *roundsFlag; round++ {
		roundStart := time.Now()
		before := len(rep.failures)
		rng := rand.New(rand.NewSource(int64(round)*7919 + 17))
		order := rng.Perm(len(libs))

		// Catalog checks (vary order every round).
		byGroup := map[string]int{}
		seen := map[string]bool{}
		for _, idx := range order {
			l := libs[idx]
			byGroup[l.group]++
			rep.checks++
			if seen[l.name] {
				rep.add("round %d: duplicate library name %s", round, l.name)
			}
			seen[l.name] = true

			rep.checks += 5
			if !strings.HasPrefix(l.src, "// "+l.name+" - ") {
				rep.add("round %d: %s first line must be `// %s - description`", round, l.path, l.name)
			}
			lines := strings.SplitN(l.src, "\n", 3)
			if len(lines) < 2 || !strings.HasPrefix(lines[1], "// Ported subset of") {
				rep.add("round %d: %s second line must start with `// Ported subset of`", round, l.path)
			}
			if strings.Contains(l.src, "\t") {
				rep.add("round %d: %s contains a tab", round, l.path)
			}
			if keywords[l.name] || len(l.fns) < 3 {
				rep.add("round %d: %s has a bad name or too few functions (%d)", round, l.path, len(l.fns))
			}
			for _, fn := range l.fns {
				rep.checks++
				if check.IsBuiltin(fn) {
					rep.add("round %d: %s exports built-in name `%s`", round, l.path, fn)
				}
				if strings.Contains(fn, "f64") {
					rep.add("round %d: %s export `%s` contains the hidden type name", round, l.path, fn)
				}
			}

			// Compile this library on its own: parse, resolve, check, generate C.
			rep.checks++
			res := driver.Run(filepath.Join("fidelity", fmt.Sprintf("round%02d", round), l.name+".st"), "use "+l.name+"\n")
			if res.Errors.Len() > 0 {
				rep.add("round %d: loading %s failed:\n%s", round, l.name, res.Errors.Format(false))
				continue
			}
			if !res.CanBuild || res.C == "" {
				rep.add("round %d: loading %s produced no C", round, l.name)
				continue
			}
			rep.checks++
			if !strings.Contains(res.C, "strixm$"+l.name+"$") {
				rep.add("round %d: generated C for %s has no library symbol", round, l.name)
			}
			if strings.Contains(res.C, "strixm_") {
				rep.add("round %d: generated C for %s uses the old symbol prefix", round, l.name)
			}
			rep.checks++
			if strings.Count(docs, "**`"+l.name+"`**") != 1 {
				rep.add("round %d: docs/LIBRARIES.md lists `%s` %d times, want 1", round, l.name, strings.Count(docs, "**`"+l.name+"`**"))
			}
		}
		for _, g := range groups {
			rep.checks++
			if byGroup[g.dir] != g.count {
				rep.add("round %d: %s has %d libraries, want %d", round, g.dir, byGroup[g.dir], g.count)
			}
		}

		// Runtime fixture, with a fresh data folder every round.
		rep.checks++
		fixtureDir, dirErr := os.MkdirTemp("", "strix-fidelity-data-*")
		if dirErr != nil {
			rep.add("round %d: fixture data folder: %v", round, dirErr)
			continue
		}
		cmd := exec.Command(fixtureExe)
		cmd.Env = append(os.Environ(),
			"STRIX_FIDELITY_DIR="+fixtureDir,
			"STRIX_TEST_URL="+testURL,
			"STRIX_FIDELITY_NOPE=",
		)
		out, err := cmd.CombinedOutput()
		os.RemoveAll(fixtureDir)
		got := strings.ReplaceAll(string(out), "\r\n", "\n")
		if err != nil || strings.TrimSpace(got) != "FIDELITY OK" {
			rep.add("round %d: fixture failed: %v output=%q", round, err, got)
		}

		rep.roundTimes = append(rep.roundTimes, time.Since(roundStart))
		fmt.Printf("round %2d/%d: %d new failures, %s\n", round, *roundsFlag, len(rep.failures)-before, time.Since(roundStart).Round(time.Millisecond))
	}
	total := time.Since(startAll)

	fmt.Printf("\nfidelity: %d rounds, %d libraries, %d checks, %d failures, %s\n", rep.rounds, rep.libs, rep.checks, len(rep.failures), total.Round(time.Millisecond))
	if len(rep.failures) > 0 {
		for _, f := range rep.failures {
			fmt.Fprintln(os.Stderr, "FAIL:", f)
		}
		os.Exit(1)
	}
	if *reportPath != "" {
		if err := os.WriteFile(*reportPath, []byte(rep.markdown(total)), 0o644); err != nil {
			fail("write report: %v", err)
		}
		fmt.Println("wrote", *reportPath)
	}
}

func (r *report) add(format string, args ...any) {
	if len(r.failures) < 40 {
		r.failures = append(r.failures, fmt.Sprintf(format, args...))
	}
}

func (r *report) markdown(total time.Duration) string {
	var sb strings.Builder
	fmt.Fprintf(&sb, "# Strix library fidelity report\n\n")
	fmt.Fprintf(&sb, "Generated by `go run ./tools/fidelity -rounds %d -report docs/FIDELITY.md` on %s.\n\n", r.rounds, time.Now().UTC().Format("2006-01-02"))
	fmt.Fprintf(&sb, "- Rounds: **%d**\n", r.rounds)
	fmt.Fprintf(&sb, "- Libraries checked: **%d** (201 Python-inspired, 30 C++-inspired, 30 C#-inspired)\n", r.libs)
	fmt.Fprintf(&sb, "- Checks run: **%d**\n", r.checks)
	fmt.Fprintf(&sb, "- Runtime fixture assertions per round: **%d**\n", r.fixtureCalls)
	fmt.Fprintf(&sb, "- Total time: **%s**\n", total.Round(time.Millisecond))
	fmt.Fprintf(&sb, "- Failures: **%d**\n\n", len(r.failures))
	sb.WriteString("## What each round checks\n\n")
	sb.WriteString("1. The catalog counts and unique module names.\n")
	sb.WriteString("2. Every file's first line (`// name - description`), origin line (`// Ported subset of ...`), tabs, name rules, function count, built-in function names, and hidden type name in exports.\n")
	sb.WriteString("3. Every library imports alone through the real compiler (lex, parse, load, check, C codegen).\n")
	sb.WriteString("4. Every library appears exactly once in `docs/LIBRARIES.md`.\n")
	sb.WriteString("5. Every library emits the new `strixm$name$fn` symbols and no old `strixm_` symbols.\n")
	sb.WriteString("6. The runtime fixture compiles once with gcc and runs every round; it checks real results from old and new libraries plus v8.0 file, argument, environment, HTTP (local test server), and safe GUI fallback behavior, v9.0 time/random/text/array/folder/path/URL calls, and v10.0 logging levels, formats, JSON, filters, stream, file, and rotation checks, v11.0 compiler built-ins, real SHA-256/SHA-1/MD5 and HMAC-SHA256 digests, cmath, statistics, random, JSON, pathlib, pyfiglet, table renderers, and tqdm checks, v12.0 expanded-library feature checks across all 261 modules, v13.0 syntax (block comments, digit separators, binary and octal literals) and compiler built-in checks, v14.0 syntax (`not in`, `++`/`--`, switch ranges) and compiler built-in checks, v15.0 syntax (text indexing, slices, conditional values) checks, and must print `FIDELITY OK`.\n\n")
	sb.WriteString("The order of libraries is shuffled with a new deterministic seed each round, so ordering bugs show up.\n\n")
	sb.WriteString("## Fixture assertions\n\n")
	sb.WriteString("The fixture is `tools/fidelity/fixture.st`. It covers: math, base64, roman, json, validators, pystruct, cpp_algorithm, cpp_numeric, cpp_bitset, cs_linq, stringcase, semver, webcolors, mimetypes, pathvalidate, textdistance, soundex, anytree, networkx, base58, zlib, geopy, mibian, convertdate, babel, periodictable, jellyfish, humanfriendly, croniter, inflection, isodate, xmltodict, quopri, filetype, base62, shortuuid, bitmath, iso4217, pycountry, pytimeparse, aniso8601, fuzzywuzzy, rapidfuzz, pytrie, bidict, frozendict, plus v8.0 command-line arguments, files, environment, HTTP, and safe GUI fallbacks, v9.0 time/random/text/array/folder/path/URL checks, v10.0 logging levels, formatting, JSON escaping, filters, stream, file, and rotation checks, v11.0 compiler built-ins and library architecture checks (SHA-256/SHA-1/MD5, HMAC-SHA256, cmath, statistics, random, JSON, pathlib, pyfiglet, rich/prettytable/terminaltables/tabulate, tqdm), v12.0 expanded-library features across all 261 libraries (1,740 new public functions), and v13.0 syntax and compiler built-ins (block comments, digit separators, binary and octal literals, trunc, cbrt, log1p, expm1, fmod, fmin, fmax, copysign, last_index_of, path_name, path_folder, path_extension, dir_exists, copy_path, move_path, random_float), v14.0 syntax (`not in`, `++`/`--`, switch ranges) and compiler built-ins (asinh, acosh, atanh, dist, logn, parse_long, replace_once, cap_first), and v15.0 syntax (text indexing `text[i]`, slices `text[start:end]`, conditional values `a if cond else b`).\n\n")
	sb.WriteString("## Round times\n\n| Round | Time |\n|------:|-----:|\n")
	for i, d := range r.roundTimes {
		fmt.Fprintf(&sb, "| %d | %s |\n", i+1, d.Round(time.Millisecond))
	}
	if len(r.failures) > 0 {
		sb.WriteString("\n## Failures\n\n")
		for _, f := range r.failures {
			fmt.Fprintf(&sb, "- %s\n", f)
		}
	}
	return sb.String()
}

func loadCatalog(root string) ([]lib, []string) {
	var libs []lib
	var errs []string
	seen := map[string]string{}
	for _, g := range groups {
		dir := filepath.Join(root, "lib", g.dir)
		entries, err := os.ReadDir(dir)
		if err != nil {
			errs = append(errs, fmt.Sprintf("cannot read %s: %v", dir, err))
			continue
		}
		var names []string
		for _, e := range entries {
			if !e.IsDir() && strings.HasSuffix(e.Name(), ".st") {
				names = append(names, strings.TrimSuffix(e.Name(), ".st"))
			}
		}
		sort.Strings(names)
		if len(names) != g.count {
			errs = append(errs, fmt.Sprintf("%s has %d libraries, want %d", dir, len(names), g.count))
		}
		for _, name := range names {
			path := filepath.Join(dir, name+".st")
			data, err := os.ReadFile(path)
			if err != nil {
				errs = append(errs, fmt.Sprintf("cannot read %s: %v", path, err))
				continue
			}
			if prev, dup := seen[name]; dup {
				errs = append(errs, fmt.Sprintf("library name %s used by %s and %s", name, prev, path))
			}
			seen[name] = path
			l := lib{group: g.dir, name: name, path: path, src: string(data)}
			for _, m := range fnRE.FindAllStringSubmatch(l.src, -1) {
				l.fns = append(l.fns, m[1])
			}
			libs = append(libs, l)
		}
	}
	return libs, errs
}

func buildFixture(root, src string) (string, error) {
	res := driver.Run(filepath.Join("tools", "fidelity", "fixture.st"), src)
	if res.Errors.Len() > 0 {
		return "", fmt.Errorf("errors:\n%s", res.Errors.Format(false))
	}
	if !res.CanBuild {
		return "", fmt.Errorf("no C generated")
	}
	gcc, err := exec.LookPath("gcc")
	if err != nil {
		return "", fmt.Errorf("gcc not found: %v", err)
	}
	tmp, err := os.MkdirTemp("", "strix-fidelity-*")
	if err != nil {
		return "", err
	}
	cPath := filepath.Join(tmp, "fixture.c")
	if err := os.WriteFile(cPath, []byte(res.C), 0o644); err != nil {
		os.RemoveAll(tmp)
		return "", err
	}
	exe := filepath.Join(tmp, "fixture")
	if runtime.GOOS == "windows" {
		exe += ".exe"
	}
	gccArgs := []string{"-Wall", "-Wextra", "-O2", cPath, "-o", exe, "-lm"}
	if runtime.GOOS == "windows" {
		gccArgs = append(gccArgs, "-lwinhttp", "-luser32", "-lgdi32")
	}
	cmd := exec.Command(gcc, gccArgs...)
	cmd.Dir = root
	if out, err := cmd.CombinedOutput(); err != nil {
		os.RemoveAll(tmp)
		return "", fmt.Errorf("gcc: %v\n%s", err, out)
	} else if len(out) > 0 {
		os.RemoveAll(tmp)
		return "", fmt.Errorf("gcc warnings:\n%s", out)
	}
	return exe, nil
}

func fail(format string, args ...any) {
	fmt.Fprintf(os.Stderr, "fidelity: "+format+"\n", args...)
	os.Exit(1)
}

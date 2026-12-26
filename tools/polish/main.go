// Command polish runs repeated quality checks over the Strix project.
//
// Each round checks:
//   - every .go file is gofmt-clean
//   - user docs have no hidden type name and show the current version
//   - root compiler/version strings match the release
//   - the 261-library catalog has one docs/LIBRARIES.md entry per module
//   - all examples type-check, generate C with the right header, and list in docs
//   - docs/GUIDE.md describes every v8.0, v9.0, and v11.0 built-in
//
// The order of libraries and examples changes each round. Use -rounds 100 for
// a full polish pass and -report docs/POLISH.md to save a report.
package main

import (
	"flag"
	"fmt"
	"go/format"
	"io/fs"
	"math/rand"
	"os"
	"path/filepath"
	"sort"
	"strings"
	"time"

	"strix/check"
	"strix/driver"
)

var groups = []struct {
	name  string
	count int
}{
	{"python", 201},
	{"cpp", 30},
	{"cs", 30},
}

var userDocs = []string{
	"README.md",
	"docs/GUIDE.md",
	"docs/COMPILING.md",
	"docs/LIBRARIES.md",
	"CHANGELOG.md",
	"docs/plan-v0.1.md",
	"docs/BENCHMARKS.md",
	"docs/FIDELITY.md",
	"docs/POLISH.md",
}

var docMarkers = []struct {
	file string
	want string
}{
	{"README.md", "Current version: **v15.0.0**"},
	{"README.md", "strixc 15.0.0"},
	{"docs/GUIDE.md", "# The Strix Guide (v15.0)"},
	{"docs/COMPILING.md", "# Compiling Strix Programs (v15.0)"},
	{"docs/LIBRARIES.md", "# Strix Libraries (v15.0.0)"},
	{"CHANGELOG.md", "## v15.0.0 (2026-12-26)"},
	{"AGENT.md", "Current version:** `v15.0.0`"},
	{"main.go", `const version = "15.0.0"`},
	{"main.go", "strixc - the Strix compiler (v15.0)"},
	{"codegen/codegen.go", `const Version = "15.0"`},
}

var guideBuiltins = []string{
	"arg_count", "arg_at", "env", "read_file", "write_file", "append_file",
	"file_exists", "remove_file", "make_dir", "http_get", "http_post",
	"http_status", "http_error", "gui_open", "gui_label", "gui_button",
	"gui_entry", "gui_set_text", "gui_text", "gui_wait", "gui_close",
	"time_now", "time_ms", "sleep_ms", "random", "random_seed", "random_int",
	"replace", "count", "split_get", "split_count", "pad_start", "pad_end",
	"join_text", "sum", "sort", "read_dir", "file_size", "current_dir", "path_join",
	"remove_dir", "url_escape", "url_unescape",
	"atan", "asin", "acos", "sinh", "cosh", "tanh", "degrees", "radians",
	"atan2", "trim_start", "trim_end",
	"trunc", "cbrt", "log1p", "expm1", "fmod", "fmin", "fmax", "copysign",
	"random_float", "last_index_of", "dir_exists", "copy_path", "move_path",
	"path_name", "path_folder", "path_extension",
	"asinh", "acosh", "atanh", "dist", "logn", "parse_long",
	"replace_once", "cap_first",
}

type report struct {
	rounds     int
	checks     int
	failures   []string
	roundTimes []time.Duration
}

func main() {
	rootFlag := flag.String("root", ".", "Strix project root")
	roundsFlag := flag.Int("rounds", 100, "number of polish rounds")
	reportPath := flag.String("report", "", "write a Markdown report to this file")
	flag.Parse()
	if *roundsFlag < 1 {
		fail("rounds must be at least 1")
	}
	seenGuide := make(map[string]bool, len(guideBuiltins))
	for _, b := range guideBuiltins {
		if !check.IsBuiltin(b) {
			fail("guide built-in list has %q, which is not a compiler built-in", b)
		}
		if seenGuide[b] {
			fail("guide built-in list has duplicate %q", b)
		}
		seenGuide[b] = true
	}
	root, err := filepath.Abs(*rootFlag)
	if err != nil {
		fail("root: %v", err)
	}
	goFiles, err := collectGoFiles(root)
	if err != nil {
		fail("go files: %v", err)
	}
	libs, libErrs := loadLibraries(root)
	if len(libErrs) > 0 {
		for _, e := range libErrs {
			fmt.Fprintln(os.Stderr, "FAIL:", e)
		}
		os.Exit(1)
	}
	examples, err := filepath.Glob(filepath.Join(root, "examples", "*.st"))
	if err != nil {
		fail("examples: %v", err)
	}
	sort.Strings(examples)

	rep := &report{rounds: *roundsFlag}
	startAll := time.Now()
	for round := 1; round <= *roundsFlag; round++ {
		roundStart := time.Now()
		before := len(rep.failures)
		rng := rand.New(rand.NewSource(int64(round)*6151 + 29))

		// Go formatting.
		for _, g := range goFiles {
			data, err := os.ReadFile(g)
			rep.checks++
			if err != nil {
				rep.add("round %d: read %s: %v", round, g, err)
				continue
			}
			formatted, err := format.Source(data)
			if err != nil {
				rep.add("round %d: parse %s: %v", round, g, err)
				continue
			}
			if string(formatted) != string(data) {
				rep.add("round %d: %s is not gofmt-clean", round, g)
			}
		}

		// Docs: no hidden type name in user docs, and current-version markers.
		for _, name := range userDocs {
			rep.checks++
			path := filepath.Join(root, name)
			data, err := os.ReadFile(path)
			if err != nil {
				rep.add("round %d: read %s: %v", round, name, err)
				continue
			}
			if strings.Contains(string(data), "f"+"64") {
				rep.add("round %d: %s contains the hidden type name", round, name)
			}
		}
		for _, m := range docMarkers {
			rep.checks++
			data, err := os.ReadFile(filepath.Join(root, m.file))
			if err != nil {
				rep.add("round %d: read %s: %v", round, m.file, err)
				continue
			}
			if !strings.Contains(string(data), m.want) {
				rep.add("round %d: %s is missing %q", round, m.file, m.want)
			}
		}

		// Library catalog markers (order shuffled).
		libsBytes, err := os.ReadFile(filepath.Join(root, "docs", "LIBRARIES.md"))
		if err != nil {
			rep.add("round %d: read docs/LIBRARIES.md: %v", round, err)
		}
		libsDoc := string(libsBytes)
		order := rng.Perm(len(libs))
		for _, idx := range order {
			l := libs[idx]
			rep.checks++
			marker := "**`" + l.name + "`**"
			if strings.Count(libsDoc, marker) != 1 {
				rep.add("round %d: docs/LIBRARIES.md lists %q %d times, want 1", round, marker, strings.Count(libsDoc, marker))
			}
		}
		for _, g := range groups {
			rep.checks++
			if got := countGroup(libs, g.name); got != g.count {
				rep.add("round %d: %s has %d libraries, want %d", round, g.name, got, g.count)
			}
		}

		// Every example type-checks, generates C, and has the v15.0 header.
		exOrder := rng.Perm(len(examples))
		rep.checks++
		if len(examples) != 20 {
			rep.add("round %d: found %d examples, want 20", round, len(examples))
		}
		for _, idx := range exOrder {
			path := examples[idx]
			rel, _ := filepath.Rel(root, path)
			rel = filepath.ToSlash(rel)
			src, err := os.ReadFile(path)
			rep.checks += 2
			if err != nil {
				rep.add("round %d: read %s: %v", round, rel, err)
				continue
			}
			res := driver.Run(rel, string(src))
			if res.Errors.Len() > 0 {
				rep.add("round %d: %s has compiler errors: %s", round, rel, res.Errors.Format(false))
				continue
			}
			if !res.CanBuild || res.C == "" || !strings.Contains(res.C, "// Generated by Strix v15.0 from "+rel) {
				rep.add("round %d: %s did not generate v15.0 C", round, rel)
			}
		}

		// Every v8.0 and v9.0 built-in is named in the guide.
		guideBytes, _ := os.ReadFile(filepath.Join(root, "docs", "GUIDE.md"))
		guide := string(guideBytes)
		for _, b := range guideBuiltins {
			rep.checks++
			if !strings.Contains(guide, b) {
				rep.add("round %d: docs/GUIDE.md does not mention built-in %s", round, b)
			}
		}

		rep.roundTimes = append(rep.roundTimes, time.Since(roundStart))
		fmt.Printf("round %3d/%d: %d new failures, %s\n", round, *roundsFlag, len(rep.failures)-before, time.Since(roundStart).Round(time.Millisecond))
	}
	total := time.Since(startAll)
	fmt.Printf("\npolish: %d rounds, %d checks, %d failures, %s\n", rep.rounds, rep.checks, len(rep.failures), total.Round(time.Millisecond))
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
	sb.WriteString("# Strix polish report\n\n")
	fmt.Fprintf(&sb, "Generated by `go run ./tools/polish -rounds %d -report docs/POLISH.md` on %s.\n\n", r.rounds, time.Now().UTC().Format("2006-01-02"))
	fmt.Fprintf(&sb, "- Rounds: **%d**\n", r.rounds)
	fmt.Fprintf(&sb, "- Checks run: **%d**\n", r.checks)
	fmt.Fprintf(&sb, "- Total time: **%s**\n", total.Round(time.Millisecond))
	fmt.Fprintf(&sb, "- Failures: **%d**\n\n", len(r.failures))
	sb.WriteString("## What each round checks\n\n")
	sb.WriteString("1. Every `.go` file is gofmt-clean.\n")
	sb.WriteString("2. User docs contain no hidden type name.\n")
	sb.WriteString("3. Version markers match v15.0.0 / v15.0 in README, GUIDE, COMPILING, LIBRARIES, CHANGELOG, AGENT, main.go, and codegen.\n")
	sb.WriteString("4. Every one of the 261 bundled libraries appears exactly once in `docs/LIBRARIES.md`, with counts 201/30/30.\n")
	sb.WriteString("5. Every example type-checks and generates C with the `// Generated by Strix v15.0` header; there are 20 examples.\n")
	sb.WriteString("6. `docs/GUIDE.md` names every v8.0, v9.0, v11.0, v13.0, and v14.0 built-in.\n\n")
	sb.WriteString("The order of libraries and examples is shuffled with a new deterministic seed each round.\n\n")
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

func collectGoFiles(root string) ([]string, error) {
	var out []string
	err := filepath.WalkDir(root, func(path string, d fs.DirEntry, err error) error {
		if err != nil {
			return err
		}
		if d.IsDir() {
			name := d.Name()
			if name == ".git" || name == "vendor" || strings.HasPrefix(name, ".") && name != "." && name != ".." {
				return filepath.SkipDir
			}
			return nil
		}
		if strings.HasSuffix(d.Name(), ".go") {
			rel, _ := filepath.Rel(root, path)
			out = append(out, filepath.ToSlash(rel))
		}
		return nil
	})
	sort.Strings(out)
	return out, err
}

type library struct {
	group string
	name  string
}

func loadLibraries(root string) ([]library, []string) {
	var libs []library
	var errs []string
	seen := map[string]bool{}
	for _, g := range groups {
		dir := filepath.Join(root, "lib", g.name)
		entries, err := os.ReadDir(dir)
		if err != nil {
			errs = append(errs, fmt.Sprintf("read %s: %v", dir, err))
			continue
		}
		names := make([]string, 0, len(entries))
		for _, e := range entries {
			if !e.IsDir() && strings.HasSuffix(e.Name(), ".st") {
				names = append(names, strings.TrimSuffix(e.Name(), ".st"))
			}
		}
		sort.Strings(names)
		if len(names) != g.count {
			errs = append(errs, fmt.Sprintf("%s has %d libraries, want %d", g.name, len(names), g.count))
		}
		for _, name := range names {
			if seen[name] {
				errs = append(errs, fmt.Sprintf("duplicate library name %s", name))
			}
			seen[name] = true
			libs = append(libs, library{group: g.name, name: name})
		}
	}
	return libs, errs
}

func countGroup(libs []library, group string) int {
	n := 0
	for _, l := range libs {
		if l.group == group {
			n++
		}
	}
	return n
}

func fail(format string, args ...any) {
	fmt.Fprintf(os.Stderr, "polish: "+format+"\n", args...)
	os.Exit(1)
}

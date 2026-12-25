// Package loader resolves `use` lines. It finds and parses library files,
// renames each library's functions so two libraries never clash, and rewrites
// qualified calls such as `math.gcd(12, 8)` into calls to the renamed
// function. The checker and code generator then see one flat program.
package loader

import (
	"fmt"
	"os"
	"path/filepath"
	"sort"
	"strings"

	"strix/ast"
	"strix/check"
	"strix/diag"
	"strix/lexer"
	"strix/parser"
)

// symbol is the internal name of a library function. `$` cannot appear in a
// Strix identifier, so no user function or library export can clash with it.
// GCC accepts `$` in C identifiers on every target Strix supports.
func symbol(mod, fn string) string { return "strixm$" + mod + "$" + fn }

// module is one loaded library.
type module struct {
	name   string // import name, also the name used in calls
	path   string // file the library came from
	local  map[string]bool
	fns    []*ast.FnDecl
	broken bool // the file had lex or parse errors
}

type resolver struct {
	errs         *diag.List
	roots        []string
	loaded       map[string]*module
	loading      []string
	mergedFuncs  []*ast.FnDecl
	mergedStruct []*ast.StructDecl
	mainFns      map[string]bool // functions defined by the main program
}

// Resolve loads every library named by prog's `use` lines (and the `use`
// lines of those libraries), merges library functions and structs into prog,
// and rewrites qualified calls. It returns true when a library had lex or
// parse errors (so the caller must not treat the program as buildable).
func Resolve(mainFile string, prog *ast.Program, errs *diag.List) bool {
	r := &resolver{
		errs:    errs,
		roots:   libraryRoots(mainFile),
		loaded:  map[string]*module{},
		mainFns: map[string]bool{},
	}
	for _, fn := range prog.Funcs {
		r.mainFns[fn.Name] = true
	}
	bad := false
	imports := map[string]*module{}
	mainDir := "."
	if mainFile != "" {
		mainDir = filepath.Dir(mainFile)
	}
	for _, u := range prog.Uses {
		m, pbad := r.loadUse(u, mainDir)
		if pbad {
			bad = true
		}
		if m != nil {
			imports[u.Name] = m
		}
	}
	r.rewriteMain(prog, imports)
	if len(r.mergedStruct) > 0 {
		prog.Structs = append(prog.Structs, r.mergedStruct...)
	}
	if len(r.mergedFuncs) > 0 {
		prog.Funcs = append(prog.Funcs, r.mergedFuncs...)
	}
	return bad
}

// loadUse loads one library and returns it. parseBad is true when its file
// had lex or parse errors.
func (r *resolver) loadUse(u *ast.UseDecl, fromDir string) (*module, bool) {
	if m, ok := r.loaded[u.Name]; ok {
		// The same module name must always mean the same file. Two files with
		// the same base name (a/shared.st and b/shared.st) would otherwise
		// silently share one namespace.
		if u.IsPath && m.path != "" {
			if p := r.findFile(u, fromDir); p != "" && !samePath(p, m.path) {
				r.add(u.NamePos, len([]rune(u.Name)), "E0507",
					fmt.Sprintf("two library files are named `%s`: `%s` and `%s`", u.Name, m.path, p),
					"library names must be unique; rename one of the files")
				return &module{name: u.Name, local: map[string]bool{}, broken: true}, false
			}
		}
		return m, false
	}
	// fail remembers a broken placeholder, so calls to this library become
	// quiet bad expressions instead of piling up "not imported" errors.
	fail := func() *module {
		m := &module{name: u.Name, local: map[string]bool{}, broken: true}
		r.loaded[u.Name] = m
		return m
	}
	for i, name := range r.loading {
		if name == u.Name {
			chain := append(append([]string{}, r.loading[i:]...), u.Name)
			r.add(u.NamePos, len([]rune(u.Name)), "E0504",
				fmt.Sprintf("library cycle: %s", strings.Join(chain, " -> ")),
				"remove one `use` line so libraries do not import each other in a loop")
			return fail(), false
		}
	}
	path := r.findFile(u, fromDir)
	if path == "" {
		if u.IsPath {
			r.add(u.NamePos, len([]rune(u.Raw)), "E0500",
				fmt.Sprintf("cannot find library file `%s`", u.Raw),
				fmt.Sprintf("check the path; it is looked up next to the file that uses it (from `%s`)", fromDir))
		} else {
			r.add(u.NamePos, len([]rune(u.Name)), "E0500",
				fmt.Sprintf("cannot find library `%s`", u.Name),
				fmt.Sprintf("add `%s.st` to a `lib` folder, or set `STRIX_STD` to your library folder", u.Name))
		}
		return fail(), false
	}
	data, err := os.ReadFile(path)
	if err != nil {
		r.add(u.NamePos, len([]rune(u.Name)), "E0509",
			fmt.Sprintf("cannot read library `%s`: %v", u.Name, err),
			"check that the file can be read")
		return fail(), false
	}
	src := string(data)
	r.errs.AddSource(path, src)

	before := r.errs.Len()
	toks := lexer.Lex(path, src, r.errs)
	libProg := parser.Parse(path, toks, r.errs)
	broken := r.errs.Len() > before

	m := &module{name: u.Name, path: path, local: map[string]bool{}, broken: broken}
	if len(libProg.Stmts) > 0 {
		first := libProg.Stmts[0]
		r.add(first.StmtPos(), 1, "E0505",
			fmt.Sprintf("library `%s` cannot have top-level statements", u.Name),
			"library files hold functions and structs; move this code into a `fn`")
	}
	for _, fn := range libProg.Funcs {
		if check.IsBuiltin(fn.Name) {
			r.add(fn.NamePos, len([]rune(fn.Name)), "E0508",
				fmt.Sprintf("library function name `%s` is built in; pick another name", fn.Name),
				fmt.Sprintf("built-ins like `sqrt` or `len` are always there; rename this function for `%s`", u.Name))
			continue
		}
		m.local[fn.Name] = true
	}

	r.loading = append(r.loading, u.Name)
	imports := map[string]*module{}
	bad := broken
	for _, iu := range libProg.Uses {
		child, cbad := r.loadUse(iu, filepath.Dir(path))
		if cbad {
			bad = true
		}
		if child != nil {
			imports[iu.Name] = child
		}
	}
	r.loading = r.loading[:len(r.loading)-1]

	if !broken {
		for _, fn := range libProg.Funcs {
			if !m.local[fn.Name] {
				continue
			}
			orig := fn.Name
			fn.Display = u.Name + "." + orig
			fn.Name = symbol(u.Name, orig)
			m.fns = append(m.fns, fn)
		}
		for _, fn := range m.fns {
			r.rewriteBlock(fn.Body, m, imports)
		}
		r.mergedStruct = append(r.mergedStruct, libProg.Structs...)
		r.mergedFuncs = append(r.mergedFuncs, m.fns...)
	}
	r.loaded[u.Name] = m
	return m, bad
}

// samePath reports whether two paths point at the same file.
func samePath(a, b string) bool {
	aa, errA := filepath.Abs(a)
	bb, errB := filepath.Abs(b)
	if errA != nil || errB != nil {
		return filepath.Clean(a) == filepath.Clean(b)
	}
	return filepath.Clean(aa) == filepath.Clean(bb)
}

func (r *resolver) add(pos ast.Pos, length int, code, msg, help string) {
	r.errs.Add(diag.Diag{Code: code, Pos: pos, Len: length, Msg: msg, Help: help})
}

// findFile looks for the library file. A path form (`use "x.st"`) is looked up
// next to the importing file first. A name form (`use math`) is looked up in
// every library root.
func (r *resolver) findFile(u *ast.UseDecl, fromDir string) string {
	fileExists := func(p string) bool {
		info, err := os.Stat(p)
		return err == nil && !info.IsDir()
	}
	if u.IsPath {
		rel := filepath.FromSlash(u.Raw)
		if fileExists(filepath.Join(fromDir, rel)) {
			return filepath.ToSlash(filepath.Join(fromDir, rel))
		}
		if fileExists(rel) {
			return filepath.ToSlash(rel)
		}
		for _, root := range r.roots {
			if p := filepath.Join(root, rel); fileExists(p) {
				return filepath.ToSlash(p)
			}
		}
		return ""
	}
	for _, root := range r.roots {
		if p := filepath.Join(root, u.Name+".st"); fileExists(p) {
			return filepath.ToSlash(p)
		}
	}
	return ""
}

// LibraryRoots lists the folders that are searched for libraries. mainFile is
// the file being compiled; its folder comes first so a project can keep its
// own libraries next to its code. The folders around the compiler, the current
// folder, and $STRIX_STD are searched too, including `lib`, `lib/python`,
// `lib/cpp`, and `lib/cs` under each one.
func LibraryRoots(mainFile string) []string {
	return libraryRoots(mainFile)
}

// LibraryBases lists the base folders where a `lib` folder may live: next to
// the compiled file, the current folder and its parent, $STRIX_STD, and the
// compiler itself.
func LibraryBases(mainFile string) []string {
	var bases []string
	addBase := func(dir string) {
		dir = filepath.Clean(dir)
		if dir == "" {
			return
		}
		for _, b := range bases {
			if b == dir {
				return
			}
		}
		bases = append(bases, dir)
	}
	if mainFile != "" {
		addBase(filepath.Dir(mainFile))
	}
	if cwd, err := os.Getwd(); err == nil {
		addBase(cwd)
		addBase(filepath.Join(cwd, ".."))
	}
	if env := os.Getenv("STRIX_STD"); env != "" {
		addBase(env)
	}
	if exe, err := os.Executable(); err == nil {
		addBase(filepath.Dir(exe))
	}
	return bases
}

func libraryRoots(mainFile string) []string {
	bases := LibraryBases(mainFile)
	var roots []string
	seen := map[string]bool{}
	add := func(dir string) {
		dir = filepath.Clean(dir)
		if dir == "" || seen[dir] {
			return
		}
		seen[dir] = true
		roots = append(roots, dir)
	}
	// `lib` folders come first, for every base, so a bundled library is not
	// hidden by an unrelated file with the same name next to the program
	// (for example examples/math.st when a program writes `use math`).
	for _, base := range bases {
		add(filepath.Join(base, "lib"))
		add(filepath.Join(base, "lib", "python"))
		add(filepath.Join(base, "lib", "cpp"))
		add(filepath.Join(base, "lib", "cs"))
	}
	// Then the plain folders, for project libraries kept next to the code.
	for _, base := range bases {
		add(base)
	}
	return roots
}

// ---- rewriting ----

func (r *resolver) rewriteMain(prog *ast.Program, imports map[string]*module) {
	for _, fn := range prog.Funcs {
		r.rewriteBlock(fn.Body, nil, imports)
	}
	for _, st := range prog.Stmts {
		r.rewriteStmt(st, nil, imports)
	}
}

func (r *resolver) rewriteBlock(b *ast.BlockStmt, own *module, imports map[string]*module) {
	if b == nil {
		return
	}
	for _, st := range b.Stmts {
		r.rewriteStmt(st, own, imports)
	}
}

func (r *resolver) rewriteStmt(st ast.Stmt, own *module, imports map[string]*module) {
	switch s := st.(type) {
	case *ast.DeclStmt:
		s.Value = r.rewriteExpr(s.Value, own, imports)
	case *ast.AssignStmt:
		s.Target = r.rewriteExpr(s.Target, own, imports)
		s.Value = r.rewriteExpr(s.Value, own, imports)
	case *ast.IfStmt:
		s.Cond = r.rewriteExpr(s.Cond, own, imports)
		r.rewriteBlock(s.Then, own, imports)
		if s.Else != nil {
			r.rewriteStmt(s.Else, own, imports)
		}
	case *ast.WhileStmt:
		s.Cond = r.rewriteExpr(s.Cond, own, imports)
		r.rewriteBlock(s.Body, own, imports)
	case *ast.ForRangeStmt:
		s.Start = r.rewriteExpr(s.Start, own, imports)
		s.End = r.rewriteExpr(s.End, own, imports)
		if s.Step != nil {
			s.Step = r.rewriteExpr(s.Step, own, imports)
		}
		r.rewriteBlock(s.Body, own, imports)
	case *ast.ForEachStmt:
		s.Iter = r.rewriteExpr(s.Iter, own, imports)
		r.rewriteBlock(s.Body, own, imports)
	case *ast.SwitchStmt:
		s.Value = r.rewriteExpr(s.Value, own, imports)
		for i := range s.Cases {
			for j, v := range s.Cases[i].Values {
				s.Cases[i].Values[j] = r.rewriteExpr(v, own, imports)
			}
			r.rewriteBlock(s.Cases[i].Body, own, imports)
		}
		if s.Else != nil {
			r.rewriteBlock(s.Else, own, imports)
		}
	case *ast.ReturnStmt:
		if s.Value != nil {
			s.Value = r.rewriteExpr(s.Value, own, imports)
		}
	case *ast.PrintStmt:
		for i := range s.Parts {
			if s.Parts[i].Expr != nil {
				s.Parts[i].Expr = r.rewriteExpr(s.Parts[i].Expr, own, imports)
			}
		}
	case *ast.BlockStmt:
		r.rewriteBlock(s, own, imports)
	case *ast.ExprStmt:
		s.X = r.rewriteExpr(s.X, own, imports)
	}
}

func (r *resolver) rewriteExpr(e ast.Expr, own *module, imports map[string]*module) ast.Expr {
	switch x := e.(type) {
	case *ast.CallExpr:
		for i := range x.Args {
			x.Args[i] = r.rewriteExpr(x.Args[i], own, imports)
		}
		if x.Module != "" {
			if own != nil && x.Module == own.name && own.local[x.Name] {
				// `math.helper()` written inside the math library itself.
				x.Name = symbol(own.name, x.Name)
				x.Module = ""
				x.ModulePos = ast.Pos{}
				return x
			}
			mod := imports[x.Module]
			if mod == nil {
				r.add(x.ModulePos, len([]rune(x.Module)), "E0501",
					fmt.Sprintf("`%s` is not an imported library", x.Module),
					fmt.Sprintf("add `use %s` at the top of the file, or check the name", x.Module))
				return &ast.BadExpr{Pos: x.Pos}
			}
			if mod.broken {
				// The library file has its own errors. Do not add more.
				return &ast.BadExpr{Pos: x.Pos}
			}
			if !mod.local[x.Name] {
				r.add(x.Pos, len([]rune(x.Name)), "E0502",
					fmt.Sprintf("library `%s` has no function `%s`", mod.name, x.Name),
					fmt.Sprintf("check the name in docs/LIBRARIES.md, or look at the functions `%s` defines", mod.name))
				return &ast.BadExpr{Pos: x.Pos}
			}
			x.Name = symbol(mod.name, x.Name)
			x.Module = ""
			x.ModulePos = ast.Pos{}
			return x
		}
		if own != nil && own.local[x.Name] && !check.IsBuiltin(x.Name) {
			x.Name = symbol(own.name, x.Name)
			return x
		}
		// In the main program, a plain call to a library function is a common
		// mistake. Point at the module name instead of "unknown function".
		if own == nil && !r.mainFns[x.Name] && !check.IsBuiltin(x.Name) {
			var mods []string
			for mn, mod := range imports {
				if mod != nil && !mod.broken && mod.local[x.Name] {
					mods = append(mods, mn)
				}
			}
			if len(mods) > 0 {
				sort.Strings(mods)
				mod := mods[0]
				r.add(x.Pos, len([]rune(x.Name)), "E0501",
					fmt.Sprintf("`%s` is a function of library `%s`, not a plain name", x.Name, mod),
					fmt.Sprintf("write `%s.%s(...)`; library functions need the module name in front", mod, x.Name))
				return &ast.BadExpr{Pos: x.Pos}
			}
		}
		return x
	case *ast.UnaryExpr:
		x.X = r.rewriteExpr(x.X, own, imports)
	case *ast.BinaryExpr:
		x.Left = r.rewriteExpr(x.Left, own, imports)
		x.Right = r.rewriteExpr(x.Right, own, imports)
	case *ast.CastExpr:
		x.X = r.rewriteExpr(x.X, own, imports)
	case *ast.IndexExpr:
		x.X = r.rewriteExpr(x.X, own, imports)
		x.Index = r.rewriteExpr(x.Index, own, imports)
	case *ast.FieldExpr:
		x.X = r.rewriteExpr(x.X, own, imports)
	case *ast.ArrayLitExpr:
		for i := range x.Elems {
			x.Elems[i] = r.rewriteExpr(x.Elems[i], own, imports)
		}
	case *ast.StructLitExpr:
		for i := range x.Fields {
			x.Fields[i].Value = r.rewriteExpr(x.Fields[i].Value, own, imports)
		}
	case *ast.StringLitExpr:
		if x.HasInterp {
			for i := range x.Parts {
				if x.Parts[i].Expr != nil {
					x.Parts[i].Expr = r.rewriteExpr(x.Parts[i].Expr, own, imports)
				}
			}
		}
	}
	return e
}

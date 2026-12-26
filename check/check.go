// Package check does the semantic checks: names, types, constants, returns,
// loops, calls, structs, and arrays. It checks every statement and records
// every error, so the compiler reports all errors in one run.
package check

import (
	"fmt"
	"path/filepath"
	"strings"

	"strix/ast"
	"strix/diag"
)

const maxI32 = 2147483647

type varInfo struct {
	typ      ast.Type
	constant bool
	kind     string // "local", "const", "param", "for", "for-each"
	name     string
}

type scope struct {
	parent *scope
	vars   map[string]varInfo
}

type structInfo struct {
	decl   *ast.StructDecl
	fields map[string]ast.Type
	order  []string
}

func (si *structInfo) describeFields() string {
	if len(si.order) == 0 {
		return fmt.Sprintf("`%s` has no fields", si.decl.Name)
	}
	return fmt.Sprintf("fields of `%s`: %s", si.decl.Name, strings.Join(si.order, ", "))
}

// builtin describes a built-in function.
type builtin struct {
	name    string
	minArgs int
	maxArgs int
}

var builtins = map[string]builtin{
	"abs": {name: "abs", minArgs: 1, maxArgs: 1},
	"min": {name: "min", minArgs: 2, maxArgs: 2},
	"max": {name: "max", minArgs: 2, maxArgs: 2},

	"sqrt":  {name: "sqrt", minArgs: 1, maxArgs: 1},
	"floor": {name: "floor", minArgs: 1, maxArgs: 1},
	"ceil":  {name: "ceil", minArgs: 1, maxArgs: 1},
	"round": {name: "round", minArgs: 1, maxArgs: 1},
	"sin":   {name: "sin", minArgs: 1, maxArgs: 1},
	"cos":   {name: "cos", minArgs: 1, maxArgs: 1},
	"tan":   {name: "tan", minArgs: 1, maxArgs: 1},
	"log":   {name: "log", minArgs: 1, maxArgs: 1},
	"log2":  {name: "log2", minArgs: 1, maxArgs: 1},
	"log10": {name: "log10", minArgs: 1, maxArgs: 1},
	"exp":   {name: "exp", minArgs: 1, maxArgs: 1},
	"pow":   {name: "pow", minArgs: 2, maxArgs: 2},

	// More decimal math helpers (v11.0).
	"atan":    {name: "atan", minArgs: 1, maxArgs: 1},
	"asin":    {name: "asin", minArgs: 1, maxArgs: 1},
	"acos":    {name: "acos", minArgs: 1, maxArgs: 1},
	"sinh":    {name: "sinh", minArgs: 1, maxArgs: 1},
	"cosh":    {name: "cosh", minArgs: 1, maxArgs: 1},
	"tanh":    {name: "tanh", minArgs: 1, maxArgs: 1},
	"degrees": {name: "degrees", minArgs: 1, maxArgs: 1},
	"radians": {name: "radians", minArgs: 1, maxArgs: 1},
	"atan2":   {name: "atan2", minArgs: 2, maxArgs: 2},

	// More decimal math, text, and path helpers (v13.0).
	"trunc":          {name: "trunc", minArgs: 1, maxArgs: 1},
	"cbrt":           {name: "cbrt", minArgs: 1, maxArgs: 1},
	"log1p":          {name: "log1p", minArgs: 1, maxArgs: 1},
	"expm1":          {name: "expm1", minArgs: 1, maxArgs: 1},
	"fmod":           {name: "fmod", minArgs: 2, maxArgs: 2},
	"fmin":           {name: "fmin", minArgs: 2, maxArgs: 2},
	"fmax":           {name: "fmax", minArgs: 2, maxArgs: 2},
	"copysign":       {name: "copysign", minArgs: 2, maxArgs: 2},
	"random_float":   {name: "random_float", minArgs: 2, maxArgs: 2},
	"last_index_of":  {name: "last_index_of", minArgs: 2, maxArgs: 2},
	"dir_exists":     {name: "dir_exists", minArgs: 1, maxArgs: 1},
	"copy_path":      {name: "copy_path", minArgs: 2, maxArgs: 2},
	"move_path":      {name: "move_path", minArgs: 2, maxArgs: 2},
	"path_name":      {name: "path_name", minArgs: 1, maxArgs: 1},
	"path_folder":    {name: "path_folder", minArgs: 1, maxArgs: 1},
	"path_extension": {name: "path_extension", minArgs: 1, maxArgs: 1},

	// More decimal math, text, and number helpers (v14.0).
	"asinh":        {name: "asinh", minArgs: 1, maxArgs: 1},
	"acosh":        {name: "acosh", minArgs: 1, maxArgs: 1},
	"atanh":        {name: "atanh", minArgs: 1, maxArgs: 1},
	"dist":         {name: "dist", minArgs: 2, maxArgs: 2},
	"logn":         {name: "logn", minArgs: 2, maxArgs: 2},
	"parse_long":   {name: "parse_long", minArgs: 1, maxArgs: 1},
	"replace_once": {name: "replace_once", minArgs: 3, maxArgs: 3},
	"cap_first":    {name: "cap_first", minArgs: 1, maxArgs: 1},

	"upper":       {name: "upper", minArgs: 1, maxArgs: 1},
	"lower":       {name: "lower", minArgs: 1, maxArgs: 1},
	"trim":        {name: "trim", minArgs: 1, maxArgs: 1},
	"trim_start":  {name: "trim_start", minArgs: 1, maxArgs: 1},
	"trim_end":    {name: "trim_end", minArgs: 1, maxArgs: 1},
	"reverse":     {name: "reverse", minArgs: 1, maxArgs: 1},
	"repeat":      {name: "repeat", minArgs: 2, maxArgs: 2},
	"contains":    {name: "contains", minArgs: 2, maxArgs: 2},
	"starts_with": {name: "starts_with", minArgs: 2, maxArgs: 2},
	"ends_with":   {name: "ends_with", minArgs: 2, maxArgs: 2},
	"index_of":    {name: "index_of", minArgs: 2, maxArgs: 2},
	"len":         {name: "len", minArgs: 1, maxArgs: 1},
	"str":         {name: "str", minArgs: 1, maxArgs: 1},

	// Text helpers for libraries (v3.0).
	"char_at":     {name: "char_at", minArgs: 2, maxArgs: 2},
	"substr":      {name: "substr", minArgs: 3, maxArgs: 3},
	"ord":         {name: "ord", minArgs: 1, maxArgs: 1},
	"chr":         {name: "chr", minArgs: 1, maxArgs: 1},
	"parse_int":   {name: "parse_int", minArgs: 1, maxArgs: 1},
	"parse_float": {name: "parse_float", minArgs: 1, maxArgs: 1},

	"read_line": {name: "read_line", minArgs: 0, maxArgs: 0},
	"read_int":  {name: "read_int", minArgs: 0, maxArgs: 0},
	"read_f64":  {name: "read_f64", minArgs: 0, maxArgs: 0},

	// Stop the program with an exit code (v7.0).
	"exit": {name: "exit", minArgs: 1, maxArgs: 1},

	// Files, command-line arguments, environment, HTTP, and windows (v8.0).
	"arg_count":   {name: "arg_count", minArgs: 0, maxArgs: 0},
	"arg_at":      {name: "arg_at", minArgs: 1, maxArgs: 1},
	"read_file":   {name: "read_file", minArgs: 1, maxArgs: 1},
	"write_file":  {name: "write_file", minArgs: 2, maxArgs: 2},
	"append_file": {name: "append_file", minArgs: 2, maxArgs: 2},
	"file_exists": {name: "file_exists", minArgs: 1, maxArgs: 1},
	"remove_file": {name: "remove_file", minArgs: 1, maxArgs: 1},
	"make_dir":    {name: "make_dir", minArgs: 1, maxArgs: 1},
	"env":         {name: "env", minArgs: 1, maxArgs: 1},

	"http_get":    {name: "http_get", minArgs: 1, maxArgs: 1},
	"http_post":   {name: "http_post", minArgs: 3, maxArgs: 3},
	"http_status": {name: "http_status", minArgs: 0, maxArgs: 0},
	"http_error":  {name: "http_error", minArgs: 0, maxArgs: 0},

	"gui_open":     {name: "gui_open", minArgs: 3, maxArgs: 3},
	"gui_label":    {name: "gui_label", minArgs: 3, maxArgs: 3},
	"gui_button":   {name: "gui_button", minArgs: 5, maxArgs: 5},
	"gui_entry":    {name: "gui_entry", minArgs: 4, maxArgs: 4},
	"gui_set_text": {name: "gui_set_text", minArgs: 2, maxArgs: 2},
	"gui_text":     {name: "gui_text", minArgs: 1, maxArgs: 1},
	"gui_wait":     {name: "gui_wait", minArgs: 0, maxArgs: 0},
	"gui_close":    {name: "gui_close", minArgs: 0, maxArgs: 0},

	// Time, random numbers, more text, arrays, folders, and URLs (v9.0).
	"time_now":    {name: "time_now", minArgs: 0, maxArgs: 0},
	"time_ms":     {name: "time_ms", minArgs: 0, maxArgs: 0},
	"sleep_ms":    {name: "sleep_ms", minArgs: 1, maxArgs: 1},
	"random":      {name: "random", minArgs: 0, maxArgs: 0},
	"random_seed": {name: "random_seed", minArgs: 1, maxArgs: 1},
	"random_int":  {name: "random_int", minArgs: 2, maxArgs: 2},

	"replace":     {name: "replace", minArgs: 3, maxArgs: 3},
	"count":       {name: "count", minArgs: 2, maxArgs: 2},
	"split_get":   {name: "split_get", minArgs: 3, maxArgs: 3},
	"split_count": {name: "split_count", minArgs: 2, maxArgs: 2},
	"pad_start":   {name: "pad_start", minArgs: 3, maxArgs: 3},
	"pad_end":     {name: "pad_end", minArgs: 3, maxArgs: 3},
	"join_text":   {name: "join_text", minArgs: 2, maxArgs: 2},
	"sum":         {name: "sum", minArgs: 1, maxArgs: 1},
	"sort":        {name: "sort", minArgs: 1, maxArgs: 1},

	"read_dir":    {name: "read_dir", minArgs: 1, maxArgs: 1},
	"file_size":   {name: "file_size", minArgs: 1, maxArgs: 1},
	"current_dir": {name: "current_dir", minArgs: 0, maxArgs: 0},
	"path_join":   {name: "path_join", minArgs: 2, maxArgs: 2},
	"remove_dir":  {name: "remove_dir", minArgs: 1, maxArgs: 1},

	"url_escape":   {name: "url_escape", minArgs: 1, maxArgs: 1},
	"url_unescape": {name: "url_unescape", minArgs: 1, maxArgs: 1},
}

// capBuiltin describes a v8.0 built-in with fixed argument types (only `str`
// and `i32` in the current set). The normal checker reports every bad type.
type capBuiltin struct {
	args  []ast.TypeKind
	ret   ast.Type
	usage string
}

var capBuiltins = map[string]capBuiltin{
	"arg_count":   {ret: ast.I32Type, usage: "arg_count()"},
	"arg_at":      {args: []ast.TypeKind{ast.TypeI32}, ret: ast.StrType, usage: "arg_at(0)"},
	"read_file":   {args: []ast.TypeKind{ast.TypeStr}, ret: ast.StrType, usage: "read_file(path)"},
	"write_file":  {args: []ast.TypeKind{ast.TypeStr, ast.TypeStr}, ret: ast.BoolType, usage: "write_file(path, text)"},
	"append_file": {args: []ast.TypeKind{ast.TypeStr, ast.TypeStr}, ret: ast.BoolType, usage: "append_file(path, text)"},
	"file_exists": {args: []ast.TypeKind{ast.TypeStr}, ret: ast.BoolType, usage: "file_exists(path)"},
	"remove_file": {args: []ast.TypeKind{ast.TypeStr}, ret: ast.BoolType, usage: "remove_file(path)"},
	"make_dir":    {args: []ast.TypeKind{ast.TypeStr}, ret: ast.BoolType, usage: "make_dir(path)"},
	"env":         {args: []ast.TypeKind{ast.TypeStr}, ret: ast.StrType, usage: `env("NAME")`},

	"http_get":    {args: []ast.TypeKind{ast.TypeStr}, ret: ast.StrType, usage: `http_get("https://example.com")`},
	"http_post":   {args: []ast.TypeKind{ast.TypeStr, ast.TypeStr, ast.TypeStr}, ret: ast.StrType, usage: `http_post(url, body, "application/json")`},
	"http_status": {ret: ast.I32Type, usage: "http_status()"},
	"http_error":  {ret: ast.StrType, usage: "http_error()"},

	"gui_open":     {args: []ast.TypeKind{ast.TypeStr, ast.TypeI32, ast.TypeI32}, ret: ast.BoolType, usage: `gui_open("Title", 400, 300)`},
	"gui_label":    {args: []ast.TypeKind{ast.TypeI32, ast.TypeI32, ast.TypeStr}, ret: ast.I32Type, usage: `gui_label(20, 20, "Text")`},
	"gui_button":   {args: []ast.TypeKind{ast.TypeI32, ast.TypeI32, ast.TypeI32, ast.TypeI32, ast.TypeStr}, ret: ast.I32Type, usage: `gui_button(20, 60, 100, 30, "OK")`},
	"gui_entry":    {args: []ast.TypeKind{ast.TypeI32, ast.TypeI32, ast.TypeI32, ast.TypeStr}, ret: ast.I32Type, usage: `gui_entry(20, 60, 200, "")`},
	"gui_set_text": {args: []ast.TypeKind{ast.TypeI32, ast.TypeStr}, ret: ast.BoolType, usage: `gui_set_text(widget, "New text")`},
	"gui_text":     {args: []ast.TypeKind{ast.TypeI32}, ret: ast.StrType, usage: "gui_text(widget)"},
	"gui_wait":     {ret: ast.I32Type, usage: "gui_wait()"},
	"gui_close":    {ret: ast.VoidType, usage: "gui_close()"},

	"time_now":    {ret: ast.I64Type, usage: "time_now()"},
	"time_ms":     {ret: ast.I64Type, usage: "time_ms()"},
	"sleep_ms":    {args: []ast.TypeKind{ast.TypeI32}, ret: ast.VoidType, usage: "sleep_ms(100)"},
	"random":      {ret: ast.I32Type, usage: "random()"},
	"random_seed": {args: []ast.TypeKind{ast.TypeI32}, ret: ast.VoidType, usage: "random_seed(42)"},
	"random_int":  {args: []ast.TypeKind{ast.TypeI32, ast.TypeI32}, ret: ast.I32Type, usage: "random_int(1, 6)"},

	"replace":     {args: []ast.TypeKind{ast.TypeStr, ast.TypeStr, ast.TypeStr}, ret: ast.StrType, usage: `replace(text, "a", "b")`},
	"count":       {args: []ast.TypeKind{ast.TypeStr, ast.TypeStr}, ret: ast.I32Type, usage: `count(text, "x")`},
	"split_get":   {args: []ast.TypeKind{ast.TypeStr, ast.TypeStr, ast.TypeI32}, ret: ast.StrType, usage: `split_get(text, ",", 0)`},
	"split_count": {args: []ast.TypeKind{ast.TypeStr, ast.TypeStr}, ret: ast.I32Type, usage: `split_count(text, ",")`},
	"pad_start":   {args: []ast.TypeKind{ast.TypeStr, ast.TypeI32, ast.TypeStr}, ret: ast.StrType, usage: `pad_start("7", 3, "0")`},
	"pad_end":     {args: []ast.TypeKind{ast.TypeStr, ast.TypeI32, ast.TypeStr}, ret: ast.StrType, usage: `pad_end("7", 3, "0")`},

	"read_dir":    {args: []ast.TypeKind{ast.TypeStr}, ret: ast.StrType, usage: "read_dir(path)"},
	"file_size":   {args: []ast.TypeKind{ast.TypeStr}, ret: ast.I64Type, usage: "file_size(path)"},
	"current_dir": {ret: ast.StrType, usage: "current_dir()"},
	"path_join":   {args: []ast.TypeKind{ast.TypeStr, ast.TypeStr}, ret: ast.StrType, usage: `path_join(folder, "name.txt")`},
	"remove_dir":  {args: []ast.TypeKind{ast.TypeStr}, ret: ast.BoolType, usage: "remove_dir(path)"},

	"url_escape":   {args: []ast.TypeKind{ast.TypeStr}, ret: ast.StrType, usage: `url_escape("a b")`},
	"url_unescape": {args: []ast.TypeKind{ast.TypeStr}, ret: ast.StrType, usage: `url_unescape("a%20b")`},

	// Path and file helpers (v13.0).
	"dir_exists":     {args: []ast.TypeKind{ast.TypeStr}, ret: ast.BoolType, usage: "dir_exists(path)"},
	"copy_path":      {args: []ast.TypeKind{ast.TypeStr, ast.TypeStr}, ret: ast.BoolType, usage: "copy_path(src, dst)"},
	"move_path":      {args: []ast.TypeKind{ast.TypeStr, ast.TypeStr}, ret: ast.BoolType, usage: "move_path(src, dst)"},
	"path_name":      {args: []ast.TypeKind{ast.TypeStr}, ret: ast.StrType, usage: "path_name(path)"},
	"path_folder":    {args: []ast.TypeKind{ast.TypeStr}, ret: ast.StrType, usage: "path_folder(path)"},
	"path_extension": {args: []ast.TypeKind{ast.TypeStr}, ret: ast.StrType, usage: "path_extension(path)"},

	// Text and number helpers (v14.0).
	"parse_long":   {args: []ast.TypeKind{ast.TypeStr}, ret: ast.I64Type, usage: `parse_long("42")`},
	"replace_once": {args: []ast.TypeKind{ast.TypeStr, ast.TypeStr, ast.TypeStr}, ret: ast.StrType, usage: `replace_once(text, "a", "b")`},
	"cap_first":    {args: []ast.TypeKind{ast.TypeStr}, ret: ast.StrType, usage: `cap_first("text")`},
}

// IsBuiltin reports whether name is a built-in function. Library modules may
// not export a function with a built-in name.
func IsBuiltin(name string) bool {
	_, ok := builtins[name]
	return ok
}

// BuiltinNames returns every built-in function name (unsorted). The tooling
// and consistency tests use it to check that all compiler layers cover the
// same set of names.
func BuiltinNames() []string {
	names := make([]string, 0, len(builtins))
	for name := range builtins {
		names = append(names, name)
	}
	return names
}

// fnLabel is the name of a function in error messages. Library functions
// carry a qualified display name such as `math.gcd`.
func fnLabel(fn *ast.FnDecl) string {
	if fn.Display != "" {
		return fn.Display
	}
	return fn.Name
}

// fnLabelLen is the length of the function name in the source line.
func fnLabelLen(fn *ast.FnDecl) int {
	if i := strings.LastIndex(fn.Display, "."); i >= 0 {
		return len([]rune(fn.Display[i+1:]))
	}
	return len([]rune(fn.Name))
}

// Checker walks a Program and records errors in errs.
type Checker struct {
	errs       *diag.List
	structs    map[string]*structInfo
	badStructs map[string]bool // struct names with a duplicate declaration
	structList []*structInfo
	funcs      map[string]*ast.FnDecl
	inferred   map[*ast.FnDecl]bool // functions that went through type inference
	scope      *scope
	inFn       *ast.FnDecl
	loopDepth  int
}

// Check runs all semantic checks on prog.
func Check(errs *diag.List, prog *ast.Program) {
	c := &Checker{
		errs:       errs,
		structs:    map[string]*structInfo{},
		badStructs: map[string]bool{},
		funcs:      map[string]*ast.FnDecl{},
		inferred:   map[*ast.FnDecl]bool{},
	}
	c.collectStructs(prog)
	c.resolveStructFields()
	c.checkStructCycles()
	c.collectFuncs(prog)
	// Python-style functions may leave out parameter types and return types.
	// Work them out from the calls and the return values before the real check.
	c.inferFuncTypes(prog)
	for _, fn := range prog.Funcs {
		c.checkFn(fn)
	}
	c.inFn = nil
	c.loopDepth = 0
	c.push()
	for _, st := range prog.Stmts {
		c.checkStmt(st)
	}
	c.pop()
}

func (c *Checker) errAt(pos diag.Pos, length int, code, msg, help string) {
	c.errs.Add(diag.Diag{Code: code, Pos: pos, Len: length, Msg: msg, Help: help})
}

func (c *Checker) push() {
	c.scope = &scope{parent: c.scope, vars: map[string]varInfo{}}
}

func (c *Checker) pop() {
	c.scope = c.scope.parent
}

// declare adds a variable to the current scope. It returns false when the
// name already exists in the same scope.
func (c *Checker) declare(v varInfo) bool {
	if _, exists := c.scope.vars[v.name]; exists {
		return false
	}
	c.scope.vars[v.name] = v
	return true
}

func (c *Checker) lookup(name string) (varInfo, bool) {
	for s := c.scope; s != nil; s = s.parent {
		if v, ok := s.vars[name]; ok {
			return v, true
		}
	}
	return varInfo{}, false
}

// ---- structs ----

func (c *Checker) collectStructs(prog *ast.Program) {
	for _, sd := range prog.Structs {
		if prev, ok := c.structs[sd.Name]; ok {
			help := fmt.Sprintf("the first `%s` is on line %d", sd.Name, prev.decl.NamePos.Line)
			if prev.decl.NamePos.File != sd.NamePos.File && prev.decl.NamePos.File != "" {
				help = fmt.Sprintf("the first `%s` is in %s on line %d; rename one of the structs", sd.Name, filepath.Base(prev.decl.NamePos.File), prev.decl.NamePos.Line)
			}
			c.errAt(sd.NamePos, len([]rune(sd.Name)), "E0404",
				fmt.Sprintf("struct `%s` is already defined", sd.Name), help)
			c.badStructs[sd.Name] = true
			continue
		}
		if _, ok := builtins[sd.Name]; ok {
			c.errAt(sd.NamePos, len([]rune(sd.Name)), "E0404",
				fmt.Sprintf("`%s` is a built-in name; pick another struct name", sd.Name), "")
			continue
		}
		si := &structInfo{decl: sd, fields: map[string]ast.Type{}}
		c.structs[sd.Name] = si
		c.structList = append(c.structList, si)
	}
}

func (c *Checker) resolveStructFields() {
	for _, si := range c.structList {
		sd := si.decl
		if len(sd.Fields) == 0 {
			c.errAt(sd.NamePos, len([]rune(sd.Name)), "E0412",
				fmt.Sprintf("struct `%s` needs at least one field", sd.Name),
				"add fields like `struct Point { x: i32, y: i32 }`")
			continue
		}
		for _, f := range sd.Fields {
			ft, ok := c.resolveType(f.Type, f.TypePos, 0)
			if ok && ft.Kind == ast.TypeArray {
				c.errAt(f.TypePos, 1, "E0413",
					fmt.Sprintf("field `%s` of struct `%s` cannot be an array yet", f.Name, sd.Name),
					"use separate variables, or one struct per item")
				ok = false
			}
			if _, dup := si.fields[f.Name]; dup {
				c.errAt(f.NamePos, len([]rune(f.Name)), "E0407",
					fmt.Sprintf("field `%s` is already defined in struct `%s`", f.Name, sd.Name),
					"give each field a different name")
				continue
			}
			if !ok {
				ft = ast.InvalidType
			}
			si.fields[f.Name] = ft
			si.order = append(si.order, f.Name)
		}
	}
}

func (c *Checker) checkStructCycles() {
	for _, start := range c.structList {
		state := map[string]int{}
		var visit func(name string) bool
		visit = func(name string) bool {
			switch state[name] {
			case 1:
				return true
			case 2:
				return false
			}
			state[name] = 1
			si := c.structs[name]
			if si == nil {
				state[name] = 2
				return false
			}
			for _, fname := range si.order {
				ft := si.fields[fname]
				if ft.Kind == ast.TypeStruct && visit(ft.Name) {
					return true
				}
			}
			state[name] = 2
			return false
		}
		if visit(start.decl.Name) {
			c.errAt(start.decl.NamePos, len([]rune(start.decl.Name)), "E0405",
				fmt.Sprintf("struct `%s` cannot contain itself, directly or through another struct", start.decl.Name),
				"remove the field that points back to a struct that already contains it")
			return
		}
	}
}

// resolveType checks that a type exists. length is the array length from a
// value (0 means the annotation has no length: `[i32]`).
func (c *Checker) resolveType(t ast.Type, pos diag.Pos, length int) (ast.Type, bool) {
	switch t.Kind {
	case ast.TypeI32, ast.TypeI64, ast.TypeF64, ast.TypeBool, ast.TypeStr:
		return t, true
	case ast.TypeArray:
		if t.Elem == nil || t.Elem.Kind == ast.TypeArray {
			c.errAt(pos, 1, "E0206", "nested arrays are not supported yet",
				"use a one-dimensional array like `[i32]`")
			return ast.InvalidType, false
		}
		elem, ok := c.resolveType(*t.Elem, pos, 0)
		if !ok {
			return ast.InvalidType, false
		}
		// An inferred array type carries its length; an annotation has 0 here
		// and takes the length from the value.
		n := length
		if t.Len > 0 {
			n = t.Len
		}
		return ast.ArrayOf(elem, n), true
	case ast.TypeStruct:
		if _, ok := c.structs[t.Name]; !ok {
			c.errAt(pos, len([]rune(t.Name)), "E0206",
				fmt.Sprintf("unknown type `%s`", t.Name),
				fmt.Sprintf("declare it with `struct %s { ... }`, or check the spelling", t.Name))
			return ast.InvalidType, false
		}
		return ast.NamedType(t.Name), true
	}
	return ast.InvalidType, false
}

// ---- functions ----

func (c *Checker) collectFuncs(prog *ast.Program) {
	for _, fn := range prog.Funcs {
		if prev, ok := c.funcs[fn.Name]; ok {
			c.errAt(fn.NamePos, len([]rune(fn.Name)), "E0401",
				fmt.Sprintf("function `%s` is already defined", fn.Name),
				fmt.Sprintf("the first `%s` is on line %d", fn.Name, prev.NamePos.Line))
			continue
		}
		if _, ok := builtins[fn.Name]; ok {
			c.errAt(fn.NamePos, len([]rune(fn.Name)), "E0401",
				fmt.Sprintf("`%s` is a built-in function; pick another name", fn.Name), "")
			continue
		}
		if _, ok := c.structs[fn.Name]; ok {
			c.errAt(fn.NamePos, len([]rune(fn.Name)), "E0401",
				fmt.Sprintf("`%s` is already the name of a struct; pick another name", fn.Name), "")
			continue
		}
		c.funcs[fn.Name] = fn
	}
}

func (c *Checker) checkFn(fn *ast.FnDecl) {
	// Resolve the signature first, so calls inside the body see real types.
	sig := make([]ast.Type, len(fn.Params))
	unresolved := 0
	for i := range fn.Params {
		p := &fn.Params[i]
		if p.Type.Kind == ast.TypeInvalid {
			// No type note, and no call gave a clear type. Skip the error for
			// functions that inference skipped (duplicate or bad name: the
			// cause was reported already).
			if c.inferred[fn] {
				c.errAt(p.NamePos, len([]rune(p.Name)), "E0357",
					fmt.Sprintf("cannot tell the type of parameter `%s` of `%s`", p.Name, fnLabel(fn)),
					fmt.Sprintf("call `%s` with a value in your code, or write `%s: i32`", fnLabel(fn), p.Name))
			}
			p.Type = ast.InvalidType
			sig[i] = ast.InvalidType
			unresolved++
			continue
		}
		pt, ok := c.resolveType(p.Type, p.TypePos, 0)
		if ok && pt.Kind == ast.TypeArray {
			c.errAt(p.TypePos, 1, "E0414",
				fmt.Sprintf("parameter `%s` cannot be an array yet", p.Name),
				"arrays cannot be passed to functions yet; pass the items one by one")
			ok = false
		}
		if !ok {
			pt = ast.InvalidType
		}
		p.Type = pt
		sig[i] = pt
	}
	if fn.RetType.Kind != ast.TypeInvalid && fn.RetType.Kind != ast.TypeVoid {
		rt, ok := c.resolveType(fn.RetType, fn.RetPos, 0)
		if ok && rt.Kind == ast.TypeArray {
			c.errAt(fn.RetPos, 1, "E0414",
				fmt.Sprintf("function `%s` cannot return an array yet", fnLabel(fn)),
				"store the items in a variable, or use a struct")
			ok = false
		}
		if !ok {
			rt = ast.InvalidType
		}
		fn.RetType = rt
	}

	c.inFn = fn
	c.loopDepth = 0
	c.push()
	for i, prm := range fn.Params {
		if !c.declare(varInfo{typ: sig[i], kind: "param", name: prm.Name}) {
			c.errAt(prm.NamePos, len([]rune(prm.Name)), "E0402",
				fmt.Sprintf("parameter `%s` is already declared", prm.Name),
				"give each parameter a different name")
		}
	}
	errsBeforeBody := c.errs.Len()
	c.checkStmts(fn.Body.Stmts)
	if fn.RetType.Kind != ast.TypeVoid && fn.RetType.Kind != ast.TypeInvalid && !alwaysReturns(fn.Body) {
		c.errAt(fn.NamePos, fnLabelLen(fn), "E0410",
			fmt.Sprintf("missing return: function `%s` returns `%s` but can reach the end without returning", fnLabel(fn), fn.RetType),
			fmt.Sprintf("add `return <value>` at the end of `%s`", fnLabel(fn)))
	}
	// A function whose return values had no clear type. Do not repeat it when a
	// parameter is unresolved or the body already has errors: those explain it.
	if fn.InferRet && fn.RetType.Kind == ast.TypeInvalid && c.inferred[fn] &&
		unresolved == 0 && c.errs.Len() == errsBeforeBody {
		c.errAt(fn.NamePos, fnLabelLen(fn), "E0358",
			fmt.Sprintf("cannot tell the return type of `%s`", fnLabel(fn)),
			fmt.Sprintf("add a return type: `fn %s(...) -> i32:`, or return values of a clear type", fnLabel(fn)))
	}
	c.pop()
	c.inFn = nil
	c.loopDepth = 0
}

// ---- statements ----

func (c *Checker) checkStmts(stmts []ast.Stmt) {
	for _, st := range stmts {
		c.checkStmt(st)
	}
}

func (c *Checker) checkStmt(st ast.Stmt) {
	switch s := st.(type) {
	case *ast.DeclStmt:
		c.checkDecl(s)
	case *ast.AssignStmt:
		c.checkAssign(s)
	case *ast.IfStmt:
		c.checkIf(s)
	case *ast.WhileStmt:
		c.checkCond(s.Cond, "while")
		c.push()
		c.loopDepth++
		c.checkStmts(s.Body.Stmts)
		c.loopDepth--
		c.pop()
	case *ast.ForRangeStmt:
		c.checkForRange(s)
	case *ast.ForEachStmt:
		c.checkForEach(s)
	case *ast.SwitchStmt:
		c.checkSwitch(s)
	case *ast.BreakStmt:
		if c.loopDepth == 0 {
			c.errAt(s.Pos, len("break"), "E0335",
				"`break` can only be used inside a `while` or `for` loop",
				"remove it, or put it inside a loop")
		}
	case *ast.ContinueStmt:
		if c.loopDepth == 0 {
			c.errAt(s.Pos, len("continue"), "E0336",
				"`continue` can only be used inside a `while` or `for` loop",
				"remove it, or put it inside a loop")
		}
	case *ast.ReturnStmt:
		c.checkReturn(s)
	case *ast.PrintStmt:
		c.checkPrint(s)
	case *ast.BlockStmt:
		c.push()
		c.checkStmts(s.Stmts)
		c.pop()
	case *ast.ExprStmt:
		c.checkExpr(s.X)
	}
}

// checkValue checks an expression that must produce a value. A `void` call is
// an error in every place that needs a value.
func (c *Checker) checkValue(e ast.Expr) (ast.Type, bool) {
	t, ok := c.checkExpr(e)
	if !ok {
		return ast.InvalidType, false
	}
	if t.Kind == ast.TypeVoid {
		c.errAt(ast.PosOf(e), 1, "E0341",
			"this expression has no value (it is `void`)",
			"a function without `-> type` does not return a value; call it as its own statement")
		return ast.InvalidType, false
	}
	return t, true
}

// isIntLitLike reports an integer literal, also with a unary minus in front
// (`-5`). These literals adapt to `i64` like plain literals.
func isIntLitLike(e ast.Expr) bool {
	if _, ok := e.(*ast.IntLitExpr); ok {
		return true
	}
	if u, ok := e.(*ast.UnaryExpr); ok && u.Op == "-" {
		_, ok = u.X.(*ast.IntLitExpr)
		return ok
	}
	return false
}

// intLitValue gives the number of an integer literal, also with a unary minus.
func intLitValue(e ast.Expr) int64 {
	if lit, ok := e.(*ast.IntLitExpr); ok {
		return lit.Value
	}
	if u, ok := e.(*ast.UnaryExpr); ok {
		if lit, ok := u.X.(*ast.IntLitExpr); ok {
			return lit.Value
		}
	}
	return 0
}

// checkValueExpect is checkValue with one extra rule: an integer literal
// adapts to an expected `i64` type. So `big: i64 = 5`, `big += 1000`, and
// `big - -1` work without a cast when `big` is an `i64`.
func (c *Checker) checkValueExpect(e ast.Expr, want ast.Type) (ast.Type, bool) {
	if isIntLitLike(e) && want.Kind == ast.TypeI64 {
		return ast.I64Type, true
	}
	return c.checkValue(e)
}

func (c *Checker) checkDecl(s *ast.DeclStmt) {
	hasType := s.Type.Kind != ast.TypeInvalid
	declared := ast.InvalidType
	declaredOK := false
	if hasType {
		declared, declaredOK = c.resolveType(s.Type, s.TypePos, 0)
	}
	vt, vok := c.checkValue(s.Value)
	if hasType && declaredOK && declared.Kind != ast.TypeArray {
		vt, vok = c.checkValueExpect(s.Value, declared)
	}
	final := declared
	if !hasType {
		final = vt
		if !vok {
			final = ast.InvalidType
		}
	} else if declaredOK && vok {
		switch {
		case declared.Kind == ast.TypeArray:
			if vt.Kind != ast.TypeArray {
				c.typeMismatch(s, declared, vt)
			} else if !vt.Elem.Equal(*declared.Elem) {
				c.typeMismatch(s, declared, vt)
			} else {
				final = vt // take the length from the value
			}
		case !vt.Equal(declared):
			c.typeMismatch(s, declared, vt)
		}
	} else if !hasType && vok && vt.Kind == ast.TypeArray {
		if _, isLit := s.Value.(*ast.ArrayLitExpr); !isLit {
			c.errAt(s.Value.ExprPos(), 1, "E0306",
				fmt.Sprintf("cannot create `%s` by copying an array", s.Name),
				"write the items out, like `[a[0], a[1]]`")
			final = ast.InvalidType
		}
	}
	kind := "local"
	if s.Const {
		kind = "const"
	}
	if !c.declare(varInfo{typ: final, constant: s.Const, kind: kind, name: s.Name}) {
		help := fmt.Sprintf("use `%s = ...` to change it, or pick a new name", s.Name)
		if s.Const {
			help = "pick a new name for the constant"
		}
		c.errAt(s.NamePos, len([]rune(s.Name)), "E0403",
			fmt.Sprintf("`%s` is already declared in this scope", s.Name), help)
	}
}

func (c *Checker) typeMismatch(s *ast.DeclStmt, declared, got ast.Type) {
	c.errAt(s.Value.ExprPos(), 1, "E0302",
		fmt.Sprintf("cannot give `%s` a value of type `%s`; `%s` has type `%s`", s.Name, got, s.Name, declared),
		valueHint(got, declared))
}

func (c *Checker) checkAssign(s *ast.AssignStmt) {
	// Python-style declaration: `x = value` with a new name creates the variable.
	if id, ok := s.Target.(*ast.IdentExpr); ok && s.Op == "=" {
		if _, found := c.lookup(id.Name); !found {
			vt, vok := c.checkValue(s.Value)
			typ := vt
			if !vok {
				typ = ast.InvalidType
			}
			if vok && vt.Kind == ast.TypeArray {
				if _, isLit := s.Value.(*ast.ArrayLitExpr); !isLit {
					c.errAt(s.Value.ExprPos(), 1, "E0306",
						fmt.Sprintf("cannot create `%s` by copying an array", id.Name),
						fmt.Sprintf("write the items out, like `%s = [a[0], a[1]]`", id.Name))
					typ = ast.InvalidType
				}
			}
			c.declare(varInfo{typ: typ, kind: "local", name: id.Name})
			return
		}
	}
	lt, lok := c.checkLValue(s.Target)
	vt, vok := c.checkValueExpect(s.Value, lt)
	if !lok || !vok {
		return
	}
	name := exprName(s.Target)
	if s.Op == "=" {
		if lt.Kind == ast.TypeArray {
			c.errAt(s.OpPos, 1, "E0306",
				fmt.Sprintf("cannot assign a whole array to `%s`", name),
				"change the items one by one, like `a[0] = 5`")
			return
		}
		if !lt.Equal(vt) {
			c.errAt(s.Value.ExprPos(), 1, "E0303",
				fmt.Sprintf("cannot store a value of type `%s` in `%s`, which has type `%s`", vt, name, lt),
				valueHint(vt, lt))
		}
		return
	}
	binOp := strings.TrimSuffix(s.Op, "=")
	rt, ok := c.checkBinaryTypes(s.OpPos, binOp, lt, vt)
	if !ok {
		return
	}
	if !rt.Equal(lt) {
		c.errAt(s.Value.ExprPos(), 1, "E0303",
			fmt.Sprintf("cannot store a value of type `%s` in `%s`, which has type `%s`", rt, name, lt),
			valueHint(rt, lt))
	}
}

// exprName gives a short readable name for an assignment target.
func exprName(e ast.Expr) string {
	switch x := e.(type) {
	case *ast.IdentExpr:
		return x.Name
	case *ast.FieldExpr:
		return exprName(x.X) + "." + x.Field
	case *ast.IndexExpr:
		return exprName(x.X) + "[...]"
	}
	return "value"
}

// checkLValue checks an assignment target and reports errors for constants,
// loop variables, and things that cannot be assigned.
func (c *Checker) checkLValue(e ast.Expr) (ast.Type, bool) {
	switch x := e.(type) {
	case *ast.IdentExpr:
		v, found := c.lookup(x.Name)
		if !found {
			c.errAt(x.Pos, len(x.Name), "E0300",
				fmt.Sprintf("undefined name `%s`", x.Name),
				fmt.Sprintf("create it first with `%s = ...`", x.Name))
			return ast.InvalidType, false
		}
		if v.constant {
			c.errAt(x.Pos, len(x.Name), "E0301",
				fmt.Sprintf("cannot assign to `%s`: it is a constant", x.Name),
				"constants cannot change; use a new variable name, or declare it without `const`")
			return ast.InvalidType, false
		}
		if v.kind == "for" || v.kind == "for-each" {
			c.errAt(x.Pos, len(x.Name), "E0301",
				fmt.Sprintf("cannot assign to `%s`: it is the loop variable in `for`", x.Name),
				"use a separate variable for the value you change")
			return v.typ, false
		}
		return v.typ, true
	case *ast.FieldExpr:
		bt, ok := c.checkLValue(x.X)
		if !ok {
			return ast.InvalidType, false
		}
		if x.Field == "len" && bt.Kind != ast.TypeStruct {
			c.errAt(x.FieldPos, len(x.Field), "E0307",
				"`.len` cannot be assigned: it is computed from the value",
				"change the items instead, or use your own variable")
			return ast.InvalidType, false
		}
		return c.fieldType(bt, x)
	case *ast.IndexExpr:
		bt, ok := c.checkLValue(x.X)
		if !ok {
			return ast.InvalidType, false
		}
		if bt.Kind == ast.TypeStr {
			c.checkValue(x.Index)
			c.errAt(x.Pos, 1, "E0306",
				"cannot assign to a character of `str`: text cannot change",
				"make a new text value with `+`, `replace`, or `replace_once`")
			return ast.InvalidType, false
		}
		return c.indexType(bt, x)
	default:
		c.errAt(ast.PosOf(e), 1, "E0304",
			"cannot assign to this expression",
			"only a variable, a field like `p.x`, or an item like `a[0]` can be assigned")
		c.checkExpr(e)
		return ast.InvalidType, false
	}
}

// fieldType returns the type of `x.field`, reporting a clear error when the
// base has no such field.
func (c *Checker) fieldType(bt ast.Type, x *ast.FieldExpr) (ast.Type, bool) {
	switch bt.Kind {
	case ast.TypeStruct:
		si, ok := c.structs[bt.Name]
		if !ok {
			return ast.InvalidType, false
		}
		ft, exists := si.fields[x.Field]
		if !exists {
			c.errAt(x.FieldPos, len(x.Field), "E0327",
				fmt.Sprintf("struct `%s` has no field `%s`", bt.Name, x.Field), si.describeFields())
			return ast.InvalidType, false
		}
		return ft, true
	case ast.TypeArray:
		if x.Field == "len" {
			return ast.I32Type, true
		}
		c.errAt(x.FieldPos, len(x.Field), "E0327",
			fmt.Sprintf("an array has no field `%s`", x.Field),
			"use `.len` for the number of items")
		return ast.InvalidType, false
	case ast.TypeStr:
		if x.Field == "len" {
			return ast.I32Type, true
		}
		c.errAt(x.FieldPos, len(x.Field), "E0327",
			fmt.Sprintf("`str` has no field `%s`", x.Field),
			"use `.len` for the number of characters")
		return ast.InvalidType, false
	case ast.TypeInvalid:
		return ast.InvalidType, false
	}
	c.errAt(x.FieldPos, len(x.Field), "E0327",
		fmt.Sprintf("cannot get field `%s` from a value of type `%s`", x.Field, bt),
		"only structs have fields; arrays and `str` have `.len`")
	return ast.InvalidType, false
}

func (c *Checker) indexType(bt ast.Type, x *ast.IndexExpr) (ast.Type, bool) {
	it, iok := c.checkValue(x.Index)
	idxOK := iok
	if iok && it.Kind != ast.TypeI32 {
		c.errAt(x.Index.ExprPos(), 1, "E0326",
			fmt.Sprintf("an index must be `i32`, found `%s`", it),
			"use an `i32` value, like `0` or a counter variable")
		idxOK = false
	}
	if bt.Kind == ast.TypeStr {
		return ast.StrType, idxOK
	}
	if bt.Kind != ast.TypeArray {
		if bt.Kind != ast.TypeInvalid {
			c.errAt(x.Pos, 1, "E0325",
				fmt.Sprintf("cannot index a value of type `%s`", bt),
				"only arrays and `str` can be indexed, like `items[0]` or `text[0]`")
		}
		return ast.InvalidType, false
	}
	if bt.Elem == nil {
		return ast.InvalidType, idxOK
	}
	return *bt.Elem, idxOK
}

func (c *Checker) checkIf(s *ast.IfStmt) {
	c.checkCond(s.Cond, "if")
	c.push()
	c.checkStmts(s.Then.Stmts)
	c.pop()
	switch e := s.Else.(type) {
	case *ast.BlockStmt:
		c.push()
		c.checkStmts(e.Stmts)
		c.pop()
	case *ast.IfStmt:
		c.checkIf(e)
	}
}

func (c *Checker) checkCond(cond ast.Expr, kw string) {
	t, ok := c.checkValue(cond)
	if ok && t.Kind != ast.TypeBool {
		c.errAt(cond.ExprPos(), 1, "E0320",
			fmt.Sprintf("the condition of `%s` must be `bool`, found `%s`", kw, t),
			"write a comparison, for example `x > 0`")
	}
}

func (c *Checker) checkForRange(s *ast.ForRangeStmt) {
	st, stOK := c.checkValue(s.Start)
	if stOK && st.Kind != ast.TypeI32 {
		c.errAt(s.Start.ExprPos(), 1, "E0321",
			fmt.Sprintf("the start of the `for` range must be `i32`, found `%s`", st),
			"write an `i32` value, for example `0`")
	}
	et, etOK := c.checkValue(s.End)
	if etOK && et.Kind != ast.TypeI32 {
		c.errAt(s.End.ExprPos(), 1, "E0322",
			fmt.Sprintf("the end of the `for` range must be `i32`, found `%s`", et),
			"write an `i32` value, for example `10`")
	}
	if s.Step != nil {
		svt, svOK := c.checkValue(s.Step)
		if svOK && svt.Kind != ast.TypeI32 {
			c.errAt(s.Step.ExprPos(), 1, "E0344",
				fmt.Sprintf("the `step` of the `for` range must be `i32`, found `%s`", svt),
				"write an `i32` step, for example `step 2` or `step -1`")
		}
		if isIntLitLike(s.Step) && intLitValue(s.Step) == 0 {
			c.errAt(s.Step.ExprPos(), 1, "E0345",
				"the `step` of the `for` range cannot be 0",
				"use a positive step like `step 2`, or a negative step like `step -1`")
		}
	}
	c.push()
	c.declare(varInfo{typ: ast.I32Type, kind: "for", name: s.Var})
	c.loopDepth++
	c.checkStmts(s.Body.Stmts)
	c.loopDepth--
	c.pop()
}

// checkSwitch checks `switch value { case ... { ... } else { ... } }`.
func (c *Checker) checkSwitch(s *ast.SwitchStmt) {
	vt, vok := c.checkValue(s.Value)
	if vok && !vt.IsPrimitive() {
		c.errAt(s.Value.ExprPos(), 1, "E0342",
			fmt.Sprintf("`switch` works on whole numbers, decimal numbers, `bool`, and `str`, not on `%s`", vt),
			"use `if` / `else if`, or switch on a field")
		vok = false
	}
	for _, cs := range s.Cases {
		for _, v := range cs.Values {
			ct, cok := c.checkValueExpect(v, vt)
			if !cok || !vok || vt.Kind == ast.TypeInvalid {
				continue
			}
			if !ct.Equal(vt) {
				c.errAt(v.ExprPos(), 1, "E0343",
					fmt.Sprintf("`case` value has type `%s`, but the `switch` value has type `%s`", ct, vt),
					valueHint(ct, vt))
			}
		}
		for _, r := range cs.Ranges {
			if vok && vt.Kind != ast.TypeInvalid && vt.Kind != ast.TypeI32 && vt.Kind != ast.TypeI64 {
				c.errAt(r.Pos, 1, "E0346",
					fmt.Sprintf("`case a..b` needs a whole-number `switch` value, not `%s`", vt),
					"list the values with commas, or use `if` with `<` and `>`")
			}
			for _, e := range []ast.Expr{r.Lo, r.Hi} {
				ct, cok := c.checkValueExpect(e, vt)
				if !cok || !vok || vt.Kind == ast.TypeInvalid {
					continue
				}
				if !ct.Equal(vt) {
					c.errAt(e.ExprPos(), 1, "E0343",
						fmt.Sprintf("`case` range end has type `%s`, but the `switch` value has type `%s`", ct, vt),
						valueHint(ct, vt))
				}
			}
		}
		c.push()
		c.checkStmts(cs.Body.Stmts)
		c.pop()
	}
	if s.Else != nil {
		c.push()
		c.checkStmts(s.Else.Stmts)
		c.pop()
	}
}

func (c *Checker) checkForEach(s *ast.ForEachStmt) {
	it, iok := c.checkValue(s.Iter)
	elem := ast.InvalidType
	if iok {
		if it.Kind != ast.TypeArray {
			c.errAt(s.Iter.ExprPos(), 1, "E0323",
				fmt.Sprintf("`for %s in ...` needs an array, found `%s`", s.Var, it),
				fmt.Sprintf("to count numbers, use a range like `for %s in 0..10`", s.Var))
		} else if it.Elem != nil {
			elem = *it.Elem
		}
	}
	c.push()
	c.declare(varInfo{typ: elem, kind: "for-each", name: s.Var})
	c.loopDepth++
	c.checkStmts(s.Body.Stmts)
	c.loopDepth--
	c.pop()
}

func (c *Checker) checkReturn(s *ast.ReturnStmt) {
	if c.inFn == nil {
		c.errAt(s.Pos, len("return"), "E0330",
			"`return` can only be used inside a function",
			"remove it, or move this code into a `fn`")
		if s.Value != nil {
			c.checkValue(s.Value)
		}
		return
	}
	ret := c.inFn.RetType
	if s.Value == nil {
		if ret.Kind != ast.TypeVoid && ret.Kind != ast.TypeInvalid {
			c.errAt(s.Pos, len("return"), "E0331",
				fmt.Sprintf("`%s` returns `%s`, so `return` needs a value", c.inFn.Name, ret),
				"write `return <value>`")
		}
		return
	}
	vt, ok := c.checkValueExpect(s.Value, ret)
	if ret.Kind == ast.TypeVoid {
		c.errAt(s.Value.ExprPos(), 1, "E0332",
			fmt.Sprintf("function `%s` does not return a value, so `return` cannot have one", c.inFn.Name),
			"write `return` with no value")
		return
	}
	if ok && ret.Kind != ast.TypeInvalid && vt.Kind != ast.TypeInvalid && !vt.Equal(ret) {
		c.errAt(s.Value.ExprPos(), 1, "E0333",
			fmt.Sprintf("cannot return a value of type `%s` from `%s`, which returns `%s`", vt, c.inFn.Name, ret),
			valueHint(vt, ret))
	}
}

func (c *Checker) checkPrint(s *ast.PrintStmt) {
	for _, part := range s.Parts {
		if part.Expr == nil {
			continue
		}
		t, ok := c.checkValue(part.Expr)
		if !ok {
			continue
		}
		switch t.Kind {
		case ast.TypeArray:
			c.errAt(part.Pos, 1, "E0340",
				fmt.Sprintf("cannot print a value of type `%s`", t),
				"print the items one by one, like `{items[0]}`")
		case ast.TypeStruct:
			c.errAt(part.Pos, 1, "E0340",
				fmt.Sprintf("cannot print a value of type `%s`", t),
				fmt.Sprintf("print the fields one by one, like `{p.%s}`", firstField(c, t)))
		}
	}
}

func firstField(c *Checker, t ast.Type) string {
	if si, ok := c.structs[t.Name]; ok && len(si.order) > 0 {
		return si.order[0]
	}
	return "field"
}

// ---- expressions ----

// checkExpr returns the type of e and ok=false when e has an error.
func (c *Checker) checkExpr(e ast.Expr) (ast.Type, bool) {
	switch x := e.(type) {
	case *ast.BadExpr:
		return ast.InvalidType, false

	case *ast.IntLitExpr:
		if x.Value > maxI32 {
			return ast.I64Type, true
		}
		return ast.I32Type, true

	case *ast.FloatLitExpr:
		return ast.F64Type, true

	case *ast.BoolLitExpr:
		return ast.BoolType, true

	case *ast.StringLitExpr:
		// A string with `{expr}` parts builds text at run time. Each part must
		// be a value that can be turned into text.
		for _, part := range x.Parts {
			if part.Expr == nil {
				continue
			}
			t, ok := c.checkValue(part.Expr)
			if !ok {
				continue
			}
			if !t.IsPrimitive() {
				c.errAt(part.Pos, 1, "E0340",
					fmt.Sprintf("cannot put a value of type `%s` inside `{...}`", t),
					"only numbers, `bool`, and `str` can go inside a string")
			}
		}
		return ast.StrType, true

	case *ast.IdentExpr:
		v, found := c.lookup(x.Name)
		if !found {
			if _, isStruct := c.structs[x.Name]; isStruct {
				c.errAt(x.Pos, len(x.Name), "E0300",
					fmt.Sprintf("`%s` is a struct type, not a value", x.Name),
					fmt.Sprintf("write a value like `%s { field: value }`", x.Name))
				return ast.InvalidType, false
			}
			c.errAt(x.Pos, len(x.Name), "E0300",
				fmt.Sprintf("undefined name `%s`", x.Name),
				fmt.Sprintf("create it first with `%s = ...`", x.Name))
			return ast.InvalidType, false
		}
		return v.typ, true

	case *ast.UnaryExpr:
		t, ok := c.checkValue(x.X)
		if !ok {
			return ast.InvalidType, false
		}
		if x.Op == "-" {
			if !t.IsNumber() {
				c.errAt(x.Pos, 1, "E0311",
					fmt.Sprintf("cannot use `-` on a value of type `%s`", t),
					"unary `-` works on numbers")
				return ast.InvalidType, false
			}
			return t, true
		}
		if x.Op == "~" {
			if !t.IsInt() {
				c.errAt(x.Pos, 1, "E0324",
					fmt.Sprintf("cannot use `~` on a value of type `%s`", t),
					"`~` flips the bits of `i32` and `i64` values")
				return ast.InvalidType, false
			}
			return t, true
		}
		if t.Kind != ast.TypeBool {
			c.errAt(x.Pos, 1, "E0312",
				fmt.Sprintf("cannot use `!` on a value of type `%s`", t),
				"`!` works on `bool`")
			return ast.InvalidType, false
		}
		return ast.BoolType, true

	case *ast.BinaryExpr:
		// An integer literal next to an `i64` value becomes `i64` too.
		var lt, rt ast.Type
		var lok, rok bool
		if isIntLitLike(x.Left) {
			rt, rok = c.checkValue(x.Right)
			if rok && rt.Kind == ast.TypeI64 {
				lt, lok = c.checkValueExpect(x.Left, rt)
			} else if rok && rt.Kind == ast.TypeArray && rt.Elem != nil && rt.Elem.Kind == ast.TypeI64 {
				// `1 in big_items`: the literal takes the i64 item type.
				lt, lok = c.checkValueExpect(x.Left, ast.I64Type)
			} else {
				lt, lok = c.checkValue(x.Left)
			}
		} else {
			lt, lok = c.checkValue(x.Left)
			if lok && lt.Kind == ast.TypeI64 {
				rt, rok = c.checkValueExpect(x.Right, lt)
			} else {
				rt, rok = c.checkValue(x.Right)
			}
		}
		if !lok || !rok {
			return ast.InvalidType, false
		}
		return c.checkBinaryTypes(x.Pos, x.Op, lt, rt)

	case *ast.CondExpr:
		ct, cok := c.checkValue(x.Cond)
		if cok && ct.Kind != ast.TypeBool {
			c.errAt(x.Cond.ExprPos(), 1, "E0320",
				fmt.Sprintf("the condition in `a if cond else b` must be `bool`, found `%s`", ct),
				"write a comparison, for example `x > 0`")
		}
		tt, tok := c.checkValue(x.Then)
		et, eok := c.checkValue(x.Else)
		if !tok || !eok {
			return ast.InvalidType, false
		}
		switch {
		case tt.Equal(et):
			return tt, true
		case isIntLitLike(x.Then) && tt.Kind == ast.TypeI32 && et.Kind == ast.TypeI64:
			return et, true
		case isIntLitLike(x.Else) && et.Kind == ast.TypeI32 && tt.Kind == ast.TypeI64:
			return tt, true
		}
		c.errAt(x.Pos, 1, "E0347",
			fmt.Sprintf("the two values of `a if cond else b` have different types: `%s` and `%s`", tt, et),
			"use the same type on both sides, or cast one side")
		return ast.InvalidType, false

	case *ast.CastExpr:
		t, ok := c.checkValue(x.X)
		if !ok {
			return ast.InvalidType, false
		}
		if !t.IsNumber() {
			c.errAt(x.Pos, 1+len([]rune(x.Type.String())), "E0318",
				fmt.Sprintf("cannot convert a value of type `%s` to `%s`", t, x.Type),
				"`i32(x)` and `i64(x)` work on numbers")
			return ast.InvalidType, false
		}
		return x.Type, true

	case *ast.IndexExpr:
		bt, ok := c.checkValue(x.X)
		if !ok {
			c.checkValue(x.Index)
			return ast.InvalidType, false
		}
		return c.indexType(bt, x)

	case *ast.SliceExpr:
		bt, ok := c.checkValue(x.X)
		posOK := true
		checkPos := func(e ast.Expr, what string) {
			if e == nil {
				return
			}
			pt, pok := c.checkValue(e)
			if pok && pt.Kind != ast.TypeI32 {
				c.errAt(e.ExprPos(), 1, "E0326",
					fmt.Sprintf("a slice %s must be `i32`, found `%s`", what, pt),
					"use an `i32` value, like `0` or `text.len`")
				posOK = false
			} else if !pok {
				posOK = false
			}
		}
		if ok && bt.Kind != ast.TypeStr {
			if bt.Kind != ast.TypeInvalid {
				c.errAt(x.Pos, 1, "E0325",
					fmt.Sprintf("cannot slice a value of type `%s`", bt),
					"only `str` values can be sliced, like `text[1:3]`")
			}
			checkPos(x.Start, "start")
			checkPos(x.End, "end")
			return ast.InvalidType, false
		}
		checkPos(x.Start, "start")
		checkPos(x.End, "end")
		if !ok {
			return ast.InvalidType, false
		}
		return ast.StrType, posOK

	case *ast.FieldExpr:
		bt, ok := c.checkValue(x.X)
		if !ok {
			return ast.InvalidType, false
		}
		return c.fieldType(bt, x)

	case *ast.ArrayLitExpr:
		return c.checkArrayLit(x)

	case *ast.StructLitExpr:
		return c.checkStructLit(x)

	case *ast.CallExpr:
		return c.checkCall(x)
	}
	return ast.InvalidType, false
}

func (c *Checker) checkArrayLit(x *ast.ArrayLitExpr) (ast.Type, bool) {
	if len(x.Elems) == 0 {
		c.errAt(x.Pos, 2, "E0329", "an empty array `[]` has no type",
			"put at least one value inside, like `[0]`")
		return ast.InvalidType, false
	}
	allOK := true
	elem := ast.InvalidType
	haveElem := false
	// Pass 1: non-literal items decide the item type.
	for _, el := range x.Elems {
		if isIntLitLike(el) {
			continue
		}
		t, ok := c.checkValue(el)
		if !ok {
			allOK = false
			continue
		}
		if !haveElem {
			elem = t
			haveElem = true
			continue
		}
		if !t.Equal(elem) {
			c.errAt(el.ExprPos(), 1, "E0330",
				fmt.Sprintf("array items must all have the same type: found `%s` and `%s`", elem, t),
				valueHint(t, elem))
			allOK = false
		}
	}
	if !haveElem {
		// Only integer literals: `i32`, or `i64` when one does not fit in `i32`.
		elem = ast.I32Type
		for _, el := range x.Elems {
			if isIntLitLike(el) && intLitValue(el) > maxI32 {
				elem = ast.I64Type
			}
		}
		haveElem = true
	}
	// Pass 2: integer literals take the item type (`i32` or `i64`).
	for _, el := range x.Elems {
		if !isIntLitLike(el) {
			continue
		}
		t, ok := c.checkValueExpect(el, elem)
		if !ok {
			allOK = false
			continue
		}
		if !t.Equal(elem) {
			c.errAt(el.ExprPos(), 1, "E0330",
				fmt.Sprintf("array items must all have the same type: found `%s` and `%s`", elem, t),
				valueHint(t, elem))
			allOK = false
		}
	}
	if !haveElem {
		return ast.InvalidType, false
	}
	return ast.ArrayOf(elem, len(x.Elems)), allOK
}

func (c *Checker) checkStructLit(x *ast.StructLitExpr) (ast.Type, bool) {
	if c.badStructs[x.TypeName] {
		// The struct name is duplicated (E0404). Do not pile field errors from
		// two different definitions on top of that error.
		for _, f := range x.Fields {
			c.checkValue(f.Value)
		}
		return ast.InvalidType, false
	}
	si, ok := c.structs[x.TypeName]
	if !ok {
		c.errAt(x.TypePos, len(x.TypeName), "E0406",
			fmt.Sprintf("unknown struct `%s`", x.TypeName),
			fmt.Sprintf("declare it with `struct %s { ... }`, or check the spelling", x.TypeName))
		for _, f := range x.Fields {
			c.checkValue(f.Value)
		}
		return ast.InvalidType, false
	}
	seen := map[string]bool{}
	allOK := true
	for _, f := range x.Fields {
		ft, exists := si.fields[f.Name]
		if !exists {
			c.errAt(f.NamePos, len(f.Name), "E0327",
				fmt.Sprintf("struct `%s` has no field `%s`", x.TypeName, f.Name), si.describeFields())
			c.checkValue(f.Value)
			allOK = false
			continue
		}
		if seen[f.Name] {
			c.errAt(f.NamePos, len(f.Name), "E0408",
				fmt.Sprintf("field `%s` is given more than once", f.Name),
				"give each field exactly once")
			c.checkValue(f.Value)
			allOK = false
			continue
		}
		seen[f.Name] = true
		if ft.Kind == ast.TypeInvalid {
			allOK = false
			continue
		}
		vt, vok := c.checkValueExpect(f.Value, ft)
		if !vok {
			allOK = false
			continue
		}
		if !vt.Equal(ft) {
			c.errAt(f.Value.ExprPos(), 1, "E0302",
				fmt.Sprintf("field `%s` of `%s` has type `%s`; found `%s`", f.Name, x.TypeName, ft, vt),
				valueHint(vt, ft))
			allOK = false
		}
	}
	for _, fn := range si.order {
		if !seen[fn] && si.fields[fn].Kind != ast.TypeInvalid {
			c.errAt(x.Pos, len(x.TypeName), "E0409",
				fmt.Sprintf("missing field `%s` in the `%s` value", fn, x.TypeName),
				fmt.Sprintf("fill in every field: %s", strings.Join(si.order, ", ")))
			allOK = false
		}
	}
	return ast.NamedType(x.TypeName), allOK
}

func (c *Checker) checkCall(x *ast.CallExpr) (ast.Type, bool) {
	if fn, ok := c.funcs[x.Name]; ok {
		return c.checkUserCall(x, fn)
	}
	if b, ok := builtins[x.Name]; ok {
		return c.checkBuiltin(x, b)
	}
	c.errAt(x.Pos, len(x.Name), "E0350",
		fmt.Sprintf("unknown function `%s`", x.Name),
		fmt.Sprintf("declare it with `fn %s(...) { ... }`, or check the spelling", x.Name))
	for _, a := range x.Args {
		c.checkValue(a)
	}
	return ast.InvalidType, false
}

func (c *Checker) checkUserCall(x *ast.CallExpr, fn *ast.FnDecl) (ast.Type, bool) {
	label := fnLabel(fn)
	argTypes := make([]ast.Type, len(x.Args))
	argOK := make([]bool, len(x.Args))
	for i, a := range x.Args {
		if i < len(fn.Params) {
			argTypes[i], argOK[i] = c.checkValueExpect(a, fn.Params[i].Type)
		} else {
			argTypes[i], argOK[i] = c.checkValue(a)
		}
	}
	if len(x.Args) != len(fn.Params) {
		c.errAt(x.Pos, len(x.Name), "E0351",
			fmt.Sprintf("`%s` expects %s, but %d %s given", label, argCount(len(fn.Params)), len(x.Args), wasWere(len(x.Args))),
			"")
		return fn.RetType, true
	}
	for i, a := range x.Args {
		if !argOK[i] || argTypes[i].Kind == ast.TypeInvalid {
			continue
		}
		want := fn.Params[i].Type
		if want.Kind == ast.TypeInvalid {
			continue
		}
		if !argTypes[i].Equal(want) {
			c.errAt(a.ExprPos(), 1, "E0352",
				fmt.Sprintf("argument %d of `%s` has type `%s`; expected `%s`", i+1, label, argTypes[i], want),
				valueHint(argTypes[i], want))
		}
	}
	return fn.RetType, true
}

func (c *Checker) checkBuiltin(x *ast.CallExpr, b builtin) (ast.Type, bool) {
	argTypes := make([]ast.Type, len(x.Args))
	argOK := make([]bool, len(x.Args))
	for i, a := range x.Args {
		argTypes[i], argOK[i] = c.checkValue(a)
	}
	if len(x.Args) < b.minArgs || len(x.Args) > b.maxArgs {
		want := argCount(b.minArgs)
		if b.minArgs != b.maxArgs {
			want = fmt.Sprintf("%d to %d arguments", b.minArgs, b.maxArgs)
		}
		c.errAt(x.Pos, len(x.Name), "E0351",
			fmt.Sprintf("`%s` expects %s, but %d %s given", x.Name, want, len(x.Args), wasWere(len(x.Args))),
			"")
		return ast.InvalidType, false
	}
	allOK := true
	for i := range x.Args {
		if !argOK[i] {
			allOK = false
		}
	}
	if !allOK {
		return ast.InvalidType, false
	}
	// `min(3, big)`: an integer literal next to an i64 value becomes i64.
	if (b.name == "min" || b.name == "max") && len(argTypes) == 2 {
		if argTypes[1].Kind == ast.TypeI64 && argTypes[0].Kind == ast.TypeI32 {
			if isIntLitLike(x.Args[0]) {
				argTypes[0] = ast.I64Type
			}
		}
		if argTypes[0].Kind == ast.TypeI64 && argTypes[1].Kind == ast.TypeI32 {
			if isIntLitLike(x.Args[1]) {
				argTypes[1] = ast.I64Type
			}
		}
	}
	if cb, ok := capBuiltins[b.name]; ok {
		for i, wantKind := range cb.args {
			if argTypes[i].Kind != wantKind {
				want := ast.Type{Kind: wantKind}
				c.errAt(x.Args[i].ExprPos(), 1, "E0353",
					fmt.Sprintf("argument %d of `%s` must be `%s`, found `%s`", i+1, b.name, want, argTypes[i]),
					fmt.Sprintf("write `%s`", cb.usage))
				return ast.InvalidType, false
			}
		}
		return cb.ret, true
	}
	switch b.name {
	case "abs":
		t := argTypes[0]
		if !t.IsNumber() {
			c.errAt(x.Args[0].ExprPos(), 1, "E0353",
				fmt.Sprintf("`abs` works on numbers, found `%s`", t),
				"`abs(x)` works on a number (whole or decimal)")
			return ast.InvalidType, false
		}
		return t, true
	case "sqrt", "floor", "ceil", "round", "sin", "cos", "tan", "log", "log2", "log10", "exp", "atan", "asin", "acos", "sinh", "cosh", "tanh", "degrees", "radians", "trunc", "cbrt", "log1p", "expm1", "asinh", "acosh", "atanh":
		t := argTypes[0]
		if t.Kind != ast.TypeF64 {
			c.errAt(x.Args[0].ExprPos(), 1, "E0353",
				fmt.Sprintf("`%s` needs a decimal number, found `%s`", b.name, t),
				"write the value with a decimal point, like `2.0`")
			return ast.InvalidType, false
		}
		return ast.F64Type, true
	case "pow", "atan2", "fmod", "fmin", "fmax", "copysign", "random_float", "dist", "logn":
		for i := 0; i < 2; i++ {
			if argTypes[i].Kind != ast.TypeF64 {
				c.errAt(x.Args[i].ExprPos(), 1, "E0353",
					fmt.Sprintf("`%s` needs decimal numbers, found `%s` for argument %d", b.name, argTypes[i], i+1),
					fmt.Sprintf("write both values with a decimal point, like `%s(2.0, 3.0)`", b.name))
				return ast.InvalidType, false
			}
		}
		return ast.F64Type, true
	case "len":
		t := argTypes[0]
		if t.Kind != ast.TypeArray && t.Kind != ast.TypeStr {
			c.errAt(x.Args[0].ExprPos(), 1, "E0353",
				fmt.Sprintf("`len` works on arrays and `str`, found `%s`", t),
				"write `len(items)` or `items.len`")
			return ast.InvalidType, false
		}
		return ast.I32Type, true
	case "str":
		t := argTypes[0]
		if !t.IsPrimitive() {
			c.errAt(x.Args[0].ExprPos(), 1, "E0353",
				fmt.Sprintf("`str` turns numbers, `bool`, and `str` into text, found `%s`", t),
				"convert one value at a time: `str(x)` works on a number, `bool`, or `str`")
			return ast.InvalidType, false
		}
		return ast.StrType, true
	case "upper", "lower", "trim", "trim_start", "trim_end", "reverse":
		t := argTypes[0]
		if t.Kind != ast.TypeStr {
			c.errAt(x.Args[0].ExprPos(), 1, "E0353",
				fmt.Sprintf("`%s` needs a `str` value, found `%s`", b.name, t),
				fmt.Sprintf("`%s(s)` works on text", b.name))
			return ast.InvalidType, false
		}
		return ast.StrType, true
	case "repeat":
		if argTypes[0].Kind != ast.TypeStr || argTypes[1].Kind != ast.TypeI32 {
			c.errAt(x.Pos, len(x.Name), "E0353",
				fmt.Sprintf("`repeat` needs a `str` and an `i32` count, found `%s` and `%s`", argTypes[0], argTypes[1]),
				`write `+"`repeat(\"ab\", 3)`")
			return ast.InvalidType, false
		}
		return ast.StrType, true
	case "contains", "starts_with", "ends_with", "index_of", "last_index_of":
		if argTypes[0].Kind != ast.TypeStr || argTypes[1].Kind != ast.TypeStr {
			c.errAt(x.Pos, len(x.Name), "E0353",
				fmt.Sprintf("`%s` needs two `str` values, found `%s` and `%s`", b.name, argTypes[0], argTypes[1]),
				fmt.Sprintf("`%s(text, part)` works on text", b.name))
			return ast.InvalidType, false
		}
		if b.name == "index_of" || b.name == "last_index_of" {
			return ast.I32Type, true
		}
		return ast.BoolType, true
	case "exit":
		if argTypes[0].Kind != ast.TypeI32 {
			c.errAt(x.Args[0].ExprPos(), 1, "E0353",
				fmt.Sprintf("`exit` needs a whole number, found `%s`", argTypes[0]),
				"write `exit(0)`; 0 means success, other numbers report an error")
			return ast.InvalidType, false
		}
		return ast.VoidType, true
	case "read_line":
		return ast.StrType, true
	case "read_int":
		return ast.I32Type, true
	case "read_f64":
		return ast.F64Type, true
	case "char_at":
		if argTypes[0].Kind != ast.TypeStr {
			c.errAt(x.Args[0].ExprPos(), 1, "E0353",
				fmt.Sprintf("`char_at` needs text first, found `%s`", argTypes[0]),
				"write `char_at(text, 0)`")
			return ast.InvalidType, false
		}
		if argTypes[1].Kind != ast.TypeI32 {
			c.errAt(x.Args[1].ExprPos(), 1, "E0353",
				fmt.Sprintf("the index of `char_at` must be `i32`, found `%s`", argTypes[1]),
				"write a whole-number index, like `char_at(text, 0)`")
			return ast.InvalidType, false
		}
		return ast.StrType, true
	case "substr":
		if argTypes[0].Kind != ast.TypeStr {
			c.errAt(x.Args[0].ExprPos(), 1, "E0353",
				fmt.Sprintf("`substr` needs text first, found `%s`", argTypes[0]),
				"write `substr(text, 0, 3)`")
			return ast.InvalidType, false
		}
		for i := 1; i <= 2; i++ {
			if argTypes[i].Kind != ast.TypeI32 {
				c.errAt(x.Args[i].ExprPos(), 1, "E0353",
					fmt.Sprintf("argument %d of `substr` must be `i32`, found `%s`", i+1, argTypes[i]),
					"write `substr(text, 0, 3)`")
				return ast.InvalidType, false
			}
		}
		return ast.StrType, true
	case "ord":
		if argTypes[0].Kind != ast.TypeStr {
			c.errAt(x.Args[0].ExprPos(), 1, "E0353",
				fmt.Sprintf("`ord` needs text, found `%s`", argTypes[0]),
				"write `ord(\"A\")`")
			return ast.InvalidType, false
		}
		return ast.I32Type, true
	case "chr":
		if argTypes[0].Kind != ast.TypeI32 {
			c.errAt(x.Args[0].ExprPos(), 1, "E0353",
				fmt.Sprintf("`chr` needs an `i32` number, found `%s`", argTypes[0]),
				"write `chr(65)` for `\"A\"`")
			return ast.InvalidType, false
		}
		return ast.StrType, true
	case "parse_int":
		if argTypes[0].Kind != ast.TypeStr {
			c.errAt(x.Args[0].ExprPos(), 1, "E0353",
				fmt.Sprintf("`parse_int` needs text, found `%s`", argTypes[0]),
				"write `parse_int(\"42\")`")
			return ast.InvalidType, false
		}
		return ast.I32Type, true
	case "parse_float":
		if argTypes[0].Kind != ast.TypeStr {
			c.errAt(x.Args[0].ExprPos(), 1, "E0353",
				fmt.Sprintf("`parse_float` needs text, found `%s`", argTypes[0]),
				"write `parse_float(\"3.14\")`")
			return ast.InvalidType, false
		}
		return ast.F64Type, true
	case "join_text":
		at := argTypes[0]
		if at.Kind != ast.TypeArray || at.Elem == nil || at.Elem.Kind != ast.TypeStr {
			c.errAt(x.Args[0].ExprPos(), 1, "E0353",
				fmt.Sprintf("`join_text` needs an array of `str`, found `%s`", at),
				`write `+"`join_text([\"a\", \"b\"], \",\")`")
			return ast.InvalidType, false
		}
		if argTypes[1].Kind != ast.TypeStr {
			c.errAt(x.Args[1].ExprPos(), 1, "E0353",
				fmt.Sprintf("the separator of `join_text` must be `str`, found `%s`", argTypes[1]),
				`write `+"`join_text(items, \",\")`")
			return ast.InvalidType, false
		}
		return ast.StrType, true
	case "sum":
		at := argTypes[0]
		if at.Kind != ast.TypeArray || at.Elem == nil || !at.Elem.IsNumber() {
			c.errAt(x.Args[0].ExprPos(), 1, "E0353",
				fmt.Sprintf("`sum` needs an array of numbers, found `%s`", at),
				"write `sum(numbers)` where `numbers` is an array of whole or decimal numbers")
			return ast.InvalidType, false
		}
		return *at.Elem, true
	case "sort":
		at := argTypes[0]
		if at.Kind != ast.TypeArray || at.Elem == nil {
			c.errAt(x.Args[0].ExprPos(), 1, "E0353",
				fmt.Sprintf("`sort` needs an array, found `%s`", at),
				"write `sort(items)` where `items` is an array of numbers or `str`")
			return ast.InvalidType, false
		}
		switch at.Elem.Kind {
		case ast.TypeI32, ast.TypeI64, ast.TypeF64, ast.TypeStr:
			return ast.VoidType, true
		}
		c.errAt(x.Args[0].ExprPos(), 1, "E0353",
			fmt.Sprintf("`sort` works on arrays of numbers or `str`, found `%s`", at),
			"write `sort(items)` where `items` is an array of whole numbers, decimal numbers, or text")
		return ast.InvalidType, false
	case "min", "max":
		a, bb := argTypes[0], argTypes[1]
		if !a.IsNumber() || !bb.IsNumber() {
			bad := a
			badArg := x.Args[0]
			if a.IsNumber() {
				bad = bb
				badArg = x.Args[1]
			}
			c.errAt(badArg.ExprPos(), 1, "E0353",
				fmt.Sprintf("`%s` works on numbers, found `%s`", b.name, bad),
				fmt.Sprintf("`%s(a, b)` works on two numbers of the same type", b.name))
			return ast.InvalidType, false
		}
		if a.Kind != bb.Kind {
			c.errAt(x.Pos, len(x.Name), "E0354",
				fmt.Sprintf("`%s` needs two values of the same type: found `%s` and `%s`", b.name, a, bb),
				castHint(a, bb))
			return ast.InvalidType, false
		}
		return a, true
	}
	return ast.InvalidType, false
}

// checkBinaryTypes checks both operand types for a binary operator and returns
// the result type. Compound assignments reuse it with the operator without `=`.
func (c *Checker) checkBinaryTypes(pos diag.Pos, op string, lt, rt ast.Type) (ast.Type, bool) {
	if lt.Kind == ast.TypeInvalid || rt.Kind == ast.TypeInvalid {
		// A side has no known type: the cause was reported already.
		return ast.InvalidType, false
	}
	switch op {
	case "+":
		if lt.Kind == ast.TypeStr || rt.Kind == ast.TypeStr {
			if lt.Kind == ast.TypeStr && rt.Kind == ast.TypeStr {
				return ast.StrType, true
			}
			c.errAt(pos, 1, "E0314",
				fmt.Sprintf("cannot use `+` between `%s` and `%s`", lt, rt),
				"`+` joins two `str` values; to mix text and numbers, write a string with `{...}`, like `\"x = {x}\"`, or use `str(x)`")
			return ast.InvalidType, false
		}
		return c.checkArith(pos, op, lt, rt)
	case "-", "*", "/":
		return c.checkArith(pos, op, lt, rt)
	case "%":
		if !lt.IsInt() || !rt.IsInt() {
			bad := lt
			if lt.IsInt() {
				bad = rt
			}
			c.errAt(pos, 1, "E0319",
				fmt.Sprintf("cannot use `%%` with `%s`: it works on `i32` and `i64`", bad),
				"convert to an integer first, for example `i32(x)`")
			return ast.InvalidType, false
		}
		if lt.Kind != rt.Kind {
			c.errAt(pos, 1, "E0314",
				fmt.Sprintf("cannot use `%s` between `%s` and `%s`", op, lt, rt), castHint(lt, rt))
			return ast.InvalidType, false
		}
		return lt, true
	case "<", "<=", ">", ">=":
		if lt.Kind == ast.TypeStr && rt.Kind == ast.TypeStr {
			return ast.BoolType, true
		}
		if !lt.IsNumber() || !rt.IsNumber() {
			c.errAt(pos, 1, "E0315",
				fmt.Sprintf("cannot compare `%s` and `%s` with `%s`", lt, rt, op),
				"`<`, `<=`, `>`, and `>=` work on numbers of the same type, or on two `str` values")
			return ast.InvalidType, false
		}
		if lt.Kind != rt.Kind {
			c.errAt(pos, 1, "E0316",
				fmt.Sprintf("cannot compare `%s` with `%s`", lt, rt), castHint(lt, rt))
			return ast.InvalidType, false
		}
		return ast.BoolType, true
	case "==", "!=":
		if lt.IsPrimitive() && rt.IsPrimitive() {
			if lt.Kind == rt.Kind {
				return ast.BoolType, true
			}
			if lt.IsNumber() && rt.IsNumber() {
				c.errAt(pos, 1, "E0316",
					fmt.Sprintf("cannot compare `%s` with `%s`", lt, rt), castHint(lt, rt))
			} else {
				c.errAt(pos, 1, "E0316",
					fmt.Sprintf("cannot compare `%s` with `%s`", lt, rt),
					"both sides must have the same type")
			}
			return ast.InvalidType, false
		}
		if lt.Kind == ast.TypeArray || rt.Kind == ast.TypeArray {
			c.errAt(pos, 1, "E0315",
				fmt.Sprintf("cannot compare arrays with `%s`", op),
				"compare items one by one, or compare `.len`")
			return ast.InvalidType, false
		}
		c.errAt(pos, 1, "E0315",
			fmt.Sprintf("cannot compare `%s` values with `%s`", lt, op),
			"compare the fields one by one")
		return ast.InvalidType, false
	case "&&", "||":
		if lt.Kind != ast.TypeBool || rt.Kind != ast.TypeBool {
			c.errAt(pos, 1, "E0317",
				fmt.Sprintf("cannot use `%s` with `%s` and `%s`", op, lt, rt),
				fmt.Sprintf("`%s` works on two `bool` values", op))
			return ast.InvalidType, false
		}
		return ast.BoolType, true
	case "&", "|", "^", "<<", ">>":
		if !lt.IsInt() || !rt.IsInt() {
			bad := lt
			if lt.IsInt() {
				bad = rt
			}
			c.errAt(pos, 1, "E0324",
				fmt.Sprintf("cannot use `%s` with `%s`: it works on `i32` and `i64`", op, bad),
				"convert to an integer first, for example `i32(x)`")
			return ast.InvalidType, false
		}
		if lt.Kind != rt.Kind {
			c.errAt(pos, 1, "E0314",
				fmt.Sprintf("cannot use `%s` between `%s` and `%s`", op, lt, rt), castHint(lt, rt))
			return ast.InvalidType, false
		}
		return lt, true
	case "in":
		if rt.Kind == ast.TypeStr {
			if lt.Kind != ast.TypeStr {
				c.errAt(pos, 1, "E0314",
					fmt.Sprintf("cannot use `in` with `%s` and `str`", lt),
					"`part in text` needs `part` to be `str`")
				return ast.InvalidType, false
			}
			return ast.BoolType, true
		}
		if rt.Kind == ast.TypeArray {
			if !lt.IsPrimitive() || rt.Elem == nil || !lt.Equal(*rt.Elem) {
				switch {
				case rt.Elem != nil && !rt.Elem.IsPrimitive():
					c.errAt(pos, 1, "E0315",
						"`in` does not work on an array of structs yet",
						"compare a field of each item instead")
				case rt.Elem != nil:
					c.errAt(pos, 1, "E0314",
						fmt.Sprintf("cannot use `in` with `%s` and `%s`", lt, rt),
						valueHint(lt, *rt.Elem))
				}
				return ast.InvalidType, false
			}
			return ast.BoolType, true
		}
		c.errAt(pos, 1, "E0315",
			fmt.Sprintf("the right side of `in` must be an array or `str`, found `%s`", rt),
			"write `x in items` or `part in text`")
		return ast.InvalidType, false
	}
	return ast.InvalidType, false
}

func (c *Checker) checkArith(pos diag.Pos, op string, lt, rt ast.Type) (ast.Type, bool) {
	if !lt.IsNumber() {
		c.errAt(pos, 1, "E0313",
			fmt.Sprintf("cannot use `%s` with a value of type `%s`", op, lt),
			fmt.Sprintf("`%s` works on numbers (whole or decimal)", op))
		return ast.InvalidType, false
	}
	if !rt.IsNumber() {
		c.errAt(pos, 1, "E0313",
			fmt.Sprintf("cannot use `%s` with a value of type `%s`", op, rt),
			fmt.Sprintf("`%s` works on numbers (whole or decimal)", op))
		return ast.InvalidType, false
	}
	if lt.Kind != rt.Kind {
		c.errAt(pos, 1, "E0314",
			fmt.Sprintf("cannot use `%s` between `%s` and `%s`", op, lt, rt), castHint(lt, rt))
		return ast.InvalidType, false
	}
	return lt, true
}

func argCount(n int) string {
	if n == 1 {
		return "1 argument"
	}
	return fmt.Sprintf("%d arguments", n)
}

func wasWere(n int) string {
	if n == 1 {
		return "was"
	}
	return "were"
}

// valueHint suggests a fix when a value has the wrong type. Decimal numbers
// have no name in hints: the user only needs to write a decimal, like `2.5`.
func valueHint(got, want ast.Type) string {
	if got.IsNumber() && want.IsNumber() {
		if want.Kind == ast.TypeF64 {
			return "write a decimal number, like `2.5`"
		}
		return fmt.Sprintf("convert the value with `%s(...)`", want)
	}
	if got.Kind == ast.TypeArray && want.Kind == ast.TypeArray && want.Elem != nil {
		if want.Elem.Kind == ast.TypeF64 {
			return "the array items must all be decimal numbers, like `2.5`"
		}
		return fmt.Sprintf("the array items must have type `%s`", want.Elem)
	}
	return fmt.Sprintf("the value must have type `%s`", want)
}

// castHint suggests how to make two number types match.
func castHint(a, b ast.Type) string {
	if a.IsNumber() && b.IsNumber() {
		if a.Kind == ast.TypeF64 || b.Kind == ast.TypeF64 {
			return "both sides must be the same kind of number: two whole numbers, or two decimal numbers (write `2.0`)"
		}
		return "both sides must have the same type: convert one side with `i32(x)` or `i64(x)`"
	}
	return "both sides must have the same type"
}

// alwaysReturns reports whether the block always runs a `return`.
func alwaysReturns(block *ast.BlockStmt) bool {
	for _, st := range block.Stmts {
		if stmtAlwaysReturns(st) {
			return true
		}
	}
	return false
}

func stmtAlwaysReturns(st ast.Stmt) bool {
	switch s := st.(type) {
	case *ast.ReturnStmt:
		return true
	case *ast.IfStmt:
		if s.Else == nil {
			return false
		}
		return alwaysReturns(s.Then) && stmtAlwaysReturns(s.Else)
	case *ast.SwitchStmt:
		if s.Else == nil || len(s.Cases) == 0 || !alwaysReturns(s.Else) {
			return false
		}
		for _, cs := range s.Cases {
			if !alwaysReturns(cs.Body) {
				return false
			}
		}
		return true
	case *ast.BlockStmt:
		return alwaysReturns(s)
	}
	return false
}

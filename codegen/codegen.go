// Package codegen turns a Strix AST into readable C.
// The output is indented with 4 spaces, one statement per line, and compiles
// with `gcc -Wall -Wextra -O2`.
package codegen

import (
	"bytes"
	"fmt"
	"strconv"
	"strings"

	"strix/ast"
)

type structInfo struct {
	name   string
	fields []string
	types  map[string]ast.Type
}

// Generator writes C for one program.
type Generator struct {
	body        bytes.Buffer
	indent      int
	funcs       map[string]*ast.FnDecl
	structs     map[string]*structInfo
	structOrder []string
	scopes      []map[string]ast.Type
	tmp         int

	// used marks the helper functions the generated code needs. Filled in
	// while writing the body.
	used map[string]bool
}

// reservedNames clash with C keywords, C library names, or Strix built-in
// names (a local variable named `pow` would hide the C function `pow`).
// User names in this set get a `_st` suffix in the generated C.
var reservedNames = map[string]bool{
	// C keywords
	"auto": true, "break": true, "case": true, "char": true, "const": true,
	"continue": true, "default": true, "do": true, "double": true, "else": true,
	"enum": true, "extern": true, "float": true, "for": true, "goto": true,
	"if": true, "inline": true, "int": true, "long": true, "register": true,
	"restrict": true, "return": true, "short": true, "signed": true, "sizeof": true,
	"static": true, "struct": true, "switch": true, "typedef": true, "union": true,
	"unsigned": true, "void": true, "volatile": true, "while": true,
	"_Bool": true, "bool": true, "true": true, "false": true, "NULL": true,
	// C library and standard type names
	"main": true, "printf": true, "fprintf": true, "sprintf": true, "snprintf": true,
	"vsnprintf": true, "puts": true, "fputs": true, "putchar": true, "fgets": true,
	"stdout": true, "stderr": true, "stdin": true, "EOF": true, "size_t": true,
	"malloc": true, "free": true, "exit": true, "memcpy": true,
	"strlen": true, "strcmp": true, "strncmp": true, "strstr": true,
	"strtol": true, "strtod": true, "toupper": true, "tolower": true, "isspace": true,
	"abs": true, "fabs": true, "llabs": true, "sqrt": true,
	"int8_t": true, "int16_t": true, "int32_t": true, "int64_t": true,
	"uint8_t": true, "uint16_t": true, "uint32_t": true, "uint64_t": true,
	// Strix built-in names
	"min": true, "max": true, "pow": true, "floor": true, "ceil": true, "round": true,
	"sin": true, "cos": true, "tan": true, "log": true, "log2": true, "log10": true,
	"exp": true, "upper": true, "lower": true, "trim": true, "trim_start": true, "trim_end": true, "reverse": true,
	"atan": true, "asin": true, "acos": true, "sinh": true, "cosh": true, "tanh": true,
	"degrees": true, "radians": true, "atan2": true,
	"trunc": true, "cbrt": true, "log1p": true, "expm1": true, "fmod": true,
	"fmin": true, "fmax": true, "copysign": true, "random_float": true,
	"repeat": true, "contains": true, "starts_with": true, "ends_with": true,
	"index_of": true, "last_index_of": true, "len": true, "str": true,
	"char_at": true, "substr": true, "ord": true, "chr": true,
	"parse_int": true, "parse_float": true, "strtoll": true,
	"read_line": true, "read_int": true, "read_f64": true,
	// v8.0 built-ins and the C functions their helpers call.
	"arg_count": true, "arg_at": true, "read_file": true, "write_file": true,
	"append_file": true, "file_exists": true, "remove_file": true, "make_dir": true,
	"env": true, "http_get": true, "http_post": true, "http_status": true,
	"http_error": true, "gui_open": true, "gui_label": true, "gui_button": true,
	"gui_entry": true, "gui_set_text": true, "gui_text": true, "gui_wait": true,
	"gui_close": true,
	"fopen":     true, "fclose": true, "fread": true, "fwrite": true, "fseek": true,
	"ftell": true, "rewind": true, "remove": true, "getenv": true, "realloc": true,
	"mkdir": true, "_mkdir": true, "stat": true,
	// v9.0 built-ins and the C functions their helpers call.
	"time_now": true, "time_ms": true, "sleep_ms": true, "random": true,
	"random_seed": true, "random_int": true, "replace": true, "count": true,
	"split_get": true, "split_count": true, "pad_start": true, "pad_end": true,
	"join_text": true, "sum": true, "sort": true, "read_dir": true, "file_size": true,
	"current_dir": true, "path_join": true, "remove_dir": true,
	"url_escape": true, "url_unescape": true,
	"dir_exists": true, "copy_path": true, "move_path": true, "path_name": true,
	"path_folder": true, "path_extension": true, "rename": true,
	"asinh": true, "acosh": true, "atanh": true, "dist": true, "logn": true,
	"parse_long": true, "replace_once": true, "cap_first": true, "hypot": true,
	"qsort": true, "time": true, "usleep": true, "getcwd": true, "_getcwd": true,
	"rmdir": true, "_rmdir": true, "_stat64": true, "FindFirstFileA": true,
	"FindNextFileA": true, "FindClose": true, "opendir": true, "readdir": true,
	"closedir": true,
}

// Version is written into the generated C header comment.
const Version = "15.0"

// C operator precedence. Higher binds tighter. The order matches the Strix
// parser, so parentheses are only added where the order needs them.
const (
	precOr    = 4
	precAnd   = 5
	precBOr   = 6
	precBXor  = 7
	precBAnd  = 8
	precEq    = 9
	precRel   = 10
	precShift = 11
	precAdd   = 12
	precMul   = 13
	precUnary = 14
	precAtom  = 15
)

// Generate returns the C source for prog.
func Generate(prog *ast.Program) string {
	g := &Generator{
		funcs:   map[string]*ast.FnDecl{},
		structs: map[string]*structInfo{},
		used:    map[string]bool{},
	}
	for _, sd := range prog.Structs {
		if _, exists := g.structs[sd.Name]; exists {
			continue
		}
		si := &structInfo{name: sd.Name, types: map[string]ast.Type{}}
		for _, f := range sd.Fields {
			if _, dup := si.types[f.Name]; !dup {
				si.fields = append(si.fields, f.Name)
			}
			si.types[f.Name] = f.Type
		}
		g.structs[sd.Name] = si
		g.structOrder = append(g.structOrder, sd.Name)
	}
	for _, fn := range prog.Funcs {
		if _, exists := g.funcs[fn.Name]; !exists {
			g.funcs[fn.Name] = fn
		}
	}

	// Body first: it marks which helpers are needed.
	g.line("int main(int argc, char **argv) {")
	g.indent++
	g.need("args")
	g.line("strix_args_init(argc, argv);")
	g.pushScope()
	for _, st := range prog.Stmts {
		g.stmt(st)
	}
	g.line("return 0;")
	g.popScope()
	g.indent--
	g.line("}")
	g.blank()
	for _, fn := range prog.Funcs {
		g.line("%s {", g.signature(fn))
		g.indent++
		g.pushScope()
		for _, p := range fn.Params {
			g.declare(p.Name, p.Type)
		}
		// Keep gcc quiet about parameters the function does not use. Library
		// functions often keep a parameter for a regular API shape.
		used := usedNames(fn.Body)
		for _, p := range fn.Params {
			if !used[p.Name] {
				g.line("(void)%s;", cName(p.Name))
			}
		}
		g.stmts(fn.Body.Stmts)
		g.popScope()
		g.indent--
		g.line("}")
		g.blank()
	}

	helpers := g.helperText()
	usesFiles := g.used["files"]
	usesDirs := g.used["dirs"]
	usesHttp := g.used["http"]
	usesGui := g.used["gui"]
	usesTime := g.used["time"]
	usesRandom := g.used["random"]

	var out bytes.Buffer
	file := prog.File
	if file == "" {
		file = "source"
	}
	fmt.Fprintf(&out, "// Generated by Strix v%s from %s. Do not edit by hand.\n", Version, file)
	out.WriteString("#include <stdint.h>\n")
	out.WriteString("#include <stdbool.h>\n")
	out.WriteString("#include <stdarg.h>\n")
	out.WriteString("#include <stdio.h>\n")
	out.WriteString("#include <string.h>\n")
	out.WriteString("#include <stdlib.h>\n")
	out.WriteString("#include <ctype.h>\n")
	out.WriteString("#include <math.h>\n")
	if usesFiles || usesTime {
		out.WriteString("#ifndef _WIN32\n#include <unistd.h>\n#endif\n")
	}
	if usesTime {
		out.WriteString("#ifndef _WIN32\n#include <sys/time.h>\n#endif\n")
	}
	if usesTime || usesRandom {
		out.WriteString("#include <time.h>\n")
	}
	if usesFiles {
		out.WriteString("#ifdef _WIN32\n#include <direct.h>\n#endif\n#include <sys/stat.h>\n")
	}
	if usesDirs {
		out.WriteString("#ifndef _WIN32\n#include <dirent.h>\n#endif\n")
	}
	if usesHttp || usesGui || usesDirs || usesTime {
		out.WriteString("#ifdef _WIN32\n#define WIN32_LEAN_AND_MEAN\n#define NOMINMAX\n#include <windows.h>\n#endif\n")
	}
	if usesHttp {
		out.WriteString("#ifdef _WIN32\n#include <winhttp.h>\n#include <wchar.h>\n#endif\n")
	}
	out.WriteString("\n")

	for _, si := range g.sortedStructs() {
		fmt.Fprintf(&out, "typedef struct %s {\n", cName(si.name))
		for _, f := range si.fields {
			fmt.Fprintf(&out, "    %s %s;\n", cType(si.types[f]), cName(f))
		}
		fmt.Fprintf(&out, "} %s;\n\n", cName(si.name))
	}

	if helpers != "" {
		out.WriteString(helpers)
		out.WriteString("\n")
	}

	if len(prog.Funcs) > 0 {
		for _, fn := range prog.Funcs {
			fmt.Fprintf(&out, "%s;\n", g.signature(fn))
		}
		out.WriteString("\n")
	}
	out.Write(g.body.Bytes())
	return out.String()
}

// sortedStructs returns the structs in an order where a struct comes after the
// structs it contains. Structs with a cycle (already reported by the checker)
// are emitted in source order.
func (g *Generator) sortedStructs() []*structInfo {
	var order []*structInfo
	state := map[string]int{} // 0 new, 1 visiting, 2 done
	var visit func(name string)
	visit = func(name string) {
		if state[name] != 0 {
			return
		}
		si := g.structs[name]
		if si == nil {
			return
		}
		state[name] = 1
		for _, f := range si.fields {
			if ft := si.types[f]; ft.Kind == ast.TypeStruct {
				visit(ft.Name)
			}
		}
		state[name] = 2
		order = append(order, si)
	}
	for _, name := range g.structOrder {
		visit(name)
	}
	return order
}

// need marks a helper function as used.
func (g *Generator) need(name string) { g.used[name] = true }

// helperOrder is the order helper functions appear in the C file.
var helperOrder = []string{
	"args", "files", "dirs", "http", "gui", "time", "random",
	"concat", "fmt",
	"upper", "lower", "trim", "trim_start", "trim_end", "reverse", "repeat", "strings2", "url",
	"starts_with", "ends_with", "index_of", "last_index_of",
	"char_at", "substr", "ord", "chr", "parse_int", "parse_long", "parse_float",
	"in_i32", "in_i64", "in_f64", "in_bool", "in_str", "arrays",
	"read_line", "read_int", "read_f64",
	"min_i32", "min_i64", "min_f64", "max_i32", "max_i64", "max_f64",
}

const oomCheck = `    if (out == NULL) {
        fputs("error: out of memory\n", stderr);
        exit(1);
    }
`

// helperDefs holds the C source of each helper function.
var helperDefs = map[string]string{
	"concat": `// Joins two strings into a new string (the memory is not freed).
static const char *strix_str_concat(const char *a, const char *b) {
    size_t la = strlen(a);
    size_t lb = strlen(b);
    char *out = (char *)malloc(la + lb + 1);
` + oomCheck + `    memcpy(out, a, la);
    memcpy(out + la, b, lb + 1);
    return (const char *)out;
}`,

	"fmt": `// Turns printf-style arguments into a new string (the memory is not freed).
static const char *strix_str_format(const char *fmt, ...) {
    char buf[64];
    va_list ap;
    va_start(ap, fmt);
    vsnprintf(buf, sizeof buf, fmt, ap);
    va_end(ap);
    size_t n = strlen(buf) + 1;
    char *out = (char *)malloc(n);
` + oomCheck + `    memcpy(out, buf, n);
    return (const char *)out;
}`,

	"upper": `static const char *strix_upper(const char *s) {
    size_t n = strlen(s);
    char *out = (char *)malloc(n + 1);
` + oomCheck + `    for (size_t i = 0; i < n; i++) out[i] = (char)toupper((unsigned char)s[i]);
    out[n] = '\0';
    return (const char *)out;
}`,

	"lower": `static const char *strix_lower(const char *s) {
    size_t n = strlen(s);
    char *out = (char *)malloc(n + 1);
` + oomCheck + `    for (size_t i = 0; i < n; i++) out[i] = (char)tolower((unsigned char)s[i]);
    out[n] = '\0';
    return (const char *)out;
}`,

	"trim": `static const char *strix_trim(const char *s) {
    size_t start = 0;
    size_t end = strlen(s);
    while (start < end && isspace((unsigned char)s[start])) start++;
    while (end > start && isspace((unsigned char)s[end - 1])) end--;
    size_t n = end - start;
    char *out = (char *)malloc(n + 1);
` + oomCheck + `    memcpy(out, s + start, n);
    out[n] = '\0';
    return (const char *)out;
}`,

	"trim_start": `static const char *strix_trim_start(const char *s) {
    size_t start = 0;
    size_t n = strlen(s);
    while (start < n && isspace((unsigned char)s[start])) start++;
    size_t len = n - start;
    char *out = (char *)malloc(len + 1);
` + oomCheck + `    memcpy(out, s + start, len);
    out[len] = '\0';
    return (const char *)out;
}`,

	"trim_end": `static const char *strix_trim_end(const char *s) {
    size_t end = strlen(s);
    while (end > 0 && isspace((unsigned char)s[end - 1])) end--;
    char *out = (char *)malloc(end + 1);
` + oomCheck + `    memcpy(out, s, end);
    out[end] = '\0';
    return (const char *)out;
}`,

	"reverse": `static const char *strix_reverse(const char *s) {
    size_t n = strlen(s);
    char *out = (char *)malloc(n + 1);
` + oomCheck + `    for (size_t i = 0; i < n; i++) out[i] = s[n - 1 - i];
    out[n] = '\0';
    return (const char *)out;
}`,

	"repeat": `static const char *strix_repeat(const char *s, int32_t count) {
    size_t n = strlen(s);
    if (count < 0) count = 0;
    size_t total = n * (size_t)count;
    char *out = (char *)malloc(total + 1);
` + oomCheck + `    for (int32_t i = 0; i < count; i++) memcpy(out + n * (size_t)i, s, n);
    out[total] = '\0';
    return (const char *)out;
}`,

	"starts_with": `static inline bool strix_starts_with(const char *s, const char *prefix) {
    return strncmp(s, prefix, strlen(prefix)) == 0;
}`,

	"ends_with": `static inline bool strix_ends_with(const char *s, const char *suffix) {
    size_t ls = strlen(s);
    size_t lf = strlen(suffix);
    if (lf > ls) return false;
    return strcmp(s + ls - lf, suffix) == 0;
}`,

	"index_of": `static inline int32_t strix_index_of(const char *s, const char *part) {
    const char *p = strstr(s, part);
    if (p == NULL) return -1;
    return (int32_t)(p - s);
}`,

	"last_index_of": `static inline int32_t strix_last_index_of(const char *s, const char *part) {
    size_t ls = strlen(s);
    size_t lp = strlen(part);
    if (lp == 0) return (int32_t)ls;
    if (lp > ls) return -1;
    size_t i = ls - lp + 1;
    while (i > 0) {
        i--;
        if (strncmp(s + i, part, lp) == 0) return (int32_t)i;
    }
    return -1;
}`,

	"in_i32": `static inline bool strix_in_i32(int32_t x, const int32_t *items, int32_t n) {
    for (int32_t i = 0; i < n; i++) if (items[i] == x) return true;
    return false;
}`,

	"in_i64": `static inline bool strix_in_i64(int64_t x, const int64_t *items, int32_t n) {
    for (int32_t i = 0; i < n; i++) if (items[i] == x) return true;
    return false;
}`,

	"in_f64": `static inline bool strix_in_f64(double x, const double *items, int32_t n) {
    for (int32_t i = 0; i < n; i++) if (items[i] == x) return true;
    return false;
}`,

	"in_bool": `static inline bool strix_in_bool(bool x, const bool *items, int32_t n) {
    for (int32_t i = 0; i < n; i++) if (items[i] == x) return true;
    return false;
}`,

	"in_str": `static inline bool strix_in_str(const char *x, const char *const *items, int32_t n) {
    for (int32_t i = 0; i < n; i++) if (strcmp(items[i], x) == 0) return true;
    return false;
}`,

	"read_line": `// Reads one line from the keyboard input. At end of input it returns "".
static const char *strix_read_line(void) {
    char buf[4096];
    if (fgets(buf, sizeof buf, stdin) == NULL) return "";
    size_t n = strlen(buf);
    while (n > 0 && (buf[n - 1] == '\n' || buf[n - 1] == '\r')) buf[--n] = '\0';
    char *out = (char *)malloc(n + 1);
` + oomCheck + `    memcpy(out, buf, n + 1);
    return (const char *)out;
}`,

	"read_int": `static int32_t strix_read_int(void) {
    char buf[64];
    if (fgets(buf, sizeof buf, stdin) == NULL) return 0;
    return (int32_t)strtol(buf, NULL, 10);
}`,

	"read_f64": `static double strix_read_f64(void) {
    char buf[64];
    if (fgets(buf, sizeof buf, stdin) == NULL) return 0.0;
    return strtod(buf, NULL);
}`,

	"char_at": `static const char *strix_char_at(const char *s, int32_t i) {
    size_t n = strlen(s);
    if (i < 0 || (size_t)i >= n) return "";
    char *out = (char *)malloc(2);
` + oomCheck + `    out[0] = s[(size_t)i];
    out[1] = '\0';
    return (const char *)out;
}`,

	"substr": `static const char *strix_substr(const char *s, int32_t start, int32_t count) {
    int64_t n = (int64_t)strlen(s);
    if (start < 0) start = 0;
    if (count < 0) count = 0;
    if ((int64_t)start >= n) return "";
    int64_t end = (int64_t)start + (int64_t)count;
    if (end > n) end = n;
    size_t len = (size_t)(end - (int64_t)start);
    char *out = (char *)malloc(len + 1);
` + oomCheck + `    memcpy(out, s + start, len);
    out[len] = '\0';
    return (const char *)out;
}`,

	"ord": `static inline int32_t strix_ord(const char *s) {
    return s[0] == '\0' ? 0 : (int32_t)(unsigned char)s[0];
}`,

	"chr": `static const char *strix_chr(int32_t n) {
    if (n < 0 || n > 255) return "";
    char *out = (char *)malloc(2);
` + oomCheck + `    out[0] = (char)n;
    out[1] = '\0';
    return (const char *)out;
}`,

	"parse_int": `static int32_t strix_parse_int(const char *s) {
    long long v = strtoll(s, NULL, 10);
    if (v > 2147483647LL) return 2147483647;
    if (v < -2147483648LL) return -2147483648;
    return (int32_t)v;
}`,

	"parse_long": `static int64_t strix_parse_long(const char *s) {
    return (int64_t)strtoll(s, NULL, 10);
}`,

	"parse_float": `static inline double strix_parse_float(const char *s) {
    const char *p = s;
    char buf[64];
    size_t n = 0;
    while (*p == ' ' || *p == '\t' || *p == '\n' || *p == '\r' || *p == '\f' || *p == '\v') p++;
    if (*p == '+' || *p == '-') { if (n < 63) buf[n++] = *p; p++; }
    int digits = 0;
    while (*p >= '0' && *p <= '9') { if (n < 63) { buf[n++] = *p; digits++; } p++; }
    if (*p == '.') {
        if (n < 63) buf[n++] = *p;
        p++;
        while (*p >= '0' && *p <= '9') { if (n < 63) { buf[n++] = *p; digits++; } p++; }
    }
    if (digits == 0) return 0.0;
    if (*p == 'e' || *p == 'E') {
        const char *q = p + 1;
        if (*q == '+' || *q == '-') q++;
        if (*q >= '0' && *q <= '9') {
            if (n < 63) buf[n++] = *p;
            p++;
            if (*p == '+' || *p == '-') { if (n < 63) buf[n++] = *p; p++; }
            while (*p >= '0' && *p <= '9') { if (n < 63) buf[n++] = *p; p++; }
        }
    }
    buf[n] = '\0';
    return strtod(buf, NULL);
}`,

	"args": `// Command-line arguments (v8.0): arg_count() and arg_at(i), 0-based.
static int strix_argc_value = 0;
static char **strix_argv_value = NULL;
static void strix_args_init(int argc, char **argv) {
    strix_argc_value = argc;
    strix_argv_value = argv;
}
static inline int32_t strix_arg_count(void) {
    return strix_argc_value > 1 ? (int32_t)(strix_argc_value - 1) : 0;
}
static inline const char *strix_arg_at(int32_t i) {
    if (strix_argv_value == NULL || strix_argc_value < 2 || i < 0 || i >= strix_argc_value - 1) return "";
    return strix_argv_value[i + 1];
}`,

	"files": `// Files and environment (v8.0). A missing file reads as ""; memory is not freed.
static __attribute__((unused)) const char *strix_read_file(const char *path) {
    FILE *f = fopen(path, "rb");
    if (f == NULL) return "";
    if (fseek(f, 0, SEEK_END) != 0) { fclose(f); return ""; }
    long n = ftell(f);
    if (n < 0) { fclose(f); return ""; }
    rewind(f);
    char *out = (char *)malloc((size_t)n + 1);
    if (out == NULL) { fclose(f); fputs("error: out of memory\n", stderr); exit(1); }
    size_t got = fread(out, 1, (size_t)n, f);
    out[got] = '\0';
    fclose(f);
    return (const char *)out;
}
static __attribute__((unused)) bool strix_write_file_mode(const char *path, const char *text, const char *mode) {
    FILE *f = fopen(path, mode);
    if (f == NULL) return false;
    size_t n = strlen(text);
    bool ok = fwrite(text, 1, n, f) == n;
    if (fclose(f) != 0) ok = false;
    return ok;
}
static __attribute__((unused)) bool strix_write_file(const char *path, const char *text) {
    return strix_write_file_mode(path, text, "wb");
}
static __attribute__((unused)) bool strix_append_file(const char *path, const char *text) {
    return strix_write_file_mode(path, text, "ab");
}
static __attribute__((unused)) bool strix_file_exists(const char *path) {
    struct stat st;
    if (stat(path, &st) != 0) return false;
    return (st.st_mode & S_IFMT) == S_IFREG;
}
static __attribute__((unused)) bool strix_remove_file(const char *path) {
    return remove(path) == 0;
}
static __attribute__((unused)) bool strix_make_dir(const char *path) {
#ifdef _WIN32
    return _mkdir(path) == 0;
#else
    return mkdir(path, 0755) == 0;
#endif
}
static __attribute__((unused)) const char *strix_env(const char *name) {
    const char *v = getenv(name);
    return v == NULL ? "" : v;
}
static __attribute__((unused)) int64_t strix_file_size(const char *path) {
#ifdef _WIN32
    struct _stat64 st;
    if (_stat64(path, &st) != 0) return -1;
#else
    struct stat st;
    if (stat(path, &st) != 0) return -1;
#endif
    if ((st.st_mode & S_IFMT) != S_IFREG) return -1;
    return (int64_t)st.st_size;
}
static __attribute__((unused)) const char *strix_current_dir(void) {
    char buf[4096];
#ifdef _WIN32
    if (_getcwd(buf, (int)sizeof buf) == NULL) return "";
#else
    if (getcwd(buf, sizeof buf) == NULL) return "";
#endif
    size_t n = strlen(buf) + 1;
    char *out = (char *)malloc(n);
    if (out == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
    memcpy(out, buf, n);
    return (const char *)out;
}
static __attribute__((unused)) const char *strix_path_join(const char *a, const char *b) {
    size_t la = (a == NULL) ? 0 : strlen(a);
    size_t lb = (b == NULL) ? 0 : strlen(b);
    if (la == 0) return (b == NULL) ? "" : b;
    if (lb == 0) return a;
    size_t skip = 0;
    while (skip < lb && (b[skip] == '/' || b[skip] == '\\')) skip++;
    if (skip == lb) return a;
    bool a_sep = a[la - 1] == '/' || a[la - 1] == '\\';
    size_t tail = lb - skip;
    char *out = (char *)malloc(la + (a_sep ? 0 : 1) + tail + 1);
    if (out == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
    memcpy(out, a, la);
    size_t at = la;
    if (!a_sep) out[at++] = '/';
    memcpy(out + at, b + skip, tail + 1);
    return (const char *)out;
}
static __attribute__((unused)) bool strix_remove_dir(const char *path) {
#ifdef _WIN32
    return _rmdir(path) == 0;
#else
    return rmdir(path) == 0;
#endif
}
static __attribute__((unused)) bool strix_dir_exists(const char *path) {
    if (path == NULL || path[0] == '\0') return false;
    struct stat st;
    if (stat(path, &st) != 0) return false;
    return (st.st_mode & S_IFMT) == S_IFDIR;
}
static __attribute__((unused)) bool strix_same_regular_file(const char *src, const char *dst) {
    if (strcmp(src, dst) != 0) return false;
    struct stat st;
    return stat(src, &st) == 0 && (st.st_mode & S_IFMT) == S_IFREG;
}
static __attribute__((unused)) bool strix_copy_path(const char *src, const char *dst) {
    if (strcmp(src, dst) == 0) return strix_same_regular_file(src, dst);
    FILE *in = fopen(src, "rb");
    if (in == NULL) return false;
    FILE *out = fopen(dst, "wb");
    if (out == NULL) { fclose(in); return false; }
    char buf[4096];
    size_t n;
    bool ok = true;
    while ((n = fread(buf, 1, sizeof buf, in)) > 0) {
        if (fwrite(buf, 1, n, out) != n) { ok = false; break; }
    }
    if (ferror(in)) ok = false;
    if (fclose(out) != 0) ok = false;
    fclose(in);
    if (!ok) remove(dst);
    return ok;
}
static __attribute__((unused)) bool strix_move_path(const char *src, const char *dst) {
    if (strcmp(src, dst) == 0) return strix_same_regular_file(src, dst);
    if (rename(src, dst) == 0) return true;
    if (!strix_copy_path(src, dst)) return false;
    if (remove(src) != 0) return false;
    return true;
}
static __attribute__((unused)) const char *strix_path_name(const char *path) {
    size_t end = (path == NULL) ? 0 : strlen(path);
    while (end > 0 && (path[end - 1] == '/' || path[end - 1] == '\\')) end--;
    if (end == 0) return "";
    size_t start = end;
    while (start > 0 && path[start - 1] != '/' && path[start - 1] != '\\') start--;
    size_t n = end - start;
    char *out = (char *)malloc(n + 1);
    if (out == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
    memcpy(out, path + start, n);
    out[n] = '\0';
    return (const char *)out;
}
static __attribute__((unused)) const char *strix_path_folder(const char *path) {
    size_t end = (path == NULL) ? 0 : strlen(path);
    while (end > 0 && (path[end - 1] == '/' || path[end - 1] == '\\')) end--;
    while (end > 0 && path[end - 1] != '/' && path[end - 1] != '\\') end--;
    while (end > 0 && (path[end - 1] == '/' || path[end - 1] == '\\')) end--;
    if (end == 0) {
        if (path != NULL && strlen(path) > 0 && (path[0] == '/' || path[0] == '\\')) return "/";
        return "";
    }
    char *out = (char *)malloc(end + 1);
    if (out == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
    memcpy(out, path, end);
    out[end] = '\0';
    return (const char *)out;
}
static __attribute__((unused)) const char *strix_path_extension(const char *path) {
    const char *base = strix_path_name(path);
    size_t n = strlen(base);
    size_t i = n;
    while (i > 1) {
        i--;
        if (base[i] == '.') return base + i;
    }
    return "";
}`,

	"dirs": `// Folder listing (v9.0): names sorted and joined by newline. Memory is not freed.
static __attribute__((unused)) int strix_dir_name_cmp(const void *a, const void *b) {
    return strcmp(*(const char *const *)a, *(const char *const *)b);
}
static __attribute__((unused)) const char *strix_read_dir(const char *path) {
    if (path == NULL || path[0] == '\0') path = ".";
    char **names = NULL;
    size_t count = 0, cap = 0;
#ifdef _WIN32
    size_t plen = strlen(path);
    bool need_sep = plen > 0 && path[plen - 1] != '/' && path[plen - 1] != '\\';
    char *pattern = (char *)malloc(plen + (need_sep ? 2 : 1) + 1);
    if (pattern == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
    memcpy(pattern, path, plen);
    if (need_sep) pattern[plen++] = '\\';
    pattern[plen++] = '*';
    pattern[plen] = '\0';
    WIN32_FIND_DATAA fd;
    HANDLE h = FindFirstFileA(pattern, &fd);
    free(pattern);
    if (h == INVALID_HANDLE_VALUE) return "";
    do {
        if (strcmp(fd.cFileName, ".") == 0 || strcmp(fd.cFileName, "..") == 0) continue;
        if (count == cap) {
            size_t ncap = cap == 0 ? 16 : cap * 2;
            char **grown = (char **)realloc(names, ncap * sizeof(char *));
            if (grown == NULL) { FindClose(h); fputs("error: out of memory\n", stderr); exit(1); }
            names = grown;
            cap = ncap;
        }
        size_t len = strlen(fd.cFileName);
        char *copy = (char *)malloc(len + 1);
        if (copy == NULL) { FindClose(h); fputs("error: out of memory\n", stderr); exit(1); }
        memcpy(copy, fd.cFileName, len + 1);
        names[count++] = copy;
    } while (FindNextFileA(h, &fd));
    FindClose(h);
#else
    DIR *d = opendir(path);
    if (d == NULL) return "";
    struct dirent *entry;
    while ((entry = readdir(d)) != NULL) {
        if (strcmp(entry->d_name, ".") == 0 || strcmp(entry->d_name, "..") == 0) continue;
        if (count == cap) {
            size_t ncap = cap == 0 ? 16 : cap * 2;
            char **grown = (char **)realloc(names, ncap * sizeof(char *));
            if (grown == NULL) { closedir(d); fputs("error: out of memory\n", stderr); exit(1); }
            names = grown;
            cap = ncap;
        }
        size_t len = strlen(entry->d_name);
        char *copy = (char *)malloc(len + 1);
        if (copy == NULL) { closedir(d); fputs("error: out of memory\n", stderr); exit(1); }
        memcpy(copy, entry->d_name, len + 1);
        names[count++] = copy;
    }
    closedir(d);
#endif
    if (count == 0) { free(names); return ""; }
    qsort(names, count, sizeof(char *), strix_dir_name_cmp);
    size_t total = 0;
    for (size_t i = 0; i < count; i++) total += strlen(names[i]) + 1;
    char *out = (char *)malloc(total);
    if (out == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
    size_t at = 0;
    for (size_t i = 0; i < count; i++) {
        if (i > 0) out[at++] = '\n';
        size_t len = strlen(names[i]);
        memcpy(out + at, names[i], len);
        at += len;
        free(names[i]);
    }
    out[at] = '\0';
    free(names);
    return (const char *)out;
}`,

	"time": `// Time and sleep (v9.0): Unix time in seconds/milliseconds, sleep in milliseconds.
static __attribute__((unused)) int64_t strix_time_now(void) {
    return (int64_t)time(NULL);
}
static __attribute__((unused)) int64_t strix_time_ms(void) {
#ifdef _WIN32
    FILETIME ft;
    GetSystemTimeAsFileTime(&ft);
    ULARGE_INTEGER t;
    t.LowPart = ft.dwLowDateTime;
    t.HighPart = ft.dwHighDateTime;
    return (int64_t)((t.QuadPart - 116444736000000000ULL) / 10000ULL);
#else
    struct timeval tv;
    gettimeofday(&tv, NULL);
    return (int64_t)tv.tv_sec * 1000 + (int64_t)(tv.tv_usec / 1000);
#endif
}
static __attribute__((unused)) void strix_sleep_ms(int32_t ms) {
    if (ms <= 0) return;
#ifdef _WIN32
    Sleep((DWORD)ms);
#else
    while (ms > 0) {
        int32_t chunk = ms > 1000 ? 1000 : ms;
        usleep((unsigned int)chunk * 1000u);
        ms -= chunk;
    }
#endif
}`,

	"random": `// Pseudo-random numbers (v9.0): xorshift64* with a 64-bit state.
static uint64_t strix_rand_state = 0;
static __attribute__((unused)) void strix_random_seed(int32_t seed) {
    strix_rand_state = (uint64_t)(uint32_t)seed;
    if (strix_rand_state == 0) strix_rand_state = 0x9E3779B97F4A7C15ULL;
}
static __attribute__((unused)) uint32_t strix_rand_next(void) {
    if (strix_rand_state == 0) strix_random_seed((int32_t)time(NULL));
    uint64_t x = strix_rand_state;
    x ^= x >> 12;
    x ^= x << 25;
    x ^= x >> 27;
    strix_rand_state = x;
    return (uint32_t)((x * 2685821657736338717ULL) >> 32);
}
static __attribute__((unused)) int32_t strix_random(void) {
    return (int32_t)(strix_rand_next() & 0x7fffffffU);
}
static __attribute__((unused)) int32_t strix_random_int(int32_t lo, int32_t hi) {
    if (lo >= hi) return lo;
    uint64_t span = (uint64_t)((int64_t)hi - (int64_t)lo) + 1ULL;
    return (int32_t)((int64_t)lo + (int64_t)((uint64_t)strix_rand_next() % span));
}
static __attribute__((unused)) double strix_random_float(double lo, double hi) {
    if (!(hi > lo)) return lo;
    double u = (double)strix_rand_next() / 4294967296.0;
    return lo + (hi - lo) * u;
}`,

	"strings2": `// More text helpers (v9.0): replace, count, split, and padding. Memory is not freed.
static __attribute__((unused)) const char *strix_copy_text(const char *s) {
    size_t n = strlen(s) + 1;
    char *out = (char *)malloc(n);
    if (out == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
    memcpy(out, s, n);
    return (const char *)out;
}
static __attribute__((unused)) const char *strix_slice(const char *s, int32_t start, int32_t end, bool has_start, bool has_end) {
    int32_t n = (int32_t)strlen(s);
    if (!has_start) start = 0;
    if (!has_end) end = n;
    if (start < 0) start = 0;
    if (end < 0) end = 0;
    if (start > n) start = n;
    if (end > n) end = n;
    if (end <= start) return "";
    size_t len = (size_t)(end - start);
    char *out = (char *)malloc(len + 1);
    if (out == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
    memcpy(out, s + start, len);
    out[len] = '\0';
    return (const char *)out;
}
static __attribute__((unused)) const char *strix_replace(const char *s, const char *old, const char *repl) {
    size_t ls = strlen(s), lo = strlen(old), lr = strlen(repl);
    if (lo == 0) return strix_copy_text(s);
    size_t count = 0;
    const char *p = s;
    while ((p = strstr(p, old)) != NULL) { count++; p += lo; }
    size_t total = ls;
    if (lr >= lo) total += count * (lr - lo);
    else total -= count * (lo - lr);
    char *out = (char *)malloc(total + 1);
    if (out == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
    char *o = out;
    p = s;
    for (;;) {
        const char *hit = strstr(p, old);
        if (hit == NULL) break;
        size_t piece = (size_t)(hit - p);
        memcpy(o, p, piece);
        o += piece;
        memcpy(o, repl, lr);
        o += lr;
        p = hit + lo;
    }
    size_t rest = strlen(p);
    memcpy(o, p, rest + 1);
    return (const char *)out;
}
static __attribute__((unused)) int32_t strix_count(const char *s, const char *part) {
    size_t n = strlen(part);
    if (n == 0) return 0;
    int32_t count = 0;
    const char *p = s;
    while ((p = strstr(p, part)) != NULL) { count++; p += n; }
    return count;
}
static __attribute__((unused)) int32_t strix_split_count(const char *s, const char *sep) {
    size_t n = strlen(sep);
    if (n == 0) return 1;
    return strix_count(s, sep) + 1;
}
static __attribute__((unused)) const char *strix_split_get(const char *s, const char *sep, int32_t index) {
    if (index < 0) return "";
    size_t n = strlen(sep);
    if (n == 0) return index == 0 ? strix_copy_text(s) : "";
    const char *start = s;
    for (int32_t i = 0; i < index; i++) {
        const char *hit = strstr(start, sep);
        if (hit == NULL) return "";
        start = hit + n;
    }
    const char *hit = strstr(start, sep);
    size_t len = hit == NULL ? strlen(start) : (size_t)(hit - start);
    char *out = (char *)malloc(len + 1);
    if (out == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
    memcpy(out, start, len);
    out[len] = '\0';
    return (const char *)out;
}
static __attribute__((unused)) const char *strix_pad_side(const char *s, int32_t width, const char *fill, bool left) {
    size_t ls = strlen(s), lf = strlen(fill);
    if (width <= (int32_t)ls || lf == 0) return strix_copy_text(s);
    size_t pad = (size_t)width - ls;
    char *out = (char *)malloc((size_t)width + 1);
    if (out == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
    if (left) {
        for (size_t i = 0; i < pad; i++) out[i] = fill[i % lf];
        memcpy(out + pad, s, ls);
    } else {
        memcpy(out, s, ls);
        for (size_t i = 0; i < pad; i++) out[ls + i] = fill[i % lf];
    }
    out[width] = '\0';
    return (const char *)out;
}
static __attribute__((unused)) const char *strix_pad_start(const char *s, int32_t width, const char *fill) {
    return strix_pad_side(s, width, fill, true);
}
static __attribute__((unused)) const char *strix_pad_end(const char *s, int32_t width, const char *fill) {
    return strix_pad_side(s, width, fill, false);
}
static __attribute__((unused)) const char *strix_replace_once(const char *s, const char *old, const char *repl) {
    const char *hit = strstr(s, old);
    size_t lo = strlen(old);
    if (hit == NULL || lo == 0) return strix_copy_text(s);
    size_t lr = strlen(repl), before = (size_t)(hit - s), after = strlen(hit + lo);
    char *out = (char *)malloc(before + lr + after + 1);
    if (out == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
    memcpy(out, s, before);
    memcpy(out + before, repl, lr);
    memcpy(out + before + lr, hit + lo, after + 1);
    return (const char *)out;
}
static __attribute__((unused)) const char *strix_cap_first(const char *s) {
    size_t n = strlen(s);
    char *out = (char *)malloc(n + 1);
    if (out == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
    for (size_t i = 0; i < n; i++) out[i] = (char)(i == 0 ? toupper((unsigned char)s[i]) : tolower((unsigned char)s[i]));
    out[n] = '\0';
    return (const char *)out;
}`,

	"url": `// URL percent-encoding (v9.0). Spaces encode as %20; decode turns + into space.
static __attribute__((unused)) bool strix_url_plain(unsigned char c) {
    return (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '-' || c == '_' || c == '.' || c == '~';
}
static __attribute__((unused)) const char *strix_url_escape(const char *s) {
    static const char hex[] = "0123456789ABCDEF";
    size_t n = strlen(s);
    char *out = (char *)malloc(n * 3 + 1);
    if (out == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
    size_t o = 0;
    for (size_t i = 0; i < n; i++) {
        unsigned char c = (unsigned char)s[i];
        if (strix_url_plain(c)) {
            out[o++] = (char)c;
        } else {
            out[o++] = '%';
            out[o++] = hex[c >> 4];
            out[o++] = hex[c & 15];
        }
    }
    out[o] = '\0';
    return (const char *)out;
}
static __attribute__((unused)) int strix_hex_digit(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}
static __attribute__((unused)) const char *strix_url_unescape(const char *s) {
    size_t n = strlen(s);
    char *out = (char *)malloc(n + 1);
    if (out == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
    size_t o = 0;
    for (size_t i = 0; i < n; i++) {
        if (s[i] == '+') {
            out[o++] = ' ';
        } else if (s[i] == '%' && i + 2 < n) {
            int hi = strix_hex_digit(s[i + 1]);
            int lo = strix_hex_digit(s[i + 2]);
            if (hi >= 0 && lo >= 0) {
                out[o++] = (char)((hi << 4) | lo);
                i += 2;
            } else {
                out[o++] = s[i];
            }
        } else {
            out[o++] = s[i];
        }
    }
    out[o] = '\0';
    return (const char *)out;
}`,

	"arrays": `// Array helpers (v9.0): join text items, sum numbers, and sort in place.
static __attribute__((unused)) const char *strix_join(const char *const *items, int32_t n, const char *sep) {
    if (n <= 0) return "";
    size_t ls = strlen(sep);
    size_t total = ls * (size_t)(n - 1);
    for (int32_t i = 0; i < n; i++) total += strlen(items[i]);
    char *out = (char *)malloc(total + 1);
    if (out == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
    size_t at = 0;
    for (int32_t i = 0; i < n; i++) {
        if (i > 0) { memcpy(out + at, sep, ls); at += ls; }
        size_t len = strlen(items[i]);
        memcpy(out + at, items[i], len);
        at += len;
    }
    out[at] = '\0';
    return (const char *)out;
}
static __attribute__((unused)) int32_t strix_sum_i32(const int32_t *items, int32_t n) {
    int32_t total = 0;
    for (int32_t i = 0; i < n; i++) total += items[i];
    return total;
}
static __attribute__((unused)) int64_t strix_sum_i64(const int64_t *items, int32_t n) {
    int64_t total = 0;
    for (int32_t i = 0; i < n; i++) total += items[i];
    return total;
}
static __attribute__((unused)) double strix_sum_f64(const double *items, int32_t n) {
    double total = 0.0;
    for (int32_t i = 0; i < n; i++) total += items[i];
    return total;
}
static __attribute__((unused)) int strix_cmp_i32(const void *a, const void *b) {
    int32_t x = *(const int32_t *)a;
    int32_t y = *(const int32_t *)b;
    return (x > y) - (x < y);
}
static __attribute__((unused)) int strix_cmp_i64(const void *a, const void *b) {
    int64_t x = *(const int64_t *)a;
    int64_t y = *(const int64_t *)b;
    return (x > y) - (x < y);
}
static __attribute__((unused)) int strix_cmp_f64(const void *a, const void *b) {
    double x = *(const double *)a;
    double y = *(const double *)b;
    return (x > y) - (x < y);
}
static __attribute__((unused)) int strix_cmp_str(const void *a, const void *b) {
    const char *x = *(const char *const *)a;
    const char *y = *(const char *const *)b;
    return strcmp(x, y);
}
static __attribute__((unused)) void strix_sort_i32(int32_t *items, int32_t n) { qsort(items, (size_t)n, sizeof(int32_t), strix_cmp_i32); }
static __attribute__((unused)) void strix_sort_i64(int64_t *items, int32_t n) { qsort(items, (size_t)n, sizeof(int64_t), strix_cmp_i64); }
static __attribute__((unused)) void strix_sort_f64(double *items, int32_t n) { qsort(items, (size_t)n, sizeof(double), strix_cmp_f64); }
static __attribute__((unused)) void strix_sort_str(const char **items, int32_t n) { qsort(items, (size_t)n, sizeof(const char *), strix_cmp_str); }`,

	"http": `// HTTP and HTTPS client (v8.0). Uses WinHTTP on Windows; other systems get a stub.
static int32_t strix_http_status_value = 0;
static char strix_http_error_text[256] = "";
#ifdef _WIN32
static __attribute__((unused)) void strix_http_fail(const char *what) {
    snprintf(strix_http_error_text, sizeof strix_http_error_text, "%s failed (Windows error %lu)", what, (unsigned long)GetLastError());
}
static __attribute__((unused)) wchar_t *strix_http_wide(const char *s) {
    int n = MultiByteToWideChar(CP_UTF8, 0, s, -1, NULL, 0);
    if (n <= 0) return NULL;
    wchar_t *w = (wchar_t *)malloc((size_t)n * sizeof(wchar_t));
    if (w == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
    if (MultiByteToWideChar(CP_UTF8, 0, s, -1, w, n) <= 0) { free(w); return NULL; }
    return w;
}
static __attribute__((unused)) const char *strix_http_request(const char *method, const char *url, const char *body, const char *content_type) {
    strix_http_status_value = 0;
    strix_http_error_text[0] = '\0';
    wchar_t *wurl = strix_http_wide(url);
    if (wurl == NULL) {
        snprintf(strix_http_error_text, sizeof strix_http_error_text, "bad URL");
        return "";
    }
    URL_COMPONENTS uc;
    memset(&uc, 0, sizeof uc);
    uc.dwStructSize = sizeof uc;
    uc.dwSchemeLength = (DWORD)-1;
    uc.dwHostNameLength = (DWORD)-1;
    uc.dwUrlPathLength = (DWORD)-1;
    uc.dwExtraInfoLength = (DWORD)-1;
    if (!WinHttpCrackUrl(wurl, 0, 0, &uc)) {
        free(wurl);
        strix_http_fail("URL parse");
        return "";
    }
    if (uc.nScheme != INTERNET_SCHEME_HTTP && uc.nScheme != INTERNET_SCHEME_HTTPS) {
        free(wurl);
        snprintf(strix_http_error_text, sizeof strix_http_error_text, "only http:// and https:// URLs are supported");
        return "";
    }
    if (uc.dwHostNameLength == 0 || uc.dwHostNameLength >= 256) {
        free(wurl);
        snprintf(strix_http_error_text, sizeof strix_http_error_text, "host name is missing or too long");
        return "";
    }
    wchar_t host[256];
    memcpy(host, uc.lpszHostName, (size_t)uc.dwHostNameLength * sizeof(wchar_t));
    host[uc.dwHostNameLength] = L'\0';
    wchar_t path[2048];
    size_t plen = 0;
    if (uc.dwUrlPathLength == 0) path[plen++] = L'/';
    if ((size_t)uc.dwUrlPathLength + (size_t)uc.dwExtraInfoLength + plen >= 2048) {
        free(wurl);
        snprintf(strix_http_error_text, sizeof strix_http_error_text, "URL path is too long");
        return "";
    }
    if (uc.dwUrlPathLength > 0) {
        memcpy(path + plen, uc.lpszUrlPath, (size_t)uc.dwUrlPathLength * sizeof(wchar_t));
        plen += (size_t)uc.dwUrlPathLength;
    }
    if (uc.dwExtraInfoLength > 0) {
        memcpy(path + plen, uc.lpszExtraInfo, (size_t)uc.dwExtraInfoLength * sizeof(wchar_t));
        plen += (size_t)uc.dwExtraInfoLength;
    }
    path[plen] = L'\0';
    wchar_t *wmethod = strix_http_wide(method);
    if (wmethod == NULL) {
        free(wurl);
        snprintf(strix_http_error_text, sizeof strix_http_error_text, "bad HTTP method");
        return "";
    }
    HINTERNET hSession = NULL, hConnect = NULL, hRequest = NULL;
    char *out = NULL;
    const char *result = "";
    hSession = WinHttpOpen(L"Strix/15.0", WINHTTP_ACCESS_TYPE_DEFAULT_PROXY, WINHTTP_NO_PROXY_NAME, WINHTTP_NO_PROXY_BYPASS, 0);
    if (hSession == NULL) { strix_http_fail("WinHttpOpen"); goto done; }
    WinHttpSetTimeouts(hSession, 5000, 5000, 10000, 20000);
    hConnect = WinHttpConnect(hSession, host, uc.nPort, 0);
    if (hConnect == NULL) { strix_http_fail("WinHttpConnect"); goto done; }
    DWORD flags = (uc.nScheme == INTERNET_SCHEME_HTTPS) ? WINHTTP_FLAG_SECURE : 0;
    hRequest = WinHttpOpenRequest(hConnect, wmethod, path, NULL, WINHTTP_NO_REFERER, WINHTTP_DEFAULT_ACCEPT_TYPES, flags);
    if (hRequest == NULL) { strix_http_fail("WinHttpOpenRequest"); goto done; }
    wchar_t wheaders[512];
    wheaders[0] = L'\0';
    if (content_type != NULL && content_type[0] != '\0') {
        wchar_t *wct = strix_http_wide(content_type);
        if (wct != NULL) {
            if (wcslen(wct) < 480) {
                wcscpy(wheaders, L"Content-Type: ");
                wcscat(wheaders, wct);
                wcscat(wheaders, L"\r\n");
            }
            free(wct);
        }
    }
    DWORD bodyLen = (body != NULL) ? (DWORD)strlen(body) : 0;
    LPVOID bodyPtr = (bodyLen > 0) ? (LPVOID)body : WINHTTP_NO_REQUEST_DATA;
    BOOL ok = WinHttpSendRequest(hRequest,
        wheaders[0] != L'\0' ? wheaders : WINHTTP_NO_ADDITIONAL_HEADERS,
        wheaders[0] != L'\0' ? (DWORD)-1L : 0,
        bodyPtr, bodyLen, bodyLen, 0);
    if (!ok) { strix_http_fail("WinHttpSendRequest"); goto done; }
    if (!WinHttpReceiveResponse(hRequest, NULL)) { strix_http_fail("WinHttpReceiveResponse"); goto done; }
    DWORD status = 0;
    DWORD statusSize = (DWORD)sizeof status;
    if (!WinHttpQueryHeaders(hRequest, WINHTTP_QUERY_STATUS_CODE | WINHTTP_QUERY_FLAG_NUMBER, WINHTTP_HEADER_NAME_BY_INDEX, &status, &statusSize, WINHTTP_NO_HEADER_INDEX)) {
        strix_http_fail("WinHttpQueryHeaders");
        goto done;
    }
    size_t cap = 4096, len = 0;
    out = (char *)malloc(cap);
    if (out == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
    for (;;) {
        DWORD avail = 0;
        if (!WinHttpQueryDataAvailable(hRequest, &avail)) {
            strix_http_fail("WinHttpQueryDataAvailable");
            free(out);
            out = NULL;
            goto done;
        }
        if (avail == 0) break;
        if (len + (size_t)avail + 1 > cap) {
            size_t ncap = cap * 2;
            while (ncap < len + (size_t)avail + 1) ncap *= 2;
            char *grown = (char *)realloc(out, ncap);
            if (grown == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
            out = grown;
            cap = ncap;
        }
        DWORD got = 0;
        if (!WinHttpReadData(hRequest, out + len, avail, &got)) {
            strix_http_fail("WinHttpReadData");
            free(out);
            out = NULL;
            goto done;
        }
        len += (size_t)got;
        if (got == 0) break;
    }
    out[len] = '\0';
    strix_http_status_value = (int32_t)status;
    result = out;
done:
    if (hRequest != NULL) WinHttpCloseHandle(hRequest);
    if (hConnect != NULL) WinHttpCloseHandle(hConnect);
    if (hSession != NULL) WinHttpCloseHandle(hSession);
    free(wmethod);
    free(wurl);
    return result;
}
#else
static __attribute__((unused)) const char *strix_http_request(const char *method, const char *url, const char *body, const char *content_type) {
    (void)method;
    (void)url;
    (void)body;
    (void)content_type;
    strix_http_status_value = 0;
    snprintf(strix_http_error_text, sizeof strix_http_error_text, "HTTP is only supported on Windows in this build");
    return "";
}
#endif
static __attribute__((unused)) const char *strix_http_get(const char *url) {
    return strix_http_request("GET", url, NULL, NULL);
}
static __attribute__((unused)) const char *strix_http_post(const char *url, const char *body, const char *content_type) {
    return strix_http_request("POST", url, body, content_type);
}
static inline int32_t strix_http_status(void) { return strix_http_status_value; }
static inline const char *strix_http_error(void) { return strix_http_error_text; }`,

	"gui": `// Small window kit (v8.0). Uses Win32 on Windows; other systems get stubs.
#ifdef _WIN32
#define STRIX_GUI_MAX 256
static HWND strix_gui_window = NULL;
static HWND strix_gui_widgets[256];
static int32_t strix_gui_ids[256];
static int strix_gui_count = 0;
static int32_t strix_gui_next_id = 100;
static int32_t strix_gui_result = -1;
static int strix_gui_done = 0;
static __attribute__((unused)) LRESULT CALLBACK strix_gui_proc(HWND hwnd, UINT msg, WPARAM wparam, LPARAM lparam) {
    switch (msg) {
    case WM_COMMAND:
        if (HIWORD(wparam) == BN_CLICKED) {
            strix_gui_result = (int32_t)LOWORD(wparam);
            strix_gui_done = 1;
            return 0;
        }
        break;
    case WM_CLOSE:
        strix_gui_result = 0;
        strix_gui_done = 1;
        DestroyWindow(hwnd);
        return 0;
    case WM_DESTROY:
        strix_gui_window = NULL;
        strix_gui_done = 1;
        return 0;
    }
    return DefWindowProcA(hwnd, msg, wparam, lparam);
}
static __attribute__((unused)) bool strix_gui_open(const char *title, int32_t width, int32_t height) {
    if (strix_gui_window != NULL) return true;
    HINSTANCE inst = GetModuleHandleA(NULL);
    static bool registered = false;
    if (!registered) {
        WNDCLASSA wc;
        memset(&wc, 0, sizeof wc);
        wc.lpfnWndProc = strix_gui_proc;
        wc.hInstance = inst;
        wc.hCursor = LoadCursor(NULL, IDC_ARROW);
        wc.hbrBackground = (HBRUSH)(COLOR_WINDOW + 1);
        wc.lpszClassName = "StrixWindow";
        if (!RegisterClassA(&wc)) return false;
        registered = true;
    }
    if (width < 160) width = 160;
    if (height < 100) height = 100;
    strix_gui_count = 0;
    strix_gui_next_id = 100;
    strix_gui_window = CreateWindowExA(0, "StrixWindow", title, WS_OVERLAPPEDWINDOW, CW_USEDEFAULT, CW_USEDEFAULT, width + 16, height + 39, NULL, NULL, inst, NULL);
    if (strix_gui_window == NULL) return false;
    ShowWindow(strix_gui_window, SW_SHOW);
    UpdateWindow(strix_gui_window);
    return true;
}
static __attribute__((unused)) int32_t strix_gui_add(const char *cls, const char *text, DWORD style, int32_t x, int32_t y, int32_t w, int32_t h) {
    if (strix_gui_window == NULL || strix_gui_count >= STRIX_GUI_MAX) return 0;
    int32_t id = strix_gui_next_id++;
    HWND hw = CreateWindowExA(0, cls, text, WS_CHILD | WS_VISIBLE | style, x, y, w, h, strix_gui_window, (HMENU)(intptr_t)id, GetModuleHandleA(NULL), NULL);
    if (hw == NULL) return 0;
    SendMessageA(hw, WM_SETFONT, (WPARAM)GetStockObject(DEFAULT_GUI_FONT), TRUE);
    strix_gui_ids[strix_gui_count] = id;
    strix_gui_widgets[strix_gui_count] = hw;
    strix_gui_count++;
    return id;
}
static __attribute__((unused)) HWND strix_gui_find(int32_t id) {
    for (int i = 0; i < strix_gui_count; i++) {
        if (strix_gui_ids[i] == id) return strix_gui_widgets[i];
    }
    return NULL;
}
static __attribute__((unused)) int32_t strix_gui_label(int32_t x, int32_t y, const char *text) {
    return strix_gui_add("STATIC", text, SS_LEFT, x, y, 320, 22);
}
static __attribute__((unused)) int32_t strix_gui_button(int32_t x, int32_t y, int32_t w, int32_t h, const char *text) {
    return strix_gui_add("BUTTON", text, BS_PUSHBUTTON | WS_TABSTOP, x, y, w, h);
}
static __attribute__((unused)) int32_t strix_gui_entry(int32_t x, int32_t y, int32_t w, const char *text) {
    return strix_gui_add("EDIT", text, WS_BORDER | ES_LEFT | ES_AUTOHSCROLL, x, y, w, 24);
}
static __attribute__((unused)) bool strix_gui_set_text(int32_t id, const char *text) {
    HWND hw = strix_gui_find(id);
    if (hw == NULL) return false;
    return SetWindowTextA(hw, text) != 0;
}
static __attribute__((unused)) const char *strix_gui_text(int32_t id) {
    HWND hw = strix_gui_find(id);
    if (hw == NULL) return "";
    int n = GetWindowTextLengthA(hw);
    if (n < 0) n = 0;
    char *out = (char *)malloc((size_t)n + 1);
    if (out == NULL) { fputs("error: out of memory\n", stderr); exit(1); }
    GetWindowTextA(hw, out, n + 1);
    out[n] = '\0';
    return (const char *)out;
}
static __attribute__((unused)) int32_t strix_gui_wait(void) {
    if (strix_gui_window == NULL) return -1;
    strix_gui_result = -1;
    strix_gui_done = 0;
    MSG msg;
    while (!strix_gui_done) {
        BOOL got = GetMessageA(&msg, NULL, 0, 0);
        if (got <= 0) break;
        TranslateMessage(&msg);
        DispatchMessageA(&msg);
    }
    return strix_gui_result;
}
static __attribute__((unused)) void strix_gui_close(void) {
    if (strix_gui_window != NULL) DestroyWindow(strix_gui_window);
    strix_gui_window = NULL;
    strix_gui_count = 0;
    /* Discard any leftover message (for example an outside WM_QUIT) so a later window starts clean. */
    MSG msg;
    while (PeekMessageA(&msg, NULL, 0, 0, PM_REMOVE)) { }
}
#else
static __attribute__((unused)) bool strix_gui_open(const char *title, int32_t width, int32_t height) {
    (void)title;
    (void)width;
    (void)height;
    return false;
}
static __attribute__((unused)) int32_t strix_gui_label(int32_t x, int32_t y, const char *text) {
    (void)x;
    (void)y;
    (void)text;
    return 0;
}
static __attribute__((unused)) int32_t strix_gui_button(int32_t x, int32_t y, int32_t w, int32_t h, const char *text) {
    (void)x;
    (void)y;
    (void)w;
    (void)h;
    (void)text;
    return 0;
}
static __attribute__((unused)) int32_t strix_gui_entry(int32_t x, int32_t y, int32_t w, const char *text) {
    (void)x;
    (void)y;
    (void)w;
    (void)text;
    return 0;
}
static __attribute__((unused)) bool strix_gui_set_text(int32_t id, const char *text) {
    (void)id;
    (void)text;
    return false;
}
static __attribute__((unused)) const char *strix_gui_text(int32_t id) {
    (void)id;
    return "";
}
static __attribute__((unused)) int32_t strix_gui_wait(void) { return -1; }
static __attribute__((unused)) void strix_gui_close(void) {}
#endif`,

	"min_i32": `static inline int32_t strix_min_i32(int32_t a, int32_t b) { return a < b ? a : b; }`,
	"min_i64": `static inline int64_t strix_min_i64(int64_t a, int64_t b) { return a < b ? a : b; }`,
	"min_f64": `static inline double strix_min_f64(double a, double b) { return a < b ? a : b; }`,
	"max_i32": `static inline int32_t strix_max_i32(int32_t a, int32_t b) { return a > b ? a : b; }`,
	"max_i64": `static inline int64_t strix_max_i64(int64_t a, int64_t b) { return a > b ? a : b; }`,
	"max_f64": `static inline double strix_max_f64(double a, double b) { return a > b ? a : b; }`,
}

// helperText returns the C helper functions the body used.
func (g *Generator) helperText() string {
	var sb strings.Builder
	for _, h := range helperOrder {
		if g.used[h] {
			sb.WriteString(helperDefs[h])
			sb.WriteString("\n")
		}
	}
	return sb.String()
}

func (g *Generator) line(format string, args ...any) {
	if format != "" {
		g.body.WriteString(strings.Repeat("    ", g.indent))
		fmt.Fprintf(&g.body, format, args...)
	}
	g.body.WriteByte('\n')
}

func (g *Generator) blank() { g.body.WriteByte('\n') }

func (g *Generator) pushScope() {
	g.scopes = append(g.scopes, map[string]ast.Type{})
}

func (g *Generator) popScope() {
	g.scopes = g.scopes[:len(g.scopes)-1]
}

func (g *Generator) declare(name string, t ast.Type) {
	if len(g.scopes) > 0 {
		g.scopes[len(g.scopes)-1][name] = t
	}
}

func (g *Generator) lookupType(name string) ast.Type {
	for i := len(g.scopes) - 1; i >= 0; i-- {
		if t, ok := g.scopes[i][name]; ok {
			return t
		}
	}
	return ast.InvalidType
}

// cName gives a name that is safe in C. Normal names stay as they are.
func cName(name string) string {
	if reservedNames[name] {
		return name + "_st"
	}
	return name
}

func cType(t ast.Type) string {
	switch t.Kind {
	case ast.TypeI32:
		return "int32_t"
	case ast.TypeI64:
		return "int64_t"
	case ast.TypeF64:
		return "double"
	case ast.TypeBool:
		return "bool"
	case ast.TypeStr:
		return "const char *"
	case ast.TypeVoid:
		return "void"
	case ast.TypeStruct:
		return cName(t.Name)
	}
	return "int32_t"
}

func (g *Generator) signature(fn *ast.FnDecl) string {
	var params []string
	for _, p := range fn.Params {
		params = append(params, cType(p.Type)+" "+cName(p.Name))
	}
	if len(params) == 0 {
		params = []string{"void"}
	}
	// Library functions are static so gcc can inline used ones and drop the
	// rest. The unused attribute keeps -Wunused-function quiet for a library
	// that exports more functions than the program calls.
	linkage := "static "
	if fn.Display != "" {
		linkage = "static __attribute__((unused)) "
	}
	return fmt.Sprintf("%s%s %s(%s)", linkage, cType(fn.RetType), cName(fn.Name), strings.Join(params, ", "))
}

func (g *Generator) stmts(stmts []ast.Stmt) {
	for _, st := range stmts {
		g.stmt(st)
	}
}

func (g *Generator) stmt(st ast.Stmt) {
	switch s := st.(type) {
	case *ast.DeclStmt:
		g.declStmt(s)

	case *ast.AssignStmt:
		g.assignStmt(s)

	case *ast.IfStmt:
		g.ifStmt(s)

	case *ast.WhileStmt:
		g.line("while (%s) {", g.expr(s.Cond, 0))
		g.indent++
		g.pushScope()
		g.stmts(s.Body.Stmts)
		g.popScope()
		g.indent--
		g.line("}")

	case *ast.ForRangeStmt:
		g.forRangeStmt(s)

	case *ast.ForEachStmt:
		g.forEachStmt(s)

	case *ast.SwitchStmt:
		g.switchStmt(s)

	case *ast.BreakStmt:
		g.line("break;")

	case *ast.ContinueStmt:
		g.line("continue;")

	case *ast.ReturnStmt:
		if s.Value == nil {
			g.line("return;")
		} else {
			g.line("return %s;", g.expr(s.Value, 0))
		}

	case *ast.PrintStmt:
		g.printStmt(s)

	case *ast.BlockStmt:
		g.line("{")
		g.indent++
		g.pushScope()
		g.stmts(s.Stmts)
		g.popScope()
		g.indent--
		g.line("}")

	case *ast.ExprStmt:
		g.line("%s;", g.expr(s.X, 0))
	}
}

// emitDecl writes a variable declaration with its value.
func (g *Generator) emitDecl(name string, t ast.Type, value ast.Expr) {
	if t.Kind == ast.TypeArray && t.Elem != nil {
		init := g.expr(value, 0)
		if lit, ok := value.(*ast.ArrayLitExpr); ok {
			init = g.arrayBraceList(lit, *t.Elem)
		}
		g.line("%s %s[%d] = %s;", cType(*t.Elem), name, t.Len, init)
		return
	}
	g.line("%s %s = %s;", cType(t), name, g.expr(value, 0))
}

func (g *Generator) declStmt(s *ast.DeclStmt) {
	vt := g.typeOf(s.Value)
	declType := vt
	if s.Type.Kind != ast.TypeInvalid && s.Type.Kind != ast.TypeArray {
		declType = s.Type
	}
	g.emitDecl(cName(s.Name), declType, s.Value)
	g.declare(s.Name, declType)
}

func (g *Generator) assignStmt(s *ast.AssignStmt) {
	if id, ok := s.Target.(*ast.IdentExpr); ok {
		if g.lookupType(id.Name).Kind == ast.TypeInvalid {
			// Python-style declaration: `x = value` with a new name.
			t := g.typeOf(s.Value)
			g.emitDecl(cName(id.Name), t, s.Value)
			g.declare(id.Name, t)
			return
		}
	}
	target := g.expr(s.Target, 0)
	if s.Op == "+=" && g.typeOf(s.Target).Kind == ast.TypeStr {
		g.need("concat")
		g.line("%s = strix_str_concat(%s, %s);", target, target, g.expr(s.Value, 0))
		return
	}
	g.line("%s %s %s;", target, s.Op, g.expr(s.Value, 0))
}

func (g *Generator) ifStmt(s *ast.IfStmt) {
	g.line("if (%s) {", g.expr(s.Cond, 0))
	g.indent++
	g.pushScope()
	g.stmts(s.Then.Stmts)
	g.popScope()
	g.indent--

	els := s.Else
	for els != nil {
		switch e := els.(type) {
		case *ast.IfStmt:
			g.line("} else if (%s) {", g.expr(e.Cond, 0))
			g.indent++
			g.pushScope()
			g.stmts(e.Then.Stmts)
			g.popScope()
			g.indent--
			els = e.Else
		case *ast.BlockStmt:
			g.line("} else {")
			g.indent++
			g.pushScope()
			g.stmts(e.Stmts)
			g.popScope()
			g.indent--
			els = nil
		default:
			els = nil
		}
	}
	g.line("}")
}

// forRangeStmt writes `for i in start..end { ... }`. The start and end values
// are stored once in temp variables, so changing a variable inside the loop
// does not change the loop bounds. With `step`, the step is stored once too,
// and the condition follows its sign: a positive step counts up, a negative
// step counts down.
func (g *Generator) forRangeStmt(s *ast.ForRangeStmt) {
	name := cName(s.Var)
	cmp, negCmp := "<", ">"
	if s.Inclusive {
		cmp, negCmp = "<=", ">="
	}
	body := func() {
		g.indent++
		g.pushScope()
		g.declare(s.Var, ast.I32Type)
		g.stmts(s.Body.Stmts)
		g.popScope()
		g.indent--
		g.line("}")
	}
	n := g.tmp
	g.tmp++
	start := fmt.Sprintf("__start%d", n)
	end := fmt.Sprintf("__end%d", n)
	g.line("{")
	g.indent++
	g.line("int32_t %s = %s;", start, g.expr(s.Start, 0))
	g.line("int32_t %s = %s;", end, g.expr(s.End, 0))
	if s.Step == nil {
		g.line("for (int32_t %s = %s; %s %s %s; %s++) {", name, start, name, cmp, end, name)
	} else {
		step := fmt.Sprintf("__step%d", n)
		g.line("int32_t %s = %s;", step, g.expr(s.Step, 0))
		g.line("for (int32_t %s = %s; (%s > 0 ? %s %s %s : %s %s %s); %s += %s) {",
			name, start, step, name, cmp, end, name, negCmp, end, name, step)
	}
	body()
	g.indent--
	g.line("}")
}

// forEachStmt turns `for x in items { ... }` into an index loop over the array.
func (g *Generator) forEachStmt(s *ast.ForEachStmt) {
	it := g.typeOf(s.Iter)
	elem := ast.I32Type
	if it.Kind == ast.TypeArray && it.Elem != nil {
		elem = *it.Elem
	}
	n := it.Len
	if n < 0 {
		n = 0
	}
	idx := fmt.Sprintf("__i%d", g.tmp)
	g.tmp++
	base := g.postfixBase(s.Iter)
	g.line("for (int32_t %s = 0; %s < %d; %s++) {", idx, idx, n, idx)
	g.indent++
	g.pushScope()
	g.line("%s %s = %s[%s];", cType(elem), cName(s.Var), base, idx)
	g.declare(s.Var, elem)
	g.stmts(s.Body.Stmts)
	g.popScope()
	g.indent--
	g.line("}")
}

// switchStmt writes `switch value { case ... { ... } else { ... } }` as an
// if / else if chain. The value is stored once in a temp variable, so it is
// evaluated only one time. Cases do not fall through.
func (g *Generator) switchStmt(s *ast.SwitchStmt) {
	if len(s.Cases) == 0 {
		// No cases: the value is still evaluated, then the else block runs.
		g.line("(void)(%s);", g.expr(s.Value, 0))
		if s.Else != nil {
			g.line("{")
			g.indent++
			g.pushScope()
			g.stmts(s.Else.Stmts)
			g.popScope()
			g.indent--
			g.line("}")
		}
		return
	}
	n := g.tmp
	g.tmp++
	v := fmt.Sprintf("__sw%d", n)
	t := g.typeOf(s.Value)
	isStr := t.Kind == ast.TypeStr
	g.line("{")
	g.indent++
	g.line("%s %s = %s;", cType(t), v, g.expr(s.Value, 0))
	for i, cs := range s.Cases {
		var conds []string
		for _, val := range cs.Values {
			ve := g.expr(val, 0)
			if isStr {
				conds = append(conds, "strcmp("+v+", "+ve+") == 0")
			} else {
				conds = append(conds, v+" == "+ve)
			}
		}
		for _, r := range cs.Ranges {
			lo := g.expr(r.Lo, 0)
			hi := g.expr(r.Hi, 0)
			cmp := " < "
			if r.Inclusive {
				cmp = " <= "
			}
			conds = append(conds, "("+v+" >= "+lo+" && "+v+cmp+hi+")")
		}
		if i == 0 {
			g.line("if (%s) {", strings.Join(conds, " || "))
		} else {
			g.line("} else if (%s) {", strings.Join(conds, " || "))
		}
		g.indent++
		g.pushScope()
		g.stmts(cs.Body.Stmts)
		g.popScope()
		g.indent--
	}
	if s.Else != nil {
		g.line("} else {")
		g.indent++
		g.pushScope()
		g.stmts(s.Else.Stmts)
		g.popScope()
		g.indent--
	}
	g.line("}")
	g.indent--
	g.line("}")
}

// printStmt turns `print("a {x}")` and `print(a, b)` into one printf call.
// The parser puts a space part between arguments.
func (g *Generator) printStmt(s *ast.PrintStmt) {
	fmtBody := ""
	var args []string
	for _, part := range s.Parts {
		if part.Expr == nil {
			fmtBody += escapePrintf(part.Text)
			continue
		}
		switch g.typeOf(part.Expr).Kind {
		case ast.TypeF64:
			fmtBody += "%g"
			args = append(args, g.expr(part.Expr, 0))
		case ast.TypeI64:
			fmtBody += "%lld"
			args = append(args, "(long long)("+g.expr(part.Expr, 0)+")")
		case ast.TypeBool:
			fmtBody += "%s"
			args = append(args, "("+g.expr(part.Expr, 0)+` ? "true" : "false")`)
		case ast.TypeStr:
			fmtBody += "%s"
			args = append(args, g.expr(part.Expr, 0))
		default:
			fmtBody += "%d"
			args = append(args, g.expr(part.Expr, 0))
		}
	}
	fmtBody += `\n`
	if len(args) == 0 {
		g.line(`printf("%s");`, fmtBody)
	} else {
		g.line(`printf("%s", %s);`, fmtBody, strings.Join(args, ", "))
	}
}

// escapePrintf makes literal text safe inside a printf format string:
// quotes and backslashes are escaped, and `%` is doubled.
func escapePrintf(text string) string {
	return escapeC(text, true)
}

// quoteCString returns a C string literal for text (with quotes).
func quoteCString(text string) string {
	return `"` + escapeC(text, false) + `"`
}

func escapeC(text string, doublePercent bool) string {
	var sb strings.Builder
	for _, r := range text {
		switch r {
		case '\\':
			sb.WriteString(`\\`)
		case '"':
			sb.WriteString(`\"`)
		case '\n':
			sb.WriteString(`\n`)
		case '\t':
			sb.WriteString(`\t`)
		case '\r':
			sb.WriteString(`\r`)
		case '%':
			if doublePercent {
				sb.WriteString(`%%`)
			} else {
				sb.WriteRune('%')
			}
		default:
			if r < 32 || r == 127 {
				fmt.Fprintf(&sb, `\%03o`, r)
			} else {
				sb.WriteRune(r)
			}
		}
	}
	return sb.String()
}

// typeOf finds the type of an expression in the generated code. The checker
// already proved the program is well typed; this drives C types for
// declarations, printing, and helpers.
func (g *Generator) typeOf(e ast.Expr) ast.Type {
	switch x := e.(type) {
	case *ast.IntLitExpr:
		if x.Value > 2147483647 {
			return ast.I64Type
		}
		return ast.I32Type
	case *ast.FloatLitExpr:
		return ast.F64Type
	case *ast.BoolLitExpr:
		return ast.BoolType
	case *ast.StringLitExpr:
		return ast.StrType
	case *ast.IdentExpr:
		return g.lookupType(x.Name)
	case *ast.UnaryExpr:
		if x.Op == "!" {
			return ast.BoolType
		}
		return g.typeOf(x.X)
	case *ast.BinaryExpr:
		switch x.Op {
		case "==", "!=", "<", "<=", ">", ">=", "&&", "||", "in":
			return ast.BoolType
		case "+":
			lt := g.typeOf(x.Left)
			if lt.Kind == ast.TypeStr {
				return ast.StrType
			}
			return lt
		}
		return g.typeOf(x.Left)
	case *ast.CondExpr:
		tt := g.typeOf(x.Then)
		et := g.typeOf(x.Else)
		if tt.Kind == ast.TypeI32 && et.Kind == ast.TypeI64 {
			return et
		}
		if tt.Kind == ast.TypeI64 && et.Kind == ast.TypeI32 {
			return tt
		}
		if tt.Kind != ast.TypeInvalid {
			return tt
		}
		return et
	case *ast.CastExpr:
		return x.Type
	case *ast.IndexExpr:
		t := g.typeOf(x.X)
		if t.Kind == ast.TypeStr {
			return ast.StrType
		}
		if t.Kind == ast.TypeArray && t.Elem != nil {
			return *t.Elem
		}
		return ast.InvalidType
	case *ast.SliceExpr:
		if g.typeOf(x.X).Kind == ast.TypeStr {
			return ast.StrType
		}
		return ast.InvalidType
	case *ast.FieldExpr:
		bt := g.typeOf(x.X)
		if bt.Kind == ast.TypeStruct {
			if si := g.structs[bt.Name]; si != nil {
				if ft, ok := si.types[x.Field]; ok {
					return ft
				}
			}
		}
		if x.Field == "len" && (bt.Kind == ast.TypeArray || bt.Kind == ast.TypeStr) {
			return ast.I32Type
		}
		return ast.InvalidType
	case *ast.ArrayLitExpr:
		// Item type: the first non-literal item, or `i64` when an integer
		// literal does not fit in `i32`, or `i32` when all items are literals.
		elem := ast.I32Type
		for _, el := range x.Elems {
			if lit, ok := el.(*ast.IntLitExpr); ok {
				if lit.Value > 2147483647 {
					elem = ast.I64Type
					break
				}
				continue
			}
			elem = g.typeOf(el)
			break
		}
		return ast.ArrayOf(elem, len(x.Elems))
	case *ast.StructLitExpr:
		return ast.NamedType(x.TypeName)
	case *ast.CallExpr:
		if fn, ok := g.funcs[x.Name]; ok {
			return fn.RetType
		}
		switch x.Name {
		case "abs":
			if len(x.Args) > 0 {
				return g.typeOf(x.Args[0])
			}
		case "sqrt", "floor", "ceil", "round", "sin", "cos", "tan", "log", "log2", "log10", "exp", "pow", "atan", "asin", "acos", "sinh", "cosh", "tanh", "degrees", "radians", "atan2", "trunc", "cbrt", "log1p", "expm1", "fmod", "fmin", "fmax", "copysign", "random_float", "asinh", "acosh", "atanh", "dist", "logn":
			return ast.F64Type
		case "min", "max":
			// An integer literal next to an i64 value makes the result i64,
			// so both arguments must be checked (see checkBuiltin).
			if len(x.Args) == 2 {
				a, b := g.typeOf(x.Args[0]), g.typeOf(x.Args[1])
				if a.Kind == ast.TypeI64 || b.Kind == ast.TypeI64 {
					return ast.I64Type
				}
				if a.Kind == ast.TypeF64 || b.Kind == ast.TypeF64 {
					return ast.F64Type
				}
				return a
			}
			if len(x.Args) == 1 {
				return g.typeOf(x.Args[0])
			}
		case "upper", "lower", "trim", "trim_start", "trim_end", "reverse", "repeat", "str", "read_line", "char_at", "substr", "chr", "replace_once", "cap_first":
			return ast.StrType
		case "contains", "starts_with", "ends_with":
			return ast.BoolType
		case "index_of", "last_index_of", "len", "read_int", "ord", "parse_int":
			return ast.I32Type
		case "read_f64", "parse_float":
			return ast.F64Type
		case "exit":
			return ast.VoidType
		case "sum":
			if len(x.Args) == 1 {
				at := g.typeOf(x.Args[0])
				if at.Kind == ast.TypeArray && at.Elem != nil {
					return *at.Elem
				}
			}
		case "arg_at", "read_file", "env", "http_get", "http_post", "http_error", "gui_text":
			return ast.StrType
		case "read_dir", "current_dir", "path_join", "path_name", "path_folder", "path_extension", "url_escape", "url_unescape", "replace", "split_get", "pad_start", "pad_end", "join_text":
			return ast.StrType
		case "arg_count", "http_status", "gui_label", "gui_button", "gui_entry", "gui_wait":
			return ast.I32Type
		case "random", "random_int", "count", "split_count":
			return ast.I32Type
		case "time_now", "time_ms", "file_size", "parse_long":
			return ast.I64Type
		case "write_file", "append_file", "file_exists", "remove_file", "make_dir", "dir_exists", "copy_path", "move_path", "gui_open", "gui_set_text":
			return ast.BoolType
		case "remove_dir":
			return ast.BoolType
		case "gui_close", "sleep_ms", "random_seed", "sort":
			return ast.VoidType
		}
	}
	return ast.InvalidType
}

func cPrec(op string) int {
	switch op {
	case "||":
		return precOr
	case "&&":
		return precAnd
	case "|":
		return precBOr
	case "^":
		return precBXor
	case "&":
		return precBAnd
	case "==", "!=":
		return precEq
	case "<", "<=", ">", ">=":
		return precRel
	case "<<", ">>":
		return precShift
	case "+", "-":
		return precAdd
	case "*", "/", "%":
		return precMul
	}
	return precAtom
}

// postfixBase renders the base of `.field` or `[index]`, with parentheses when
// the base is not already a simple name, call, or postfix expression.
func (g *Generator) postfixBase(e ast.Expr) string {
	switch e.(type) {
	case *ast.IdentExpr, *ast.FieldExpr, *ast.IndexExpr, *ast.CallExpr, *ast.ArrayLitExpr, *ast.StructLitExpr:
		return g.expr(e, 0)
	}
	return "(" + g.expr(e, 0) + ")"
}

// arrayBraceList writes `{a, b, c}` for an array declaration initializer.
func (g *Generator) arrayBraceList(x *ast.ArrayLitExpr, elem ast.Type) string {
	if len(x.Elems) == 0 {
		return "{0}"
	}
	var parts []string
	for _, el := range x.Elems {
		parts = append(parts, g.expr(el, 0))
	}
	return "{" + strings.Join(parts, ", ") + "}"
}

// toStrExpr renders an expression as a `const char *` value. It is used by
// `str(x)` and by `{expr}` parts of a string value.
func (g *Generator) toStrExpr(e ast.Expr) string {
	switch g.typeOf(e).Kind {
	case ast.TypeStr:
		return g.expr(e, 0)
	case ast.TypeBool:
		return "(" + g.expr(e, 0) + ` ? "true" : "false")`
	case ast.TypeI64:
		g.need("fmt")
		return `strix_str_format("%lld", (long long)(` + g.expr(e, 0) + `))`
	case ast.TypeF64:
		g.need("fmt")
		return `strix_str_format("%g", ` + g.expr(e, 0) + `)`
	default:
		g.need("fmt")
		return `strix_str_format("%d", ` + g.expr(e, 0) + `)`
	}
}

// interpString builds a string value with `{expr}` parts at run time.
func (g *Generator) interpString(parts []ast.PrintPart) string {
	var pieces []string
	for _, part := range parts {
		if part.Expr == nil {
			if part.Text != "" {
				pieces = append(pieces, quoteCString(part.Text))
			}
			continue
		}
		pieces = append(pieces, g.toStrExpr(part.Expr))
	}
	if len(pieces) == 0 {
		return `""`
	}
	out := pieces[0]
	for _, pc := range pieces[1:] {
		g.need("concat")
		out = "strix_str_concat(" + out + ", " + pc + ")"
	}
	return out
}

// expr renders an expression. parentPrec is the precedence of the parent; the
// result is wrapped in parentheses when it binds weaker than the parent.
func (g *Generator) expr(e ast.Expr, parentPrec int) string {
	wrap := func(s string, own int) string {
		if own < parentPrec {
			return "(" + s + ")"
		}
		return s
	}
	switch x := e.(type) {
	case *ast.IntLitExpr:
		return x.Raw
	case *ast.FloatLitExpr:
		return x.Raw
	case *ast.BoolLitExpr:
		if x.Value {
			return "true"
		}
		return "false"
	case *ast.StringLitExpr:
		if x.HasInterp {
			return g.interpString(x.Parts)
		}
		return quoteCString(x.Value)
	case *ast.IdentExpr:
		return cName(x.Name)
	case *ast.UnaryExpr:
		// precUnary+1 makes `-(-x)` and `!!x` safe.
		return wrap(x.Op+g.expr(x.X, precUnary+1), precUnary)
	case *ast.BinaryExpr:
		return g.binary(x, parentPrec)
	case *ast.CondExpr:
		return "(" + g.expr(x.Cond, 0) + " ? " + g.expr(x.Then, 0) + " : " + g.expr(x.Else, 0) + ")"
	case *ast.CastExpr:
		return fmt.Sprintf("(%s)(%s)", cType(x.Type), g.expr(x.X, 0))
	case *ast.IndexExpr:
		if g.typeOf(x.X).Kind == ast.TypeStr {
			g.need("char_at")
			return "strix_char_at(" + g.expr(x.X, 0) + ", " + g.expr(x.Index, 0) + ")"
		}
		return g.postfixBase(x.X) + "[" + g.expr(x.Index, 0) + "]"
	case *ast.SliceExpr:
		g.need("strings2")
		start, end := "0", "0"
		hasStart, hasEnd := "false", "false"
		if x.Start != nil {
			start = g.expr(x.Start, 0)
			hasStart = "true"
		}
		if x.End != nil {
			end = g.expr(x.End, 0)
			hasEnd = "true"
		}
		return "strix_slice(" + g.expr(x.X, 0) + ", " + start + ", " + end + ", " + hasStart + ", " + hasEnd + ")"
	case *ast.FieldExpr:
		return g.field(x)
	case *ast.ArrayLitExpr:
		// Compound literal, for example `(int32_t[]){1, 2, 3}`.
		it := g.typeOf(x)
		elem := ast.I32Type
		if it.Elem != nil {
			elem = *it.Elem
		}
		return fmt.Sprintf("(%s[])%s", cType(elem), g.arrayBraceList(x, elem))
	case *ast.StructLitExpr:
		var parts []string
		for _, f := range x.Fields {
			parts = append(parts, fmt.Sprintf(".%s = %s", cName(f.Name), g.expr(f.Value, 0)))
		}
		return fmt.Sprintf("(%s){ %s }", cName(x.TypeName), strings.Join(parts, ", "))
	case *ast.CallExpr:
		return g.call(x)
	case *ast.BadExpr:
		return "0 /* error */"
	}
	return "0 /* error */"
}

func (g *Generator) binary(x *ast.BinaryExpr, parentPrec int) string {
	wrap := func(s string, own int) string {
		if own < parentPrec {
			return "(" + s + ")"
		}
		return s
	}
	lt := g.typeOf(x.Left)
	// String join: `a + b` becomes a helper call.
	if x.Op == "+" && lt.Kind == ast.TypeStr {
		g.need("concat")
		return wrap("strix_str_concat("+g.expr(x.Left, 0)+", "+g.expr(x.Right, 0)+")", precAtom)
	}
	// String comparisons use strcmp.
	if lt.Kind == ast.TypeStr && (x.Op == "==" || x.Op == "!=" || x.Op == "<" || x.Op == "<=" || x.Op == ">" || x.Op == ">=") {
		own := precEq
		if x.Op != "==" && x.Op != "!=" {
			own = precRel
		}
		return wrap("strcmp("+g.expr(x.Left, 0)+", "+g.expr(x.Right, 0)+") "+x.Op+" 0", own)
	}
	// `x in text` is a substring check: `part in text`.
	if x.Op == "in" {
		rt := g.typeOf(x.Right)
		if rt.Kind == ast.TypeStr {
			return wrap("strstr("+g.expr(x.Right, 0)+", "+g.expr(x.Left, 0)+") != NULL", precEq)
		}
		helper := ""
		elemKind := ast.TypeI32
		if rt.Kind == ast.TypeArray && rt.Elem != nil {
			elemKind = rt.Elem.Kind
		}
		switch elemKind {
		case ast.TypeI32:
			helper = "in_i32"
		case ast.TypeI64:
			helper = "in_i64"
		case ast.TypeF64:
			helper = "in_f64"
		case ast.TypeBool:
			helper = "in_bool"
		case ast.TypeStr:
			helper = "in_str"
		}
		if helper != "" {
			g.need(helper)
			return fmt.Sprintf("strix_%s(%s, %s, %d)", helper, g.expr(x.Left, 0), g.expr(x.Right, 0), rt.Len)
		}
		return "false /* in error */"
	}
	p := cPrec(x.Op)
	lp, rp := p, p+1
	// gcc -Wparentheses warns about `a && b || c`. Wrap `&&` inside `||`.
	if x.Op == "||" {
		if l, ok := x.Left.(*ast.BinaryExpr); ok && l.Op == "&&" {
			lp = precAtom
		}
		if r, ok := x.Right.(*ast.BinaryExpr); ok && r.Op == "&&" {
			rp = precAtom
		}
	}
	// gcc -Wparentheses warns about a comparison used as the operand of
	// another comparison, like `(a < 0) != (b < 0)`. Wrap those children.
	isCmp := func(op string) bool {
		switch op {
		case "==", "!=", "<", "<=", ">", ">=":
			return true
		}
		return false
	}
	// `x in text` also emits a C comparison (`strstr(...) != NULL`), so wrap
	// it as a child of a comparison too.
	cmpChild := func(e ast.Expr) bool {
		b, ok := e.(*ast.BinaryExpr)
		if !ok {
			return false
		}
		if isCmp(b.Op) {
			return true
		}
		return b.Op == "in" && g.typeOf(b.Right).Kind == ast.TypeStr
	}
	if isCmp(x.Op) {
		if cmpChild(x.Left) {
			lp = precAtom
		}
		if cmpChild(x.Right) {
			rp = precAtom
		}
	}
	// gcc -Wparentheses also warns about mixed bitwise and shift operands,
	// like `a + b << c` or `a | b & c`. Wrap a mixed child to keep the C clear.
	if x.Op == "&" || x.Op == "|" || x.Op == "^" || x.Op == "<<" || x.Op == ">>" {
		if l, ok := x.Left.(*ast.BinaryExpr); ok && l.Op != x.Op {
			lp = precAtom
		}
		if r, ok := x.Right.(*ast.BinaryExpr); ok && r.Op != x.Op {
			rp = precAtom
		}
	}
	s := g.expr(x.Left, lp) + " " + x.Op + " " + g.expr(x.Right, rp)
	return wrap(s, p)
}

func (g *Generator) field(x *ast.FieldExpr) string {
	bt := g.typeOf(x.X)
	if x.Field == "len" && bt.Kind != ast.TypeStruct {
		switch bt.Kind {
		case ast.TypeArray:
			return strconv.Itoa(bt.Len)
		case ast.TypeStr:
			return "(int32_t)strlen(" + g.expr(x.X, 0) + ")"
		}
	}
	return g.postfixBase(x.X) + "." + cName(x.Field)
}

func (g *Generator) call(x *ast.CallExpr) string {
	if _, ok := g.funcs[x.Name]; ok {
		var args []string
		for _, a := range x.Args {
			args = append(args, g.expr(a, 0))
		}
		return fmt.Sprintf("%s(%s)", cName(x.Name), strings.Join(args, ", "))
	}
	switch x.Name {
	case "abs":
		if len(x.Args) != 1 {
			break
		}
		arg := g.expr(x.Args[0], 0)
		switch g.typeOf(x.Args[0]).Kind {
		case ast.TypeI64:
			return "llabs(" + arg + ")"
		case ast.TypeF64:
			return "fabs(" + arg + ")"
		default:
			return "abs(" + arg + ")"
		}
	case "sqrt", "floor", "ceil", "round", "sin", "cos", "tan", "log", "log2", "log10", "exp", "atan", "asin", "acos", "sinh", "cosh", "tanh", "trunc", "cbrt", "log1p", "expm1", "asinh", "acosh", "atanh":
		if len(x.Args) == 1 {
			return x.Name + "(" + g.expr(x.Args[0], 0) + ")"
		}
	case "degrees":
		if len(x.Args) == 1 {
			return "((" + g.expr(x.Args[0], 0) + ") * 180.0 / 3.141592653589793)"
		}
	case "radians":
		if len(x.Args) == 1 {
			return "((" + g.expr(x.Args[0], 0) + ") * 3.141592653589793 / 180.0)"
		}
	case "pow", "atan2", "fmod", "fmin", "fmax", "copysign":
		if len(x.Args) == 2 {
			return x.Name + "(" + g.expr(x.Args[0], 0) + ", " + g.expr(x.Args[1], 0) + ")"
		}
	case "dist":
		if len(x.Args) == 2 {
			return "hypot(" + g.expr(x.Args[0], 0) + ", " + g.expr(x.Args[1], 0) + ")"
		}
	case "logn":
		if len(x.Args) == 2 {
			return "(log(" + g.expr(x.Args[0], 0) + ") / log(" + g.expr(x.Args[1], 0) + "))"
		}
	case "min", "max":
		if len(x.Args) == 2 {
			// The checker made both sides the same type, but an integer
			// literal next to an i64 value still needs the i64 helper.
			kind := "i32"
			a, b := g.typeOf(x.Args[0]).Kind, g.typeOf(x.Args[1]).Kind
			switch {
			case a == ast.TypeI64 || b == ast.TypeI64:
				kind = "i64"
			case a == ast.TypeF64 || b == ast.TypeF64:
				kind = "f64"
			}
			g.need(x.Name + "_" + kind)
			return fmt.Sprintf("strix_%s_%s(%s, %s)", x.Name, kind, g.expr(x.Args[0], 0), g.expr(x.Args[1], 0))
		}
	case "len":
		if len(x.Args) == 1 {
			t := g.typeOf(x.Args[0])
			if t.Kind == ast.TypeArray {
				return strconv.Itoa(t.Len)
			}
			return "(int32_t)strlen(" + g.expr(x.Args[0], 0) + ")"
		}
	case "str":
		if len(x.Args) == 1 {
			return g.toStrExpr(x.Args[0])
		}
	case "upper", "lower", "trim", "trim_start", "trim_end", "reverse":
		if len(x.Args) == 1 {
			g.need(x.Name)
			return "strix_" + x.Name + "(" + g.expr(x.Args[0], 0) + ")"
		}
	case "cap_first":
		if len(x.Args) == 1 {
			g.need("strings2")
			return "strix_cap_first(" + g.expr(x.Args[0], 0) + ")"
		}
	case "repeat":
		if len(x.Args) == 2 {
			g.need("repeat")
			return "strix_repeat(" + g.expr(x.Args[0], 0) + ", " + g.expr(x.Args[1], 0) + ")"
		}
	case "starts_with", "ends_with", "index_of", "last_index_of":
		if len(x.Args) == 2 {
			g.need(x.Name)
			return "strix_" + x.Name + "(" + g.expr(x.Args[0], 0) + ", " + g.expr(x.Args[1], 0) + ")"
		}
	case "random_float":
		if len(x.Args) == 2 {
			g.need("random")
			return "strix_random_float(" + g.expr(x.Args[0], 0) + ", " + g.expr(x.Args[1], 0) + ")"
		}
	case "dir_exists", "path_name", "path_folder", "path_extension":
		if len(x.Args) == 1 {
			g.need("files")
			return "strix_" + x.Name + "(" + g.expr(x.Args[0], 0) + ")"
		}
	case "copy_path", "move_path":
		if len(x.Args) == 2 {
			g.need("files")
			return "strix_" + x.Name + "(" + g.expr(x.Args[0], 0) + ", " + g.expr(x.Args[1], 0) + ")"
		}
	case "contains":
		if len(x.Args) == 2 {
			// Keep the comparison in parentheses so `!contains(a, b)` and
			// `contains(a, b) == false` work as one value.
			return "(strstr(" + g.expr(x.Args[0], 0) + ", " + g.expr(x.Args[1], 0) + ") != NULL)"
		}
	case "char_at", "substr", "ord", "chr", "parse_int", "parse_long", "parse_float":
		g.need(x.Name)
		var sargs []string
		for _, a := range x.Args {
			sargs = append(sargs, g.expr(a, 0))
		}
		return "strix_" + x.Name + "(" + strings.Join(sargs, ", ") + ")"
	case "read_line", "read_int", "read_f64":
		if len(x.Args) == 0 {
			g.need(x.Name)
			return "strix_" + x.Name + "()"
		}
	case "exit":
		if len(x.Args) == 1 {
			return "exit((int)(" + g.expr(x.Args[0], 0) + "))"
		}
	case "arg_count", "http_status", "http_error", "gui_wait":
		if len(x.Args) == 0 {
			switch x.Name {
			case "arg_count":
				g.need("args")
				return "strix_arg_count()"
			case "http_status":
				g.need("http")
				return "strix_http_status()"
			case "http_error":
				g.need("http")
				return "strix_http_error()"
			case "gui_wait":
				g.need("gui")
				return "strix_gui_wait()"
			}
		}
	case "gui_close":
		if len(x.Args) == 0 {
			g.need("gui")
			return "strix_gui_close()"
		}
	case "arg_at":
		if len(x.Args) == 1 {
			g.need("args")
			return "strix_arg_at(" + g.expr(x.Args[0], 0) + ")"
		}
	case "read_file", "env", "file_exists", "remove_file", "make_dir", "gui_text":
		if len(x.Args) == 1 {
			if x.Name == "gui_text" {
				g.need("gui")
			} else {
				g.need("files")
			}
			return "strix_" + x.Name + "(" + g.expr(x.Args[0], 0) + ")"
		}
	case "write_file", "append_file", "gui_set_text":
		if len(x.Args) == 2 {
			if x.Name == "gui_set_text" {
				g.need("gui")
			} else {
				g.need("files")
			}
			return "strix_" + x.Name + "(" + g.expr(x.Args[0], 0) + ", " + g.expr(x.Args[1], 0) + ")"
		}
	case "http_get":
		if len(x.Args) == 1 {
			g.need("http")
			return "strix_http_get(" + g.expr(x.Args[0], 0) + ")"
		}
	case "http_post":
		if len(x.Args) == 3 {
			g.need("http")
			return "strix_http_post(" + g.expr(x.Args[0], 0) + ", " + g.expr(x.Args[1], 0) + ", " + g.expr(x.Args[2], 0) + ")"
		}
	case "gui_open":
		if len(x.Args) == 3 {
			g.need("gui")
			return "strix_gui_open(" + g.expr(x.Args[0], 0) + ", " + g.expr(x.Args[1], 0) + ", " + g.expr(x.Args[2], 0) + ")"
		}
	case "gui_label":
		if len(x.Args) == 3 {
			g.need("gui")
			return "strix_gui_label(" + g.expr(x.Args[0], 0) + ", " + g.expr(x.Args[1], 0) + ", " + g.expr(x.Args[2], 0) + ")"
		}
	case "gui_button":
		if len(x.Args) == 5 {
			g.need("gui")
			return "strix_gui_button(" + g.expr(x.Args[0], 0) + ", " + g.expr(x.Args[1], 0) + ", " + g.expr(x.Args[2], 0) + ", " + g.expr(x.Args[3], 0) + ", " + g.expr(x.Args[4], 0) + ")"
		}
	case "gui_entry":
		if len(x.Args) == 4 {
			g.need("gui")
			return "strix_gui_entry(" + g.expr(x.Args[0], 0) + ", " + g.expr(x.Args[1], 0) + ", " + g.expr(x.Args[2], 0) + ", " + g.expr(x.Args[3], 0) + ")"
		}
	case "replace", "replace_once":
		if len(x.Args) == 3 {
			g.need("strings2")
			return "strix_" + x.Name + "(" + g.expr(x.Args[0], 0) + ", " + g.expr(x.Args[1], 0) + ", " + g.expr(x.Args[2], 0) + ")"
		}
	case "count", "split_count":
		if len(x.Args) == 2 {
			g.need("strings2")
			name := "strix_count"
			if x.Name == "split_count" {
				name = "strix_split_count"
			}
			return name + "(" + g.expr(x.Args[0], 0) + ", " + g.expr(x.Args[1], 0) + ")"
		}
	case "split_get":
		if len(x.Args) == 3 {
			g.need("strings2")
			return "strix_split_get(" + g.expr(x.Args[0], 0) + ", " + g.expr(x.Args[1], 0) + ", " + g.expr(x.Args[2], 0) + ")"
		}
	case "pad_start", "pad_end":
		if len(x.Args) == 3 {
			g.need("strings2")
			return "strix_" + x.Name + "(" + g.expr(x.Args[0], 0) + ", " + g.expr(x.Args[1], 0) + ", " + g.expr(x.Args[2], 0) + ")"
		}
	case "url_escape", "url_unescape":
		if len(x.Args) == 1 {
			g.need("url")
			return "strix_" + x.Name + "(" + g.expr(x.Args[0], 0) + ")"
		}
	case "read_dir":
		if len(x.Args) == 1 {
			g.need("dirs")
			return "strix_read_dir(" + g.expr(x.Args[0], 0) + ")"
		}
	case "current_dir":
		if len(x.Args) == 0 {
			g.need("files")
			return "strix_current_dir()"
		}
	case "path_join":
		if len(x.Args) == 2 {
			g.need("files")
			return "strix_path_join(" + g.expr(x.Args[0], 0) + ", " + g.expr(x.Args[1], 0) + ")"
		}
	case "file_size", "remove_dir":
		if len(x.Args) == 1 {
			g.need("files")
			return "strix_" + x.Name + "(" + g.expr(x.Args[0], 0) + ")"
		}
	case "time_now", "time_ms":
		if len(x.Args) == 0 {
			g.need("time")
			return "strix_" + x.Name + "()"
		}
	case "sleep_ms":
		if len(x.Args) == 1 {
			g.need("time")
			return "strix_sleep_ms(" + g.expr(x.Args[0], 0) + ")"
		}
	case "random_seed":
		if len(x.Args) == 1 {
			g.need("random")
			return "strix_random_seed(" + g.expr(x.Args[0], 0) + ")"
		}
	case "random":
		if len(x.Args) == 0 {
			g.need("random")
			return "strix_random()"
		}
	case "random_int":
		if len(x.Args) == 2 {
			g.need("random")
			return "strix_random_int(" + g.expr(x.Args[0], 0) + ", " + g.expr(x.Args[1], 0) + ")"
		}
	case "join_text":
		if len(x.Args) == 2 {
			g.need("arrays")
			n := g.typeOf(x.Args[0]).Len
			return fmt.Sprintf("strix_join(%s, %d, %s)", g.expr(x.Args[0], 0), n, g.expr(x.Args[1], 0))
		}
	case "sum":
		if len(x.Args) == 1 {
			at := g.typeOf(x.Args[0])
			if at.Kind == ast.TypeArray && at.Elem != nil {
				kind := "i32"
				switch at.Elem.Kind {
				case ast.TypeI64:
					kind = "i64"
				case ast.TypeF64:
					kind = "f64"
				}
				g.need("arrays")
				return fmt.Sprintf("strix_sum_%s(%s, %d)", kind, g.expr(x.Args[0], 0), at.Len)
			}
		}
	case "sort":
		if len(x.Args) == 1 {
			at := g.typeOf(x.Args[0])
			if at.Kind == ast.TypeArray && at.Elem != nil {
				kind := "i32"
				switch at.Elem.Kind {
				case ast.TypeI64:
					kind = "i64"
				case ast.TypeF64:
					kind = "f64"
				case ast.TypeStr:
					kind = "str"
				}
				g.need("arrays")
				return fmt.Sprintf("strix_sort_%s(%s, %d)", kind, g.expr(x.Args[0], 0), at.Len)
			}
		}
	}
	var args []string
	for _, a := range x.Args {
		args = append(args, g.expr(a, 0))
	}
	return fmt.Sprintf("%s(%s)", cName(x.Name), strings.Join(args, ", "))
}

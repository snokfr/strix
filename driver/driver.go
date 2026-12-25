// Package driver runs the full Strix pipeline: lex, parse, check, and codegen.
// It always runs every stage so all errors are found, even after a failure.
package driver

import (
	"strix/ast"
	"strix/check"
	"strix/codegen"
	"strix/diag"
	"strix/lexer"
	"strix/loader"
	"strix/parser"
)

// Result holds everything a run produced.
type Result struct {
	Tokens   []lexer.Token
	Program  *ast.Program
	Errors   *diag.List
	LexParse bool   // true when lexing or parsing found errors
	CanBuild bool   // true when C could be generated
	C        string // generated C, when CanBuild is true
}

// Run processes one source file. file is the name shown in error messages.
func Run(file, src string) *Result {
	errs := diag.NewList(file, src)

	toks := lexer.Lex(file, src, errs)
	afterLex := errs.Len()
	prog := parser.Parse(file, toks, errs)
	afterParse := errs.Len()
	// Find and load libraries, rename their functions, and resolve
	// `mod.fn(...)` calls before the semantic checks.
	moduleParseBad := loader.Resolve(file, prog, errs)
	check.Check(errs, prog)

	res := &Result{
		Tokens:   toks,
		Program:  prog,
		Errors:   errs,
		LexParse: afterLex > 0 || afterParse > afterLex || moduleParseBad,
	}
	// C can be generated when there were no lex or parse errors and the file
	// has something to build. Checker errors alone still allow a debug build.
	res.CanBuild = !res.LexParse && (len(prog.Structs) > 0 || len(prog.Funcs) > 0 || len(prog.Stmts) > 0)
	if res.CanBuild {
		res.C = codegen.Generate(prog)
	}
	return res
}

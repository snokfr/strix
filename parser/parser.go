// Package parser turns Strix tokens into an AST.
// Statements use recursive descent. Expressions use Pratt parsing.
// The parser never stops at the first error: it records the error, skips to the
// next line or `}`, and keeps parsing so every error in the file is reported.
package parser

import (
	"fmt"
	"strings"

	"strix/ast"
	"strix/diag"
	"strix/lexer"
)

// Parser reads tokens and builds an AST.
type Parser struct {
	file        string
	toks        []lexer.Token
	i           int
	errs        *diag.List
	bad         bool // an error was reported inside the current statement
	noStructLit bool // true in if/while/for headers: `{` starts the block, not a struct value
}

// Parse builds a Program from tokens. toks must end with an EOF token.
func Parse(file string, toks []lexer.Token, errs *diag.List) *ast.Program {
	p := &Parser{file: file, toks: toks, errs: errs}
	return p.parseProgram()
}

func (p *Parser) cur() lexer.Token {
	if p.i >= len(p.toks) {
		return p.toks[len(p.toks)-1]
	}
	return p.toks[p.i]
}

func (p *Parser) peek(n int) lexer.Token {
	j := p.i + n
	if j >= len(p.toks) {
		return p.toks[len(p.toks)-1]
	}
	return p.toks[j]
}

func (p *Parser) at(k lexer.Kind) bool { return p.cur().Kind == k }

// col gives the logical indentation column of a token: one plus the spaces
// before the first code token on its line. Block comments do not change it.
func (p *Parser) col(t lexer.Token) int { return t.Indent + 1 }

func (p *Parser) next() lexer.Token {
	t := p.cur()
	if p.i < len(p.toks)-1 {
		p.i++
	}
	return t
}

func (p *Parser) accept(k lexer.Kind) bool {
	if p.at(k) {
		p.next()
		return true
	}
	return false
}

func (p *Parser) errorAt(tok lexer.Token, code, msg, help string) {
	p.errs.Add(diag.Diag{Code: code, Pos: tok.Pos, Len: tok.Len, Msg: msg, Help: help})
}

// expect consumes a token of kind k, or reports an error.
func (p *Parser) expect(k lexer.Kind, code, msg, help string) (lexer.Token, bool) {
	if p.at(k) {
		return p.next(), true
	}
	p.errorAt(p.cur(), code, msg, help)
	return lexer.Token{}, false
}

// recover skips tokens until the next line or a closing brace, so parsing can
// continue with the next statement.
func (p *Parser) recover() {
	for {
		switch p.cur().Kind {
		case lexer.NEWLINE:
			p.next()
			return
		case lexer.RBRACE, lexer.EOF:
			return
		}
		p.next()
	}
}

func (p *Parser) skipNewlines() {
	for p.at(lexer.NEWLINE) {
		p.next()
	}
}

// endStmt checks that a statement ends at a newline, `}`, or end of file.
// If an expression inside the statement failed, it recovers instead.
func (p *Parser) endStmt() {
	if p.bad {
		p.bad = false
		p.recover()
		return
	}
	switch p.cur().Kind {
	case lexer.NEWLINE:
		p.next()
	case lexer.RBRACE, lexer.EOF:
	default:
		t := p.cur()
		p.errorAt(t, "E0210",
			fmt.Sprintf("unexpected %s after the statement", t.Describe()),
			"a statement ends at the end of the line")
		p.recover()
	}
}

func (p *Parser) parseProgram() *ast.Program {
	prog := &ast.Program{File: p.file}
	p.skipNewlines()
	for !p.at(lexer.EOF) {
		if p.col(p.cur()) > 1 {
			p.errorAt(p.cur(), "E0256", "unexpected indent: a top-level statement must start at the first column",
				"remove the spaces before this line")
		}
		switch p.cur().Kind {
		case lexer.USE:
			if u := p.parseUse(); u != nil {
				prog.Uses = append(prog.Uses, u)
			}
		case lexer.FN, lexer.DEF:
			if fn := p.parseFn(); fn != nil {
				prog.Funcs = append(prog.Funcs, fn)
			}
		case lexer.STRUCT:
			if st := p.parseStruct(); st != nil {
				prog.Structs = append(prog.Structs, st)
			}
		case lexer.RBRACE:
			// A stray `}` at the top level. Report it and skip it so the loop
			// always moves forward.
			p.errorAt(p.cur(), "E0222", "unexpected `}`: there is no open block here",
				"remove the `}`, or add the `{` that it closes")
			p.next()
		default:
			before := p.i
			if st := p.parseStmt(); st != nil {
				prog.Stmts = append(prog.Stmts, st)
			}
			// Safety net: never loop without moving forward.
			if p.i == before && !p.at(lexer.EOF) && !p.at(lexer.NEWLINE) {
				p.next()
			}
		}
		p.skipNewlines()
	}
	return prog
}

// validModuleName reports whether s can be used as a library name in a
// qualified call like `s.helper(...)`.
func validModuleName(s string) bool {
	if s == "" {
		return false
	}
	for i, r := range s {
		ok := r == '_' || (r >= 'a' && r <= 'z') || (r >= 'A' && r <= 'Z') || (i > 0 && r >= '0' && r <= '9')
		if !ok {
			return false
		}
	}
	return true
}

// parseUse parses `use name` (a bundled library) or `use "path.st"` (a
// library file). Library functions are called as `name.fn(...)`.
func (p *Parser) parseUse() *ast.UseDecl {
	u := &ast.UseDecl{Pos: p.next().Pos} // use
	if p.at(lexer.STRING) {
		tok := p.next()
		path := decodeEscapes(tok.Text)
		if strings.ContainsAny(path, "{}") {
			p.errorAt(tok, "E0507", "a library path cannot contain `{` or `}`",
				"write a plain path like `use \"lib/helpers.st\"`")
			p.recover()
			return nil
		}
		base := path
		if i := strings.LastIndexAny(base, "/\\"); i >= 0 {
			base = base[i+1:]
		}
		if !strings.HasSuffix(base, ".st") {
			p.errorAt(tok, "E0507", fmt.Sprintf("library file `%s` must end with `.st`", path),
				"write a library file name like `use \"helpers.st\"`")
			p.recover()
			return nil
		}
		u.IsPath = true
		u.Raw = path
		u.Name = strings.TrimSuffix(base, ".st")
		u.NamePos = tok.Pos
		if !validModuleName(u.Name) {
			p.errorAt(tok, "E0507", fmt.Sprintf("library file name `%s` cannot be a module name", base),
				"use letters, digits, and `_`, and do not start with a digit")
			p.recover()
			return nil
		}
		p.endStmt()
		return u
	}
	name, ok := p.expect(lexer.IDENT, "E0507", "expected a library name after `use`",
		"write `use math` for a bundled library, or `use \"helpers.st\"` for a file")
	if !ok {
		p.recover()
		return nil
	}
	u.Name = name.Text
	u.NamePos = name.Pos
	p.endStmt()
	return u
}

// parseType reads a type: i32, i64, f64, bool, str, [T], or a struct name.
func (p *Parser) parseType() (ast.Type, bool) {
	t := p.cur()
	switch t.Kind {
	case lexer.I32:
		p.next()
		return ast.I32Type, true
	case lexer.I64:
		p.next()
		return ast.I64Type, true
	case lexer.F64:
		p.next()
		return ast.F64Type, true
	case lexer.BOOL:
		p.next()
		return ast.BoolType, true
	case lexer.STR:
		p.next()
		return ast.StrType, true
	case lexer.LBRACKET:
		p.next()
		elem, ok := p.parseType()
		if !ok {
			return ast.InvalidType, false
		}
		if _, ok := p.expect(lexer.RBRACKET, "E0206", "expected `]` after the array item type",
			"write an array type like `[i32]`"); !ok {
			return ast.InvalidType, false
		}
		return ast.ArrayOf(elem, 0), true
	case lexer.IDENT:
		p.next()
		return ast.NamedType(t.Text), true
	}
	p.errorAt(t, "E0206", fmt.Sprintf("expected a type, found %s", t.Describe()),
		"types are `i32`, `i64`, `bool`, `str`, `[T]`, or a struct name")
	// Decimal numbers need no type note, so `f64` is not listed here.
	return ast.InvalidType, false
}

func (p *Parser) parseStruct() *ast.StructDecl {
	st := &ast.StructDecl{Pos: p.next().Pos} // struct
	name, ok := p.expect(lexer.IDENT, "E0251", "expected a struct name after `struct`",
		"write `struct Point { x: i32, y: i32 }`")
	if !ok {
		p.recover()
		return nil
	}
	st.Name = name.Text
	st.NamePos = name.Pos
	if _, ok := p.expect(lexer.LBRACE, "E0251", fmt.Sprintf("expected `{` after the struct name `%s`", st.Name),
		"write `struct Point { x: i32, y: i32 }`"); !ok {
		p.recover()
		return nil
	}
	p.skipNewlines()
	for !p.at(lexer.RBRACE) && !p.at(lexer.EOF) {
		fname, ok := p.expect(lexer.IDENT, "E0252", "expected a field name in the struct",
			"write fields like `x: i32`")
		if !ok {
			p.recover()
			p.skipNewlines()
			continue
		}
		if _, ok := p.expect(lexer.COLON, "E0252", fmt.Sprintf("expected `:` and a type after field `%s`", fname.Text),
			"write fields like `x: i32`"); !ok {
			p.recover()
			p.skipNewlines()
			continue
		}
		typeTok := p.cur()
		ftyp, ok := p.parseType()
		if !ok {
			p.recover()
			p.skipNewlines()
			continue
		}
		st.Fields = append(st.Fields, ast.StructField{Name: fname.Text, NamePos: fname.Pos, Type: ftyp, TypePos: typeTok.Pos})
		if p.accept(lexer.COMMA) {
			p.skipNewlines()
			continue
		}
		if p.at(lexer.NEWLINE) {
			p.skipNewlines()
			continue
		}
		if p.at(lexer.RBRACE) || p.at(lexer.EOF) {
			break
		}
		p.errorAt(p.cur(), "E0253", fmt.Sprintf("expected a newline or `,` after field `%s`", fname.Text),
			"put each field on its own line, or separate fields with commas")
		p.recover()
		p.skipNewlines()
	}
	if p.at(lexer.RBRACE) {
		st.End = p.next().Pos
	} else {
		p.errorAt(p.cur(), "E0254", fmt.Sprintf("unclosed struct `%s`: missing `}`", st.Name),
			"add a `}` to close the struct")
		st.End = p.cur().Pos
	}
	return st
}

// parseFn parses `fn name(a: i32) -> i32 { ... }`, `fn name(a, b):` with an
// indented body and no type notes, and `fn name(a, b): return a + b`.
// `def` is not Strix: it gets a hint to use `fn`, then parses the same way so
// no other errors follow.
func (p *Parser) parseFn() *ast.FnDecl {
	fnTok := p.next() // fn, or def (reported below)
	if fnTok.Kind == lexer.DEF {
		p.errorAt(fnTok, "E0250", "`def` is not Strix; functions use `fn`",
			"write `fn name(...)` instead of `def name(...)`")
	}
	name, ok := p.expect(lexer.IDENT, "E0202", fmt.Sprintf("expected a function name after `%s`", fnTok.Text),
		fmt.Sprintf("write `%s name(...)`", fnTok.Text))
	if !ok {
		p.recover()
		return nil
	}
	fn := &ast.FnDecl{Pos: fnTok.Pos, Name: name.Text, NamePos: name.Pos, RetType: ast.VoidType}
	if _, ok := p.expect(lexer.LPAREN, "E0203", fmt.Sprintf("expected `(` after the function name `%s`", fn.Name),
		"write parameters like `fn add(a, b):` or `fn add(a: i32) -> i32 { ... }`"); !ok {
		p.recover()
		return nil
	}
	if !p.at(lexer.RPAREN) {
		for {
			nt, ok := p.expect(lexer.IDENT, "E0203", "expected a parameter name",
				"write parameters like `a` or `a: i32`")
			if !ok {
				p.recover()
				return nil
			}
			prm := ast.Param{Name: nt.Text, NamePos: nt.Pos, Type: ast.InvalidType, TypePos: nt.Pos}
			if p.accept(lexer.COLON) {
				// Optional type note. Without it, the type comes from the calls.
				typeTok := p.cur()
				typ, ok := p.parseType()
				if !ok {
					p.recover()
					return nil
				}
				prm.Type = typ
				prm.TypePos = typeTok.Pos
			}
			fn.Params = append(fn.Params, prm)
			if p.accept(lexer.COMMA) {
				continue
			}
			break
		}
	}
	if _, ok := p.expect(lexer.RPAREN, "E0204", "expected `)` after the parameters",
		"parameters are separated by commas"); !ok {
		p.recover()
		return nil
	}
	if p.accept(lexer.ARROW) {
		retTok := p.cur()
		typ, ok := p.parseType()
		if !ok {
			p.recover()
			return nil
		}
		fn.RetType = typ
		fn.RetPos = retTok.Pos
	} else {
		// No return type note: it comes from the return values. A function
		// with no `return <value>` returns nothing (void).
		fn.RetType = ast.InvalidType
		fn.InferRet = true
	}
	if !p.at(lexer.LBRACE) && !p.at(lexer.COLON) {
		t := p.cur()
		p.errorAt(t, "E0255", fmt.Sprintf("expected `:` and an indented body for function `%s`, or `{`, found %s", fn.Name, t.Describe()),
			"write `fn fib(n):` and indent the body, or put the body inside `{ }`")
		p.recover()
		return nil
	}
	body := p.parseSuite(fmt.Sprintf("function `%s`", fn.Name), p.col(fnTok))
	if body == nil {
		p.recover()
		return nil
	}
	fn.Body = body
	return fn
}

// parseSuite parses the body of a compound statement or function:
//
//	{ ... }            a brace block (classic Strix)
//	: newline + spaces  an indented block (Python style)
//	: one statement     a one-line body (Python style)
//
// headerCol is the column of the header keyword; an indented body must start
// at a larger column. owner names the construct in error messages.
func (p *Parser) parseSuite(owner string, headerCol int) *ast.BlockStmt {
	if p.at(lexer.LBRACE) {
		return p.parseBlock()
	}
	if !p.at(lexer.COLON) {
		t := p.cur()
		p.errorAt(t, "E0220", fmt.Sprintf("expected `:` and an indented body for %s, or `{`, found %s", owner, t.Describe()),
			"write `{ ... }`, or write `:` and indent the body by 4 spaces")
		p.bad = true
		return nil
	}
	colon := p.next()
	// One-line body, for example `if n < 0: return 0`.
	if !p.at(lexer.NEWLINE) && !p.at(lexer.EOF) && !p.at(lexer.RBRACE) {
		block := &ast.BlockStmt{Pos: colon.Pos}
		if st := p.parseStmt(); st != nil {
			block.Stmts = append(block.Stmts, st)
		}
		block.End = p.cur().Pos
		return block
	}
	// Indented body: the first line below must be more indented.
	p.skipNewlines()
	if p.at(lexer.EOF) || p.col(p.cur()) <= headerCol {
		if p.at(lexer.EOF) {
			p.errorAt(colon, "E0255", fmt.Sprintf("expected an indented body after `:` for %s", owner),
				"put the body on the next line, indented by 4 spaces")
		} else {
			p.errorAt(p.cur(), "E0255", fmt.Sprintf("expected an indented body after `:` for %s", owner),
				"put the body on the next line, indented by 4 spaces")
		}
		p.bad = true
		return nil
	}
	blockCol := p.col(p.cur())
	block := &ast.BlockStmt{Pos: p.cur().Pos}
	for !p.at(lexer.EOF) {
		if p.at(lexer.RBRACE) {
			break
		}
		col := p.col(p.cur())
		if col < blockCol {
			break // dedent: the block ends here
		}
		if col > blockCol {
			p.errorAt(p.cur(), "E0256", "unexpected indent: this line is more indented than the block",
				fmt.Sprintf("line up this line with the start of the block (column %d)", blockCol))
		}
		before := p.i
		if st := p.parseStmt(); st != nil {
			block.Stmts = append(block.Stmts, st)
		}
		// Safety net: always move forward.
		if p.i == before && !p.at(lexer.EOF) && !p.at(lexer.NEWLINE) && !p.at(lexer.RBRACE) {
			p.next()
		}
		p.skipNewlines()
	}
	block.End = p.cur().Pos
	return block
}

// parseBlock parses `{ ... }` when the current token is `{`.
func (p *Parser) parseBlock() *ast.BlockStmt {
	lbrace := p.next() // {
	block := &ast.BlockStmt{Pos: lbrace.Pos}
	p.skipNewlines()
	for !p.at(lexer.RBRACE) && !p.at(lexer.EOF) {
		if p.at(lexer.FN) {
			t := p.cur()
			p.errorAt(t, "E0221", "functions must be declared at the top level",
				"move this `fn` out of the block, to the top of the file")
			p.recover()
			p.skipNewlines()
			continue
		}
		if p.at(lexer.USE) {
			t := p.cur()
			p.errorAt(t, "E0506", "`use` must be at the top level",
				"move this `use` to the top of the file, outside every block and function")
			p.recover()
			p.skipNewlines()
			continue
		}
		if p.at(lexer.STRUCT) {
			t := p.cur()
			p.errorAt(t, "E0221", "structs must be declared at the top level",
				"move this `struct` out of the block, to the top of the file")
			p.recover()
			p.skipNewlines()
			continue
		}
		if st := p.parseStmt(); st != nil {
			block.Stmts = append(block.Stmts, st)
		}
		p.skipNewlines()
	}
	if p.at(lexer.RBRACE) {
		block.End = p.next().Pos
	} else {
		p.errorAt(lbrace, "E0222", "unclosed block: missing `}`", "add a `}` to close this `{`")
		block.End = p.cur().Pos
	}
	return block
}

// parseCondExpr parses an expression in an if/while/for header. Struct values
// like `Point { ... }` are not allowed there, because `{` starts the block.
func (p *Parser) parseCondExpr() ast.Expr {
	save := p.noStructLit
	p.noStructLit = true
	e := p.parseExpr()
	p.noStructLit = save
	return e
}

// parseStmt parses one statement. It returns nil when the whole statement
// could not be parsed (the error is already reported).
func (p *Parser) parseStmt() ast.Stmt {
	t := p.cur()
	switch t.Kind {
	case lexer.CONST:
		return p.parseConst()
	case lexer.RETURN:
		return p.parseReturn()
	case lexer.IF:
		if s := p.parseIf(); s != nil {
			return s
		}
		return nil
	case lexer.WHILE:
		if s := p.parseWhile(); s != nil {
			return s
		}
		return nil
	case lexer.FOR:
		return p.parseFor()
	case lexer.SWITCH:
		return p.parseSwitch()
	case lexer.PLUSPLUS, lexer.MINUSMINUS:
		return p.parseIncDec()
	case lexer.FN:
		p.errorAt(t, "E0221", "functions must be declared at the top level",
			"move this `fn` out of the block, to the top of the file")
		p.recover()
		return nil
	case lexer.USE:
		p.errorAt(t, "E0506", "`use` must be at the top level",
			"move this `use` to the top of the file, outside every block and function")
		p.recover()
		return nil
	case lexer.DEF:
		p.errorAt(t, "E0250", "`def` is not Strix; functions use `fn`",
			"write `fn name(...)` instead of `def name(...)`")
		p.recover()
		return nil
	case lexer.ELIF:
		p.errorAt(t, "E0257", "`elif` has no matching `if`",
			"put `elif` right after the body of its `if`, lined up with `if`")
		p.recover()
		return nil
	case lexer.ELSE:
		p.errorAt(t, "E0258", "`else` has no matching `if`",
			"put `else` right after the body of its `if`, lined up with `if`")
		p.recover()
		return nil
	case lexer.BREAK:
		p.next()
		st := &ast.BreakStmt{Pos: t.Pos}
		p.endStmt()
		return st
	case lexer.CONTINUE:
		p.next()
		st := &ast.ContinueStmt{Pos: t.Pos}
		p.endStmt()
		return st
	case lexer.PRINT:
		return p.parsePrint()
	case lexer.LBRACE:
		return p.parseBlock()
	case lexer.STRUCT:
		p.errorAt(t, "E0221", "structs must be declared at the top level",
			"move this `struct` out of the block, to the top of the file")
		p.recover()
		return nil
	case lexer.BAD:
		// The lexer already reported this character. Skip the line quietly.
		p.recover()
		return nil
	case lexer.IDENT:
		if t.Text == "let" && p.peek(1).Kind == lexer.IDENT {
			p.errorAt(t, "E0250", "`let` is no longer needed",
				"write `x = 1` to create a variable, or `x: i32 = 1` to set its type")
			p.recover()
			return nil
		}
		if t.Text == "mut" && (p.peek(1).Kind == lexer.IDENT || p.peek(1).Kind == lexer.COLON) {
			p.errorAt(t, "E0250", "`mut` is no longer needed",
				"write `x = 1`: variables can change without `mut`; use `const X = 1` for a value that cannot change")
			p.recover()
			return nil
		}
		if p.peek(1).Kind == lexer.COLON {
			return p.parseTypedDecl()
		}
		return p.parseAssignOrExpr()
	case lexer.I32, lexer.I64, lexer.F64, lexer.STR:
		if p.peek(1).Kind == lexer.LPAREN {
			return p.parseAssignOrExpr()
		}
		p.errorAt(t, "E0231", fmt.Sprintf("`%s` is a type, not a statement", t.Text),
			fmt.Sprintf("use it as `%s(x)` to convert a value", t.Text))
		p.recover()
		return nil
	}
	p.errorAt(t, "E0201", fmt.Sprintf("expected a statement, found %s", t.Describe()),
		"statements start with a name, `const`, `if`, `while`, `for`, `switch`, `print`, `return`, `break`, or `continue`")
	p.recover()
	return nil
}

// parseTypedDecl parses `name: type = value`.
func (p *Parser) parseTypedDecl() ast.Stmt {
	name := p.next() // IDENT
	p.next()         // :
	typeTok := p.cur()
	typ, ok := p.parseType()
	if !ok {
		p.recover()
		return nil
	}
	if _, ok := p.expect(lexer.ASSIGN, "E0213",
		fmt.Sprintf("expected `=` and a value after the type `%s`", typ),
		fmt.Sprintf("write `%s: %s = ...`", name.Text, typ)); !ok {
		p.recover()
		return nil
	}
	val := p.parseExpr()
	if p.bad {
		p.endStmt()
		return nil
	}
	st := &ast.DeclStmt{Pos: name.Pos, Name: name.Text, NamePos: name.Pos, Type: typ, TypePos: typeTok.Pos, Value: val}
	p.endStmt()
	return st
}

// parseConst parses `const NAME = value` and `const NAME: type = value`.
func (p *Parser) parseConst() ast.Stmt {
	cTok := p.next() // const
	name, ok := p.expect(lexer.IDENT, "E0211", "expected a name after `const`",
		"write `const PI = 3.14`")
	if !ok {
		p.recover()
		return nil
	}
	st := &ast.DeclStmt{Pos: cTok.Pos, Name: name.Text, NamePos: name.Pos, Const: true}
	if p.accept(lexer.COLON) {
		typeTok := p.cur()
		typ, ok := p.parseType()
		if !ok {
			p.recover()
			return nil
		}
		st.Type = typ
		st.TypePos = typeTok.Pos
	}
	if _, ok := p.expect(lexer.ASSIGN, "E0213",
		fmt.Sprintf("expected `=` and a value for the constant `%s`", name.Text),
		fmt.Sprintf("write `const %s = ...`", name.Text)); !ok {
		p.recover()
		return nil
	}
	val := p.parseExpr()
	if p.bad {
		p.endStmt()
		return nil
	}
	st.Value = val
	p.endStmt()
	return st
}

func (p *Parser) parseReturn() ast.Stmt {
	retTok := p.next() // return
	st := &ast.ReturnStmt{Pos: retTok.Pos}
	if p.at(lexer.NEWLINE) || p.at(lexer.RBRACE) || p.at(lexer.EOF) {
		return st
	}
	val := p.parseExpr()
	if p.bad {
		p.endStmt()
		return nil
	}
	st.Value = val
	p.endStmt()
	return st
}

func (p *Parser) parseIf() *ast.IfStmt {
	ifTok := p.next() // if
	return p.parseIfAt(ifTok, p.col(ifTok))
}

// parseIfAt parses an `if` / `elif` / `else if` chain. headerCol is the
// column of the keyword that starts this part; an indented body must be
// deeper than it.
func (p *Parser) parseIfAt(ifTok lexer.Token, headerCol int) *ast.IfStmt {
	st := &ast.IfStmt{Pos: ifTok.Pos}
	cond := p.parseCondExpr()
	if p.bad {
		p.endStmt()
		return nil
	}
	st.Cond = cond
	// Remember which body style this `if` uses: a `{ ... }` body keeps the
	// C rule (an `else` on the next line belongs to this `if`); an indented
	// body uses the Python rule (the keyword must line up with the `if`).
	braced := p.at(lexer.LBRACE)
	then := p.parseSuite("`if`", headerCol)
	if then == nil {
		p.recover()
		return nil
	}
	st.Then = then

	// Look past newlines for `else` or `elif`. Neither can start a statement,
	// so this is safe and lets `else` sit on its own line.
	save := p.i
	p.skipNewlines()
	tok := p.cur()
	if tok.Kind != lexer.ELSE && tok.Kind != lexer.ELIF {
		p.i = save
		return st
	}
	if p.col(tok) < headerCol {
		// This keyword belongs to an outer `if` (or to a switch arm).
		p.i = save
		return st
	}
	if !braced && p.col(tok) > headerCol {
		kw := "else"
		if tok.Kind == lexer.ELIF {
			kw = "elif"
		}
		p.errorAt(tok, "E0258", fmt.Sprintf("`%s` is not lined up with its `if`", kw),
			fmt.Sprintf("line up `%s` with column %d, or remove the spaces before it", kw, headerCol))
	}
	switch tok.Kind {
	case lexer.ELIF:
		p.next()
		elifTok := tok
		// Keep Else a true nil when the inner `if` failed to parse.
		if inner := p.parseIfAt(elifTok, p.col(elifTok)); inner != nil {
			st.Else = inner
		}
	case lexer.ELSE:
		p.next()
		elseTok := tok
		p.skipNewlines()
		switch p.cur().Kind {
		case lexer.IF:
			p.next()
			// `else if` counts as one statement, so the body lines up with `else`.
			if inner := p.parseIfAt(elseTok, p.col(elseTok)); inner != nil {
				st.Else = inner
			}
		case lexer.COLON, lexer.LBRACE:
			if blk := p.parseSuite("`else`", p.col(elseTok)); blk != nil {
				st.Else = blk
			} else {
				p.recover()
			}
		default:
			t := p.cur()
			p.errorAt(t, "E0255", fmt.Sprintf("expected `:` and an indented body for `else`, or `{`, found %s", t.Describe()),
				"write `else:` and indent the body, or `else { ... }`")
			p.recover()
		}
	}
	return st
}

func (p *Parser) parseWhile() *ast.WhileStmt {
	whileTok := p.next() // while
	st := &ast.WhileStmt{Pos: whileTok.Pos}
	cond := p.parseCondExpr()
	if p.bad {
		p.endStmt()
		return nil
	}
	st.Cond = cond
	body := p.parseSuite("`while`", p.col(whileTok))
	if body == nil {
		p.recover()
		return nil
	}
	st.Body = body
	return st
}

func (p *Parser) parseFor() ast.Stmt {
	forTok := p.next() // for
	name, ok := p.expect(lexer.IDENT, "E0232", "expected a loop variable name after `for`",
		"write `for i in 0..10 { ... }`")
	if !ok {
		p.recover()
		return nil
	}
	if _, ok := p.expect(lexer.IN, "E0232",
		fmt.Sprintf("expected `in` after the loop variable `%s`", name.Text),
		"write `for i in 0..10 { ... }`"); !ok {
		p.recover()
		return nil
	}
	first := p.parseCondExpr()
	if p.bad {
		p.endStmt()
		return nil
	}
	// `0..10` or `0..=10` is a number range; anything else is an array.
	if p.at(lexer.DOTDOT) || p.at(lexer.DOTDOT_EQ) {
		inclusive := p.next().Kind == lexer.DOTDOT_EQ
		end := p.parseCondExpr()
		if p.bad {
			p.endStmt()
			return nil
		}
		var step ast.Expr
		if p.accept(lexer.STEP) {
			step = p.parseCondExpr()
			if p.bad {
				p.endStmt()
				return nil
			}
		}
		body := p.parseSuite("`for`", p.col(forTok))
		if body == nil {
			p.recover()
			return nil
		}
		return &ast.ForRangeStmt{Pos: forTok.Pos, Var: name.Text, VarPos: name.Pos, Start: first, End: end, Step: step, Inclusive: inclusive, Body: body}
	}
	body := p.parseSuite("`for`", p.col(forTok))
	if body == nil {
		p.recover()
		return nil
	}
	return &ast.ForEachStmt{Pos: forTok.Pos, Var: name.Text, VarPos: name.Pos, Iter: first, Body: body}
}

// parseSwitch parses:
//
//	switch value {                switch value:
//	    case 1, 2 { ... }             case 1, 2:
//	    case 3 { ... }                    ...
//	    else { ... }                  case 3:
//	}                                     ...
//	                                  else:
//	                                      ...
func (p *Parser) parseSwitch() ast.Stmt {
	swTok := p.next() // switch
	st := &ast.SwitchStmt{Pos: swTok.Pos}
	val := p.parseCondExpr()
	if p.bad {
		p.endStmt()
		return nil
	}
	st.Value = val
	if p.at(lexer.COLON) {
		// Python style: indented `case` lines.
		colon := p.next()
		if !p.at(lexer.NEWLINE) {
			p.errorAt(colon, "E0255", "expected an indented list of `case` arms after `:`",
				"put each `case` on its own line, indented by 4 spaces")
			return st
		}
		p.skipNewlines()
		if p.at(lexer.EOF) || p.col(p.cur()) <= p.col(swTok) {
			p.errorAt(p.cur(), "E0255", "expected an indented list of `case` arms after `:`",
				"indent each `case` by 4 spaces")
			return st
		}
		armCol := p.col(p.cur())
		for !p.at(lexer.EOF) {
			if p.col(p.cur()) < armCol {
				break
			}
			if p.col(p.cur()) > armCol {
				p.errorAt(p.cur(), "E0256", "unexpected indent in `switch`",
					"line up this line with the `case` lines")
			}
			before := p.i
			p.parseSwitchArm(st)
			if p.i == before && !p.at(lexer.EOF) && !p.at(lexer.NEWLINE) {
				p.next()
			}
			p.skipNewlines()
		}
		st.End = p.cur().Pos
		return st
	}
	if !p.at(lexer.LBRACE) {
		p.errorAt(p.cur(), "E0246",
			"expected `{` or `:` after the value in `switch`",
			"write `switch x { case 1 { ... } else { ... } }`, or `switch x:` and indented `case` lines")
		p.recover()
		return nil
	}
	p.next() // {
	p.skipNewlines()
	for !p.at(lexer.RBRACE) && !p.at(lexer.EOF) {
		before := p.i
		p.parseSwitchArm(st)
		if p.i == before && !p.at(lexer.EOF) && !p.at(lexer.NEWLINE) && !p.at(lexer.RBRACE) {
			p.next()
		}
		p.skipNewlines()
	}
	if p.at(lexer.RBRACE) {
		st.End = p.next().Pos
	} else {
		p.errorAt(swTok, "E0248", "unclosed `switch`: missing `}`, or a `case` line not lined up",
			"add a `}` to close this `switch`, or line up the `case` lines")
	}
	return st
}

// parseSwitchArm parses one `case ...` or `else` arm of a switch. The body
// may be a brace block, an indented block, or one line after `:`.
func (p *Parser) parseSwitchArm(st *ast.SwitchStmt) {
	t := p.cur()
	switch t.Kind {
	case lexer.CASE:
		caseTok := p.next()
		c := ast.SwitchCase{Pos: caseTok.Pos}
		for {
			v := p.parseCondExpr()
			if p.bad {
				p.bad = false
				p.recover()
				return
			}
			if p.at(lexer.DOTDOT) || p.at(lexer.DOTDOT_EQ) {
				r := ast.CaseRange{Pos: ast.PosOf(v), Lo: v, Inclusive: p.at(lexer.DOTDOT_EQ)}
				p.next()
				hi := p.parseCondExpr()
				if p.bad {
					p.bad = false
					p.recover()
					return
				}
				r.Hi = hi
				c.Ranges = append(c.Ranges, r)
			} else {
				c.Values = append(c.Values, v)
			}
			if p.accept(lexer.COMMA) {
				p.skipNewlines()
				continue
			}
			break
		}
		if !p.at(lexer.LBRACE) && !p.at(lexer.COLON) {
			p.errorAt(p.cur(), "E0255", "expected `{` or `:` after the `case` value(s)",
				"write `case 1 { ... }` or `case 1:` and indent the body")
			p.bad = false
			p.recover()
			return
		}
		body := p.parseSuite("`case`", p.col(caseTok))
		if body == nil {
			p.bad = false
			return
		}
		c.Body = body
		st.Cases = append(st.Cases, c)
	case lexer.ELSE:
		elseTok := p.next()
		if !p.at(lexer.LBRACE) && !p.at(lexer.COLON) {
			p.errorAt(p.cur(), "E0255", "expected `{` or `:` after `else`",
				"write `else { ... }` or `else:` and indent the body")
			p.recover()
			return
		}
		body := p.parseSuite("`else`", p.col(elseTok))
		if body == nil {
			return
		}
		if st.Else == nil {
			st.Else = body
			st.ElsePos = body.Pos
		} else {
			p.errorAt(elseTok, "E0249", "a `switch` can have only one `else`", "remove this `else`")
		}
	default:
		p.errorAt(t, "E0247",
			fmt.Sprintf("expected `case` or `else` in `switch`, found %s", t.Describe()),
			"write `case 1 { ... }` or `else { ... }`")
		p.skipSwitchArm()
	}
}

// skipSwitchArm skips the rest of a bad `switch` arm, so parsing continues
// with the next arm. A `{ ... }` block is skipped as a whole; other tokens are
// skipped to the end of the line.
func (p *Parser) skipSwitchArm() {
	for !p.at(lexer.EOF) && !p.at(lexer.NEWLINE) {
		if p.at(lexer.LBRACE) {
			depth := 0
			for !p.at(lexer.EOF) {
				if p.at(lexer.LBRACE) {
					depth++
					p.next()
					continue
				}
				if p.at(lexer.RBRACE) {
					depth--
					p.next()
					if depth == 0 {
						break
					}
					continue
				}
				p.next()
			}
			return
		}
		p.next()
	}
}

func (p *Parser) parsePrint() ast.Stmt {
	prTok := p.next() // print
	st := &ast.PrintStmt{Pos: prTok.Pos}
	if _, ok := p.expect(lexer.LPAREN, "E0234", "expected `(` after `print`",
		`write print("hello")`); !ok {
		p.recover()
		return nil
	}
	// print() prints an empty line.
	if p.at(lexer.RPAREN) {
		p.next()
		p.endStmt()
		return st
	}
	// print(a, b, ...): values are printed with one space between them, then a
	// newline. A plain string argument is printed as text, and its `{expr}`
	// parts are filled in. Other arguments can be any value or expression.
	for {
		e := p.parseExpr()
		if p.bad {
			p.endStmt()
			return nil
		}
		if lit, ok := e.(*ast.StringLitExpr); ok {
			// A string that is the whole argument is text, not a value to
			// format. `print("x = {x}")` and `print("a", "b")` go here.
			if lit.HasInterp {
				st.Parts = append(st.Parts, lit.Parts...)
			} else if lit.Value != "" {
				st.Parts = append(st.Parts, ast.PrintPart{Text: lit.Value, Pos: lit.Pos})
			}
		} else {
			st.Parts = append(st.Parts, ast.PrintPart{Expr: e, Pos: ast.PosOf(e)})
		}
		if !p.at(lexer.COMMA) {
			break
		}
		sep := p.next()
		st.Parts = append(st.Parts, ast.PrintPart{Text: " ", Pos: sep.Pos})
	}
	if _, ok := p.expect(lexer.RPAREN, "E0236", "expected `)` after the value in `print`",
		"separate values with commas: `print(\"x =\", x)`"); !ok {
		p.recover()
		return nil
	}
	p.endStmt()
	return st
}

// assignOp returns the assignment operator for a token kind, or "".
func assignOp(k lexer.Kind) string {
	switch k {
	case lexer.ASSIGN:
		return "="
	case lexer.PLUS_ASSIGN:
		return "+="
	case lexer.MINUS_ASSIGN:
		return "-="
	case lexer.STAR_ASSIGN:
		return "*="
	case lexer.SLASH_ASSIGN:
		return "/="
	case lexer.PERCENT_ASSIGN:
		return "%="
	case lexer.AMP_ASSIGN:
		return "&="
	case lexer.PIPE_ASSIGN:
		return "|="
	case lexer.CARET_ASSIGN:
		return "^="
	case lexer.SHL_ASSIGN:
		return "<<="
	case lexer.SHR_ASSIGN:
		return ">>="
	}
	return ""
}

// parseAssignOrExpr parses an expression statement, or an assignment when an
// assignment operator follows the expression: `x = 1`, `x += 1`, `p.x = 2`,
// `items[0] = 5`.
// parseIncDec parses prefix `++x` / `--x` and turns it into `x += 1` or
// `x -= 1`. It is a statement, not a value.
func (p *Parser) parseIncDec() ast.Stmt {
	opTok := p.next()
	target := p.parsePostfix()
	if p.bad {
		p.endStmt()
		return nil
	}
	op := "+="
	if opTok.Kind == lexer.MINUSMINUS {
		op = "-="
	}
	st := &ast.AssignStmt{Pos: opTok.Pos, Target: target, Op: op, OpPos: opTok.Pos,
		Value: &ast.IntLitExpr{Pos: opTok.Pos, Value: 1, Raw: "1"}}
	p.endStmt()
	return st
}

func (p *Parser) parseAssignOrExpr() ast.Stmt {
	x := p.parseExpr()
	if p.bad {
		p.endStmt()
		return nil
	}
	if p.at(lexer.PLUSPLUS) || p.at(lexer.MINUSMINUS) {
		// Postfix `x++` / `x--` is `x += 1` / `x -= 1`.
		opTok := p.next()
		op := "+="
		if opTok.Kind == lexer.MINUSMINUS {
			op = "-="
		}
		st := &ast.AssignStmt{Pos: ast.PosOf(x), Target: x, Op: op, OpPos: opTok.Pos,
			Value: &ast.IntLitExpr{Pos: opTok.Pos, Value: 1, Raw: "1"}}
		p.endStmt()
		return st
	}
	if op := assignOp(p.cur().Kind); op != "" {
		opTok := p.next()
		val := p.parseExpr()
		if p.bad {
			p.endStmt()
			return nil
		}
		st := &ast.AssignStmt{Pos: ast.PosOf(x), Target: x, Op: op, OpPos: opTok.Pos, Value: val}
		p.endStmt()
		return st
	}
	st := &ast.ExprStmt{Pos: ast.PosOf(x), X: x}
	p.endStmt()
	return st
}

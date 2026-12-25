// Package parser turns Strix tokens into an AST.
// Statements use recursive descent. Expressions use Pratt parsing.
// The parser never stops at the first error: it records the error, skips to the
// next line or `}`, and keeps parsing so every error in the file is reported.
package parser

import (
	"fmt"

	"strix/ast"
	"strix/diag"
	"strix/lexer"
)

// Parser reads tokens and builds an AST.
type Parser struct {
	file string
	toks []lexer.Token
	i    int
	errs *diag.List
	bad  bool // an error was reported inside the current statement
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
		if p.at(lexer.FN) {
			if fn := p.parseFn(); fn != nil {
				prog.Funcs = append(prog.Funcs, fn)
			}
		} else if st := p.parseStmt(); st != nil {
			prog.Stmts = append(prog.Stmts, st)
		}
		p.skipNewlines()
	}
	return prog
}

func (p *Parser) parseFn() *ast.FnDecl {
	fnTok := p.next() // fn
	name, ok := p.expect(lexer.IDENT, "E0202", "expected a function name after `fn`",
		"write `fn name(...) { ... }`")
	if !ok {
		p.recover()
		return nil
	}
	fn := &ast.FnDecl{Pos: fnTok.Pos, Name: name.Text, NamePos: name.Pos, RetType: ast.TypeVoid}
	if _, ok := p.expect(lexer.LPAREN, "E0203", fmt.Sprintf("expected `(` after the function name `%s`", fn.Name),
		"write parameters like `fn add(a: i32, b: i32) -> i32 { ... }`"); !ok {
		p.recover()
		return nil
	}
	if !p.at(lexer.RPAREN) {
		for {
			nt, ok := p.expect(lexer.IDENT, "E0203", "expected a parameter name",
				"write parameters like `a: i32`")
			if !ok {
				p.recover()
				return nil
			}
			if _, ok := p.expect(lexer.COLON, "E0204",
				fmt.Sprintf("expected `:` and a type after parameter `%s`", nt.Text),
				"write parameters like `a: i32`"); !ok {
				p.recover()
				return nil
			}
			typ, ok := p.parseType()
			if !ok {
				p.recover()
				return nil
			}
			fn.Params = append(fn.Params, ast.Param{Name: nt.Text, NamePos: nt.Pos, Type: typ, TypePos: nt.Pos})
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
	}
	body := p.parseBlockRequired(fmt.Sprintf("function `%s`", fn.Name))
	if body == nil {
		p.recover()
		return nil
	}
	fn.Body = body
	return fn
}

// parseType reads a type name.
func (p *Parser) parseType() (ast.Type, bool) {
	t := p.cur()
	switch t.Kind {
	case lexer.I32:
		p.next()
		return ast.TypeI32, true
	case lexer.F64:
		p.next()
		return ast.TypeF64, true
	case lexer.BOOL:
		p.next()
		return ast.TypeBool, true
	case lexer.STR:
		p.next()
		return ast.TypeStr, true
	}
	p.errorAt(t, "E0206", fmt.Sprintf("expected a type, found %s", t.Describe()),
		"types are `i32`, `f64`, `bool`, and `str`")
	return ast.TypeInvalid, false
}

// parseBlockRequired parses `{ ... }` and reports a missing brace.
func (p *Parser) parseBlockRequired(owner string) *ast.BlockStmt {
	if !p.at(lexer.LBRACE) {
		t := p.cur()
		p.errorAt(t, "E0220", fmt.Sprintf("expected `{` to start the body of %s, found %s", owner, t.Describe()),
			"put the code of the body inside `{ }`")
		p.bad = true
		return nil
	}
	return p.parseBlock()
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

// parseStmt parses one statement. It returns nil when the whole statement
// could not be parsed (the error is already reported).
func (p *Parser) parseStmt() ast.Stmt {
	t := p.cur()
	switch t.Kind {
	case lexer.LET:
		return p.parseLet()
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
		if s := p.parseFor(); s != nil {
			return s
		}
		return nil
	case lexer.PRINT:
		return p.parsePrint()
	case lexer.LBRACE:
		return p.parseBlock()
	case lexer.BAD:
		// The lexer already reported this character. Skip the line quietly.
		p.recover()
		return nil
	case lexer.IDENT:
		return p.parseAssignOrExpr()
	case lexer.I32, lexer.F64:
		if p.peek(1).Kind == lexer.LPAREN {
			return p.parseAssignOrExpr()
		}
	}
	if t.Kind == lexer.F64 || t.Kind == lexer.I32 {
		p.errorAt(t, "E0231", fmt.Sprintf("`%s` is a type, not a statement", t.Text),
			fmt.Sprintf("use it as `%s(x)` to convert a value", t.Text))
	} else {
		p.errorAt(t, "E0201", fmt.Sprintf("expected a statement, found %s", t.Describe()),
			"statements start with `let`, `if`, `while`, `for`, `print`, `return`, `fn`, or a name")
	}
	p.recover()
	return nil
}

func (p *Parser) parseLet() ast.Stmt {
	letTok := p.next() // let
	st := &ast.LetStmt{Pos: letTok.Pos}
	st.Mutable = p.accept(lexer.MUT)
	name, ok := p.expect(lexer.IDENT, "E0211", "expected a variable name after `let`",
		"write `let name: i32 = 1`")
	if !ok {
		p.recover()
		return nil
	}
	st.Name = name.Text
	st.NamePos = name.Pos
	if _, ok := p.expect(lexer.COLON, "E0212",
		fmt.Sprintf("expected `:` and a type after the variable name `%s`", st.Name),
		"every `let` needs a type: write `let name: i32 = 1`"); !ok {
		p.recover()
		return nil
	}
	typeTok := p.cur()
	typ, ok := p.parseType()
	if !ok {
		p.recover()
		return nil
	}
	st.Type = typ
	st.TypePos = typeTok.Pos
	if _, ok := p.expect(lexer.ASSIGN, "E0213",
		fmt.Sprintf("expected `=` and a value after the type `%s`", typ), "write `let name: i32 = 1`"); !ok {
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
	st := &ast.IfStmt{Pos: ifTok.Pos}
	cond := p.parseExpr()
	if p.bad {
		p.endStmt()
		return nil
	}
	st.Cond = cond
	then := p.parseBlockRequired("`if`")
	if then == nil {
		p.recover()
		return nil
	}
	st.Then = then

	// Look past newlines for `else`. `else` cannot start a statement, so this
	// is safe and lets the user write `}` and `else` on different lines.
	save := p.i
	p.skipNewlines()
	if p.at(lexer.ELSE) {
		p.next()
		p.skipNewlines()
		if p.at(lexer.IF) {
			// Keep Else a true nil when the inner `if` failed to parse.
			if inner := p.parseIf(); inner != nil {
				st.Else = inner
			}
		} else {
			if blk := p.parseBlockRequired("`else`"); blk != nil {
				st.Else = blk
			} else {
				p.recover()
			}
		}
	} else {
		p.i = save
	}
	return st
}

func (p *Parser) parseWhile() *ast.WhileStmt {
	whileTok := p.next() // while
	st := &ast.WhileStmt{Pos: whileTok.Pos}
	cond := p.parseExpr()
	if p.bad {
		p.endStmt()
		return nil
	}
	st.Cond = cond
	body := p.parseBlockRequired("`while`")
	if body == nil {
		p.recover()
		return nil
	}
	st.Body = body
	return st
}

func (p *Parser) parseFor() *ast.ForStmt {
	forTok := p.next() // for
	st := &ast.ForStmt{Pos: forTok.Pos}
	name, ok := p.expect(lexer.IDENT, "E0232", "expected a loop variable name after `for`",
		"write `for i in 0..10 { ... }`")
	if !ok {
		p.recover()
		return nil
	}
	st.Var = name.Text
	st.VarPos = name.Pos
	if _, ok := p.expect(lexer.IN, "E0232",
		fmt.Sprintf("expected `in` after the loop variable `%s`", st.Var),
		"write `for i in 0..10 { ... }`"); !ok {
		p.recover()
		return nil
	}
	start := p.parseExpr()
	if p.bad {
		p.endStmt()
		return nil
	}
	st.Start = start
	if _, ok := p.expect(lexer.DOTDOT, "E0233", "expected `..` in the `for` range",
		"write the range as `start..end`, for example `for i in 0..10`"); !ok {
		p.recover()
		return nil
	}
	end := p.parseExpr()
	if p.bad {
		p.endStmt()
		return nil
	}
	st.End = end
	body := p.parseBlockRequired("`for`")
	if body == nil {
		p.recover()
		return nil
	}
	st.Body = body
	return st
}

func (p *Parser) parsePrint() ast.Stmt {
	prTok := p.next() // print
	st := &ast.PrintStmt{Pos: prTok.Pos}
	if _, ok := p.expect(lexer.LPAREN, "E0234", "expected `(` after `print`",
		`write print("hello")`); !ok {
		p.recover()
		return nil
	}
	if !p.at(lexer.STRING) {
		t := p.cur()
		p.errorAt(t, "E0235", fmt.Sprintf("expected a string inside `print(...)`, found %s", t.Describe()),
			`write print("hello {x}")`)
		p.recover()
		return nil
	}
	strTok := p.next()
	parts, ok := p.parseStringParts(strTok)
	if !ok {
		p.recover()
		return nil
	}
	st.Parts = parts
	if _, ok := p.expect(lexer.RPAREN, "E0236", "expected `)` after the string in `print`",
		""); !ok {
		p.recover()
		return nil
	}
	p.endStmt()
	return st
}

func (p *Parser) parseAssignOrExpr() ast.Stmt {
	if p.at(lexer.IDENT) && p.peek(1).Kind == lexer.ASSIGN {
		name := p.next()
		p.next() // =
		val := p.parseExpr()
		if p.bad {
			p.endStmt()
			return nil
		}
		st := &ast.AssignStmt{Pos: name.Pos, Name: name.Text, NamePos: name.Pos, Value: val}
		p.endStmt()
		return st
	}
	x := p.parseExpr()
	if p.bad {
		p.endStmt()
		return nil
	}
	st := &ast.ExprStmt{Pos: ast.PosOf(x), X: x}
	p.endStmt()
	return st
}

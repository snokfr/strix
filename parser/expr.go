package parser

import (
	"fmt"
	"strconv"
	"strings"

	"strix/ast"
	"strix/diag"
	"strix/lexer"
)

// infixPrec returns the precedence of a binary operator, or 0 if the token is
// not a binary operator. Higher binds tighter.
func infixPrec(k lexer.Kind) int {
	switch k {
	case lexer.OR:
		return 1
	case lexer.AND:
		return 2
	case lexer.EQ, lexer.NE:
		return 3
	case lexer.LT, lexer.LE, lexer.GT, lexer.GE:
		return 4
	case lexer.PLUS, lexer.MINUS:
		return 5
	case lexer.STAR, lexer.SLASH, lexer.PERCENT:
		return 6
	}
	return 0
}

// parseExpr parses a full expression. On failure it reports an error, sets
// p.bad, and returns a *ast.BadExpr.
func (p *Parser) parseExpr() ast.Expr {
	return p.parseBinary(1)
}

// parseBinary is Pratt parsing: it reads operators with precedence >= minPrec.
func (p *Parser) parseBinary(minPrec int) ast.Expr {
	left := p.parseUnary()
	if p.bad {
		return left
	}
	for {
		op := p.cur()
		prec := infixPrec(op.Kind)
		if prec == 0 || prec < minPrec {
			break
		}
		p.next()
		right := p.parseBinary(prec + 1)
		if p.bad {
			return left
		}
		left = &ast.BinaryExpr{Pos: op.Pos, Op: op.Text, Left: left, Right: right}
	}
	return left
}

func (p *Parser) parseUnary() ast.Expr {
	if p.at(lexer.MINUS) || p.at(lexer.BANG) {
		op := p.next()
		x := p.parseUnary()
		if p.bad {
			return x
		}
		return &ast.UnaryExpr{Pos: op.Pos, Op: op.Text, X: x}
	}
	return p.parsePrimary()
}

func (p *Parser) badExpr(tok lexer.Token) ast.Expr {
	return &ast.BadExpr{Pos: tok.Pos}
}

func (p *Parser) parsePrimary() ast.Expr {
	t := p.cur()
	switch t.Kind {
	case lexer.INT:
		p.next()
		raw := t.Text
		base := 10
		digits := raw
		if strings.HasPrefix(raw, "0x") || strings.HasPrefix(raw, "0X") {
			base = 16
			digits = raw[2:]
		}
		v, err := strconv.ParseInt(digits, base, 64)
		if err != nil {
			p.errorAt(t, "E0310", fmt.Sprintf("number `%s` is too big for `i32`", raw),
				"`i32` holds values from -2147483648 to 2147483647")
			p.bad = true
			return p.badExpr(t)
		}
		return &ast.IntLitExpr{Pos: t.Pos, Value: v, Raw: raw}

	case lexer.FLOAT:
		p.next()
		v, err := strconv.ParseFloat(t.Text, 64)
		if err != nil {
			p.errorAt(t, "E0310", fmt.Sprintf("number `%s` is not a valid `f64`", t.Text),
				"write a float like `3.14`")
			p.bad = true
			return p.badExpr(t)
		}
		return &ast.FloatLitExpr{Pos: t.Pos, Value: v, Raw: t.Text}

	case lexer.TRUE, lexer.FALSE:
		p.next()
		return &ast.BoolLitExpr{Pos: t.Pos, Value: t.Kind == lexer.TRUE}

	case lexer.BAD:
		// The lexer already reported this character. Do not report it again.
		p.bad = true
		p.next()
		return p.badExpr(t)

	case lexer.IDENT:
		p.next()
		if p.at(lexer.LPAREN) {
			return p.parseCall(t)
		}
		return &ast.IdentExpr{Pos: t.Pos, Name: t.Text}

	case lexer.LPAREN:
		p.next()
		e := p.parseExpr()
		if p.bad {
			return e
		}
		if _, ok := p.expect(lexer.RPAREN, "E0205", "expected `)` after the expression",
			"add a `)` to close this `(`"); !ok {
			p.bad = true
			return p.badExpr(t)
		}
		return e

	case lexer.F64, lexer.I32:
		p.next()
		typ := ast.TypeF64
		if t.Kind == lexer.I32 {
			typ = ast.TypeI32
		}
		if !p.at(lexer.LPAREN) {
			p.errorAt(t, "E0231", fmt.Sprintf("`%s` is a type, not a value", t.Text),
				fmt.Sprintf("use it as `%s(x)` to convert a value", t.Text))
			p.bad = true
			return p.badExpr(t)
		}
		p.next() // (
		x := p.parseExpr()
		if p.bad {
			return x
		}
		if _, ok := p.expect(lexer.RPAREN, "E0205",
			fmt.Sprintf("expected `)` after the value in `%s(...)`", t.Text),
			fmt.Sprintf("write `%s(x)`", t.Text)); !ok {
			p.bad = true
			return p.badExpr(t)
		}
		return &ast.CastExpr{Pos: t.Pos, Type: typ, X: x}
	}

	p.errorAt(t, "E0207", fmt.Sprintf("expected a value, found %s", t.Describe()),
		"a value is a number, `true`, `false`, a variable name, a call like `f(x)`, or `( ... )`")
	p.bad = true
	switch t.Kind {
	case lexer.EOF, lexer.NEWLINE, lexer.RBRACE, lexer.RPAREN:
		// Do not consume: the caller needs these to recover.
	default:
		p.next()
	}
	return p.badExpr(t)
}

func (p *Parser) parseCall(name lexer.Token) ast.Expr {
	p.next() // (
	call := &ast.CallExpr{Pos: name.Pos, Name: name.Text}
	if !p.at(lexer.RPAREN) {
		for {
			a := p.parseExpr()
			if p.bad {
				return a
			}
			call.Args = append(call.Args, a)
			if p.accept(lexer.COMMA) {
				continue
			}
			break
		}
	}
	if _, ok := p.expect(lexer.RPAREN, "E0208",
		fmt.Sprintf("expected `)` after the arguments of `%s`", name.Text),
		"separate arguments with commas"); !ok {
		p.bad = true
		return p.badExpr(name)
	}
	return call
}

// parseStringParts splits a print string into text parts and `{expr}` parts.
// The text is raw (escapes not decoded yet): `\{` is a literal brace, while
// `{x}` is an expression. Each expression is lexed and parsed on its own.
func (p *Parser) parseStringParts(tok lexer.Token) ([]ast.PrintPart, bool) {
	runes := []rune(tok.Text)
	var parts []ast.PrintPart
	var text strings.Builder
	textPos := tok.Pos

	flushText := func() {
		if text.Len() > 0 {
			parts = append(parts, ast.PrintPart{Text: text.String(), Pos: textPos})
			text.Reset()
		}
	}

	i := 0
	for i < len(runes) {
		r := runes[i]
		if r == '\\' && i+1 < len(runes) {
			// Escaped character: literal text, never interpolation.
			if text.Len() == 0 {
				textPos = diag.Pos{Line: tok.Pos.Line, Col: tok.Pos.Col + 1 + i}
			}
			switch runes[i+1] {
			case 'n':
				text.WriteRune('\n')
			case 't':
				text.WriteRune('\t')
			case 'r':
				text.WriteRune('\r')
			default:
				// \", \', \\, \{, \}, and unknown escapes (reported by the lexer).
				text.WriteRune(runes[i+1])
			}
			i += 2
			continue
		}
		if r != '{' {
			if text.Len() == 0 {
				// Column of the first rune of this text part.
				textPos = diag.Pos{Line: tok.Pos.Line, Col: tok.Pos.Col + 1 + i}
			}
			text.WriteRune(r)
			i++
			continue
		}
		flushText()
		openPos := diag.Pos{Line: tok.Pos.Line, Col: tok.Pos.Col + 1 + i}
		j := -1
		for k := i + 1; k < len(runes); k++ {
			if runes[k] == '}' {
				j = k
				break
			}
			if runes[k] == '{' {
				break
			}
		}
		if j < 0 {
			p.errs.Add(diag.Diag{Code: "E0240", Pos: openPos, Len: 1,
				Msg:  "unterminated `{` in string",
				Help: "close it with `}` or write a literal brace as `\\{`"})
			p.bad = true
			return parts, false
		}
		inner := string(runes[i+1 : j])
		if strings.TrimSpace(inner) == "" {
			p.errs.Add(diag.Diag{Code: "E0241", Pos: openPos, Len: j - i + 1,
				Msg:  "empty `{}` in string",
				Help: "put an expression inside, like `{x}`"})
			p.bad = true
			return parts, false
		}
		expr := p.parseInterpolation(inner, tok, i+1)
		if p.bad {
			return parts, false
		}
		parts = append(parts, ast.PrintPart{Expr: expr, Pos: ast.PosOf(expr)})
		i = j + 1
	}
	flushText()
	if len(parts) == 0 {
		// `print("")` has no parts; that is valid and prints an empty line.
		return nil, true
	}
	return parts, true
}

// parseInterpolation parses the code inside `{...}` of a print string.
// offset is the rune offset of the code inside the decoded string.
func (p *Parser) parseInterpolation(code string, strTok lexer.Token, offset int) ast.Expr {
	start := diag.Pos{Line: strTok.Pos.Line, Col: strTok.Pos.Col + 1 + offset}
	before := p.errs.Len()
	toks := lexer.LexAt(p.file, code, start, p.errs)
	if p.errs.Len() > before {
		// The text in `{...}` had a bad character. Do not parse it again.
		p.bad = true
		return p.badExpr(strTok)
	}
	sub := &Parser{file: p.file, toks: toks, errs: p.errs}
	e := sub.parseExpr()
	if sub.bad {
		p.bad = true
		return p.badExpr(strTok)
	}
	if !sub.at(lexer.EOF) {
		t := sub.cur()
		p.errorAt(t, "E0242",
			fmt.Sprintf("unexpected %s in the `{...}` part of the string", t.Describe()),
			"a `{...}` part holds one expression, like `{x + 1}`")
		p.bad = true
		return p.badExpr(strTok)
	}
	return e
}

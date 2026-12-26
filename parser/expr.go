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
// not a binary operator. Higher binds tighter. The order matches C.
func infixPrec(k lexer.Kind) int {
	switch k {
	case lexer.OR:
		return 1
	case lexer.AND:
		return 2
	case lexer.PIPE:
		return 3
	case lexer.CARET:
		return 4
	case lexer.AMP:
		return 5
	case lexer.EQ, lexer.NE:
		return 6
	case lexer.LT, lexer.LE, lexer.GT, lexer.GE, lexer.IN:
		return 7
	case lexer.SHL, lexer.SHR:
		return 8
	case lexer.PLUS, lexer.MINUS:
		return 9
	case lexer.STAR, lexer.SLASH, lexer.PERCENT:
		return 10
	}
	return 0
}

// parseExpr parses a full expression. On failure it reports an error, sets
// p.bad, and returns a bad expression node.
func (p *Parser) parseExpr() ast.Expr {
	return p.parseCond()
}

// parseCond parses `then if cond else other`. It sits below every binary
// operator and is right-associative: `a if c else b if d else e` is
// `a if c else (b if d else e)`.
func (p *Parser) parseCond() ast.Expr {
	x := p.parseBinary(1)
	if p.bad || !p.at(lexer.IF) {
		return x
	}
	ifTok := p.next()
	cond := p.parseBinary(1)
	if p.bad {
		return x
	}
	if !p.at(lexer.ELSE) {
		p.errorAt(p.cur(), "E0259", "expected `else` in a conditional value",
			"write `value_if_true if condition else value_if_false`")
		p.bad = true
		return x
	}
	p.next()
	if p.at(lexer.NEWLINE) || p.at(lexer.EOF) || p.at(lexer.RBRACE) ||
		p.at(lexer.RPAREN) || p.at(lexer.RBRACKET) || p.at(lexer.COMMA) || p.at(lexer.COLON) {
		p.errorAt(p.cur(), "E0259", "expected a value after `else` in a conditional value",
			"write `value_if_true if condition else value_if_false`")
		p.bad = true
		return x
	}
	other := p.parseCond()
	if p.bad {
		return x
	}
	return &ast.CondExpr{Pos: ifTok.Pos, Then: x, Cond: cond, Else: other}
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
		notIn := false
		if prec == 0 && op.Kind == lexer.IDENT && op.Text == "not" &&
			p.i+1 < len(p.toks) && p.toks[p.i+1].Kind == lexer.IN {
			// `a not in b` is the same as `!(a in b)`.
			prec = 7
			notIn = true
		}
		if prec == 0 || prec < minPrec {
			break
		}
		if notIn {
			p.next() // not
			p.next() // in
		} else {
			p.next()
		}
		right := p.parseBinary(prec + 1)
		if p.bad {
			return left
		}
		if notIn {
			left = &ast.UnaryExpr{Pos: op.Pos, Op: "!", X: &ast.BinaryExpr{Pos: op.Pos, Op: "in", Left: left, Right: right}}
		} else {
			left = &ast.BinaryExpr{Pos: op.Pos, Op: op.Text, Left: left, Right: right}
		}
	}
	return left
}

func (p *Parser) parseUnary() ast.Expr {
	if p.at(lexer.MINUS) || p.at(lexer.BANG) || p.at(lexer.TILDE) {
		op := p.next()
		x := p.parseUnary()
		if p.bad {
			return x
		}
		return &ast.UnaryExpr{Pos: op.Pos, Op: op.Text, X: x}
	}
	return p.parsePostfix()
}

// parsePostfix reads field access and indexing after a primary expression:
// `point.x`, `items[0]`, `items[0].name`, `text.len`.
func (p *Parser) parsePostfix() ast.Expr {
	e := p.parsePrimary()
	if p.bad {
		return e
	}
	for {
		switch p.cur().Kind {
		case lexer.DOT:
			dotTok := p.next()
			f := p.cur()
			if f.Kind != lexer.IDENT {
				p.errorAt(f, "E0209", fmt.Sprintf("expected a field name after `.`, found %s", f.Describe()),
					"write `point.x` or `items.len`")
				p.bad = true
				return e
			}
			p.next()
			if id, ok := e.(*ast.IdentExpr); ok && p.at(lexer.LPAREN) {
				// Library call: `mod.fn(args)`.
				call := p.parseCall(f)
				if ce, ok := call.(*ast.CallExpr); ok {
					ce.Module = id.Name
					ce.ModulePos = id.Pos
				}
				e = call
				continue
			}
			e = &ast.FieldExpr{Pos: dotTok.Pos, X: e, Field: f.Text, FieldPos: f.Pos}
		case lexer.LBRACKET:
			lb := p.next()
			var first ast.Expr
			if !p.at(lexer.COLON) {
				first = p.parseExpr()
				if p.bad {
					return e
				}
			}
			if p.at(lexer.COLON) {
				p.next()
				var end ast.Expr
				if !p.at(lexer.RBRACKET) {
					end = p.parseExpr()
					if p.bad {
						return e
					}
				}
				if _, ok := p.expect(lexer.RBRACKET, "E0213", "expected `]` after the slice",
					"write `text[1:3]`, `text[:3]`, or `text[2:]`"); !ok {
					p.bad = true
					return e
				}
				e = &ast.SliceExpr{Pos: lb.Pos, X: e, Start: first, End: end}
				continue
			}
			if _, ok := p.expect(lexer.RBRACKET, "E0213", "expected `]` after the index",
				"write `items[0]`"); !ok {
				p.bad = true
				return e
			}
			e = &ast.IndexExpr{Pos: lb.Pos, X: e, Index: first}
		default:
			return e
		}
	}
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
		} else if strings.HasPrefix(raw, "0b") || strings.HasPrefix(raw, "0B") {
			base = 2
			digits = raw[2:]
		} else if strings.HasPrefix(raw, "0o") || strings.HasPrefix(raw, "0O") {
			base = 8
			digits = raw[2:]
		}
		digits = strings.ReplaceAll(digits, "_", "")
		v, err := strconv.ParseInt(digits, base, 64)
		if err != nil {
			p.errorAt(t, "E0310", fmt.Sprintf("number `%s` is too big for `i64`", raw),
				"`i64` holds values from -9223372036854775808 to 9223372036854775807")
			p.bad = true
			return p.badExpr(t)
		}
		cRaw := raw
		if base == 2 || base == 8 {
			cRaw = strconv.FormatInt(v, 10)
		} else if strings.Contains(cRaw, "_") {
			cRaw = strings.ReplaceAll(cRaw, "_", "")
		}
		return &ast.IntLitExpr{Pos: t.Pos, Value: v, Raw: cRaw}

	case lexer.FLOAT:
		p.next()
		text := strings.ReplaceAll(t.Text, "_", "")
		v, err := strconv.ParseFloat(text, 64)
		if err != nil {
			p.errorAt(t, "E0310", fmt.Sprintf("number `%s` is not a valid decimal number", t.Text),
				"write a float like `3.14`")
			p.bad = true
			return p.badExpr(t)
		}
		return &ast.FloatLitExpr{Pos: t.Pos, Value: v, Raw: text}

	case lexer.TRUE, lexer.FALSE:
		p.next()
		return &ast.BoolLitExpr{Pos: t.Pos, Value: t.Kind == lexer.TRUE}

	case lexer.STRING:
		p.next()
		parts, ok := p.parseStringParts(t)
		if !ok {
			p.bad = true
			return p.badExpr(t)
		}
		return makeStringExpr(t, parts)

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
		if p.at(lexer.LBRACE) && !p.noStructLit {
			return p.parseStructLit(t)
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

	case lexer.LBRACKET:
		return p.parseArrayLit()

	case lexer.F64, lexer.I32, lexer.I64:
		return p.parseCast()

	case lexer.STR:
		p.next()
		if p.at(lexer.LPAREN) {
			// `str(x)` is a built-in call that turns a value into text.
			return p.parseCall(t)
		}
		p.errorAt(t, "E0231", "`str` is a type, not a value",
			"use it as `str(x)` to turn a value into text, or `s: str = ...` to declare text")
		p.bad = true
		return p.badExpr(t)

	case lexer.PRINT, lexer.STRUCT, lexer.CONST, lexer.FN, lexer.DEF, lexer.SWITCH, lexer.CASE, lexer.STEP, lexer.USE, lexer.ELIF, lexer.ELSE:
		p.errorAt(t, "E0207", fmt.Sprintf("expected a value, found keyword `%s`", t.Text),
			"this word cannot be used as a value; check the spelling or pick another name")
		p.bad = true
		p.next()
		return p.badExpr(t)
	}

	p.errorAt(t, "E0207", fmt.Sprintf("expected a value, found %s", t.Describe()),
		"a value is a number, a string, `true`, `false`, a variable name, a call like `f(x)`, or `( ... )`")
	p.bad = true
	switch t.Kind {
	case lexer.EOF, lexer.NEWLINE, lexer.RBRACE, lexer.RPAREN, lexer.RBRACKET:
		// Do not consume: the caller needs these to recover.
	default:
		p.next()
	}
	return p.badExpr(t)
}

// parseArrayLit parses `[a, b, c]`. Newlines are allowed inside `[ ]`.
func (p *Parser) parseArrayLit() ast.Expr {
	t := p.next() // [
	lit := &ast.ArrayLitExpr{Pos: t.Pos}
	p.skipNewlines()
	if !p.at(lexer.RBRACKET) {
		for {
			e := p.parseExpr()
			if p.bad {
				return e
			}
			lit.Elems = append(lit.Elems, e)
			p.skipNewlines()
			if p.accept(lexer.COMMA) {
				p.skipNewlines()
				if p.at(lexer.RBRACKET) {
					break
				}
				continue
			}
			break
		}
	}
	if _, ok := p.expect(lexer.RBRACKET, "E0213", "expected `]` to close the array",
		"write an array like `[1, 2, 3]`"); !ok {
		p.bad = true
		return p.badExpr(t)
	}
	return lit
}

// parseStructLit parses `Point { x: 1, y: 2 }`.
func (p *Parser) parseStructLit(name lexer.Token) ast.Expr {
	p.next() // {
	lit := &ast.StructLitExpr{Pos: name.Pos, TypeName: name.Text, TypePos: name.Pos}
	p.skipNewlines()
	for !p.at(lexer.RBRACE) && !p.at(lexer.EOF) {
		fld, ok := p.expect(lexer.IDENT, "E0243", "expected a field name in the struct value",
			fmt.Sprintf("write `%s { field: value }`", name.Text))
		if !ok {
			p.bad = true
			return p.badExpr(name)
		}
		if _, ok := p.expect(lexer.COLON, "E0244",
			fmt.Sprintf("expected `:` and a value after field `%s`", fld.Text),
			fmt.Sprintf("write `%s { %s: value }`", name.Text, fld.Text)); !ok {
			p.bad = true
			return p.badExpr(name)
		}
		v := p.parseExpr()
		if p.bad {
			return v
		}
		lit.Fields = append(lit.Fields, ast.FieldInit{Name: fld.Text, NamePos: fld.Pos, Value: v})
		p.skipNewlines()
		if p.accept(lexer.COMMA) {
			p.skipNewlines()
			continue
		}
		break
	}
	if !p.at(lexer.RBRACE) {
		p.errorAt(p.cur(), "E0245", fmt.Sprintf("expected `}` to close the `%s` value", name.Text),
			fmt.Sprintf("separate fields with commas: `%s { field: value }`", name.Text))
		p.bad = true
		return p.badExpr(name)
	}
	lit.End = p.next().Pos
	return lit
}

// parseCast parses `i32(x)`, `i64(x)`, or `f64(x)`.
func (p *Parser) parseCast() ast.Expr {
	t := p.next()
	var typ ast.Type
	switch t.Kind {
	case lexer.I32:
		typ = ast.I32Type
	case lexer.I64:
		typ = ast.I64Type
	default:
		typ = ast.F64Type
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

// makeStringExpr builds a StringLitExpr from the parts of a string token.
// A string with no `{expr}` parts has a plain Value. A string with parts is
// built at run time from its text and expressions.
func makeStringExpr(tok lexer.Token, parts []ast.PrintPart) ast.Expr {
	hasExpr := false
	var sb strings.Builder
	for _, part := range parts {
		if part.Expr != nil {
			hasExpr = true
			break
		}
		sb.WriteString(part.Text)
	}
	lit := &ast.StringLitExpr{Pos: tok.Pos}
	if !hasExpr {
		lit.Value = sb.String()
		return lit
	}
	lit.Parts = parts
	lit.HasInterp = true
	return lit
}

// decodeEscapes turns raw string text into its real value.
func decodeEscapes(raw string) string {
	runes := []rune(raw)
	var sb strings.Builder
	for i := 0; i < len(runes); i++ {
		r := runes[i]
		if r != '\\' || i+1 >= len(runes) {
			sb.WriteRune(r)
			continue
		}
		i++
		switch runes[i] {
		case 'n':
			sb.WriteRune('\n')
		case 't':
			sb.WriteRune('\t')
		case 'r':
			sb.WriteRune('\r')
		default:
			// \", \', \\, \{, \}, and unknown escapes (already reported by the lexer).
			sb.WriteRune(runes[i])
		}
	}
	return sb.String()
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
				textPos = diag.Pos{File: tok.Pos.File, Line: tok.Pos.Line, Col: tok.Pos.Col + 1 + i}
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
				textPos = diag.Pos{File: tok.Pos.File, Line: tok.Pos.Line, Col: tok.Pos.Col + 1 + i}
			}
			text.WriteRune(r)
			i++
			continue
		}
		flushText()
		openPos := diag.Pos{File: tok.Pos.File, Line: tok.Pos.Line, Col: tok.Pos.Col + 1 + i}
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
// offset is the rune offset of the code inside the raw string.
func (p *Parser) parseInterpolation(code string, strTok lexer.Token, offset int) ast.Expr {
	start := diag.Pos{File: strTok.Pos.File, Line: strTok.Pos.Line, Col: strTok.Pos.Col + 1 + offset}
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

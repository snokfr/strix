package lexer

import (
	"fmt"
	"unicode"
	"unicode/utf8"

	"strix/diag"
)

// Lexer scans source text. It never stops at the first error: bad input adds an
// error to errs and scanning continues.
type Lexer struct {
	file        string
	src         string
	off         int // byte offset of the next rune
	line        int
	col         int
	atLineStart bool // only spaces and `\r` seen since the last newline
	lineIndent  int  // spaces before the first code token on this line
	indentSet   bool
	codeSeen    bool
	errs        *diag.List
}

// Lex scans a whole file. It always returns a token list ending with EOF.
func Lex(file, src string, errs *diag.List) []Token {
	return LexAt(file, src, diag.Pos{File: file, Line: 1, Col: 1}, errs)
}

// LexAt scans text that starts at a given position. The parser uses it to lex
// expressions inside string interpolation `{...}`.
func LexAt(file, src string, start diag.Pos, errs *diag.List) []Token {
	lx := &Lexer{file: file, src: src, line: start.Line, col: start.Col, atLineStart: true, errs: errs}
	if start.File == "" {
		lx.file = file
	}
	var toks []Token
	for {
		tok, ok := lx.next()
		if tok.Kind != NEWLINE && tok.Kind != EOF {
			tok.Indent = lx.lineIndent
		}
		// Always append the EOF token: the parser uses it as the end marker.
		toks = append(toks, tok)
		if !ok || tok.Kind == EOF {
			break
		}
	}
	return toks
}

// pos is the current position.
func (l *Lexer) pos() diag.Pos {
	return diag.Pos{File: l.file, Line: l.line, Col: l.col}
}

// peek returns the rune at the current offset, or -1 at the end.
func (l *Lexer) peek() rune {
	if l.off >= len(l.src) {
		return -1
	}
	r, _ := utf8.DecodeRuneInString(l.src[l.off:])
	return r
}

// peekAt returns the rune n runes ahead of the current offset.
func (l *Lexer) peekAt(n int) rune {
	off := l.off
	for i := 0; i < n; i++ {
		if off >= len(l.src) {
			return -1
		}
		_, size := utf8.DecodeRuneInString(l.src[off:])
		off += size
	}
	if off >= len(l.src) {
		return -1
	}
	r, _ := utf8.DecodeRuneInString(l.src[off:])
	return r
}

// advance consumes one rune and moves the column. Newlines are never passed
// to advance; the caller handles them.
func (l *Lexer) advance() rune {
	r, size := utf8.DecodeRuneInString(l.src[l.off:])
	l.off += size
	l.col++
	return r
}

func (l *Lexer) errorAt(p diag.Pos, length int, code, msg, help string) {
	l.errs.Add(diag.Diag{Code: code, Pos: p, Len: length, Msg: msg, Help: help})
}

// next returns the next token. ok is false only at the end of input.
func (l *Lexer) next() (Token, bool) {
	for {
		if l.off >= len(l.src) {
			return Token{Kind: EOF, Pos: l.pos(), Len: 1}, false
		}
		r := l.peek()
		switch {
		case r == ' ' || r == '\t' || r == '\r':
			if r == '\t' && l.atLineStart {
				// Tabs make indentation unclear, so Python-style blocks need spaces.
				l.errorAt(l.pos(), 1, "E0107", "tab in indentation is not allowed",
					"use spaces for indentation (4 spaces for each level)")
				l.atLineStart = false
			}
			l.advance()
			continue
		case r == '\n':
			p := l.pos()
			l.advance()
			l.line++
			l.col = 1
			l.atLineStart = true
			l.lineIndent = 0
			l.indentSet = false
			l.codeSeen = false
			return Token{Kind: NEWLINE, Text: "\n", Pos: p, Len: 1}, true
		case r == '/' && l.peekAt(1) == '/':
			for l.off < len(l.src) && l.peek() != '\n' {
				l.advance()
			}
			continue
		case r == '/' && l.peekAt(1) == '*':
			if !l.codeSeen && !l.indentSet {
				l.lineIndent = l.col - 1
				l.indentSet = true
			}
			l.scanBlockComment()
			continue
		case isIdentStart(r):
			l.markCode()
			return l.scanIdent(), true
		case r >= '0' && r <= '9':
			l.markCode()
			return l.scanNumber(), true
		case r == '"':
			l.markCode()
			return l.scanString(), true
		default:
			l.markCode()
			return l.scanPunct(), true
		}
	}
}

func isIdentStart(r rune) bool {
	return r == '_' || unicode.IsLetter(r)
}

func isIdentPart(r rune) bool {
	return r == '_' || unicode.IsLetter(r) || unicode.IsDigit(r)
}

func isHexDigit(r rune) bool {
	return (r >= '0' && r <= '9') || (r >= 'a' && r <= 'f') || (r >= 'A' && r <= 'F')
}

func (l *Lexer) scanIdent() Token {
	p := l.pos()
	start := l.off
	for l.off < len(l.src) && isIdentPart(l.peek()) {
		l.advance()
	}
	text := l.src[start:l.off]
	kind := IDENT
	if k, ok := keywords[text]; ok {
		kind = k
	}
	return Token{Kind: kind, Text: text, Pos: p, Len: len([]rune(text))}
}

// markCode records the line indentation when the first code token of a line
// starts. Block comments and spaces are not code, so they do not change it.
func (l *Lexer) markCode() {
	if !l.codeSeen {
		if !l.indentSet {
			l.lineIndent = l.col - 1
			l.indentSet = true
		}
		l.codeSeen = true
	}
	l.atLineStart = false
}

// scanBlockComment skips a /* ... */ comment. Block comments do not nest and
// do not produce newline tokens for the lines inside them.
func (l *Lexer) scanBlockComment() {
	p := l.pos()
	l.advance() // /
	l.advance() // *
	for {
		if l.off >= len(l.src) {
			l.errorAt(p, 2, "E0108", "unterminated block comment: missing `*/`",
				"close the comment with `*/`")
			l.atLineStart = false
			return
		}
		if l.peek() == '*' && l.peekAt(1) == '/' {
			l.advance()
			l.advance()
			l.atLineStart = false
			return
		}
		if l.peek() == '\n' {
			l.advance()
			l.line++
			l.col = 1
			continue
		}
		l.advance()
	}
}

// scanDigitRun reads digits accepted by ok. An underscore is allowed between
// digits, so 1_000 and 0xFF_FF work. It returns the number of digits read.
func (l *Lexer) scanDigitRun(ok func(rune) bool) int {
	digits := 0
	for l.off < len(l.src) {
		r := l.peek()
		if ok(r) {
			l.advance()
			digits++
			continue
		}
		if r == '_' && digits > 0 && ok(l.peekAt(1)) {
			l.advance()
			continue
		}
		break
	}
	return digits
}

func (l *Lexer) scanNumber() Token {
	p := l.pos()
	start := l.off
	isDecimal := func(r rune) bool { return r >= '0' && r <= '9' }

	if l.peek() == '0' && (l.peekAt(1) == 'x' || l.peekAt(1) == 'X') {
		l.advance() // 0
		l.advance() // x
		digits := l.scanDigitRun(isHexDigit)
		if digits == 0 {
			text := l.src[start:l.off]
			l.errorAt(p, len([]rune(text)), "E0103",
				fmt.Sprintf("hex literal `%s` needs at least one digit after `0x`", text),
				"write a hex number like `0xFF`")
			l.checkNumberSuffix(p)
			return Token{Kind: BAD, Text: text, Pos: p, Len: len([]rune(text))}
		}
		text := l.src[start:l.off]
		l.checkNumberSuffix(p)
		return Token{Kind: INT, Text: text, Pos: p, Len: len([]rune(text))}
	}

	if l.peek() == '0' && (l.peekAt(1) == 'b' || l.peekAt(1) == 'B' || l.peekAt(1) == 'o' || l.peekAt(1) == 'O') {
		prefix := l.peekAt(1)
		l.advance() // 0
		l.advance() // b or o
		kindName, example := "binary", "0b1010"
		accept := func(r rune) bool { return r == '0' || r == '1' }
		if prefix == 'o' || prefix == 'O' {
			kindName, example = "octal", "0o755"
			accept = func(r rune) bool { return r >= '0' && r <= '7' }
		}
		digits := l.scanDigitRun(accept)
		if digits == 0 {
			text := l.src[start:l.off]
			l.errorAt(p, len([]rune(text)), "E0103",
				fmt.Sprintf("%s literal `%s` needs at least one digit after `0%c`", kindName, text, prefix),
				fmt.Sprintf("write a %s number like `%s`", kindName, example))
			l.checkNumberSuffix(p)
			return Token{Kind: BAD, Text: text, Pos: p, Len: len([]rune(text))}
		}
		if l.peek() >= '0' && l.peek() <= '9' {
			for l.off < len(l.src) && ((l.peek() >= '0' && l.peek() <= '9') || l.peek() == '_') {
				l.advance()
			}
			text := l.src[start:l.off]
			valid := "0 and 1"
			if prefix == 'o' || prefix == 'O' {
				valid = "0 to 7"
			}
			l.errorAt(p, len([]rune(text)), "E0103",
				fmt.Sprintf("invalid digit in %s literal `%s`", kindName, text),
				fmt.Sprintf("use only digits %s after `0%c`", valid, prefix))
			l.checkNumberSuffix(p)
			return Token{Kind: BAD, Text: text, Pos: p, Len: len([]rune(text))}
		}
		text := l.src[start:l.off]
		l.checkNumberSuffix(p)
		return Token{Kind: INT, Text: text, Pos: p, Len: len([]rune(text))}
	}

	l.scanDigitRun(isDecimal)
	kind := INT
	// A '.' starts a fraction only when a digit follows and it is not `..`.
	if l.peek() == '.' && l.peekAt(1) != '.' && l.peekAt(1) >= '0' && l.peekAt(1) <= '9' {
		kind = FLOAT
		l.advance() // .
		l.scanDigitRun(isDecimal)
	}
	text := l.src[start:l.off]
	l.checkNumberSuffix(p)
	return Token{Kind: kind, Text: text, Pos: p, Len: len([]rune(text))}
}

// checkNumberSuffix reports a letter stuck to the end of a number, like `12ab`.
func (l *Lexer) checkNumberSuffix(p diag.Pos) {
	if l.off < len(l.src) && isIdentStart(l.peek()) {
		r := l.peek()
		l.errorAt(l.pos(), 1, "E0104",
			fmt.Sprintf("unexpected `%c` after a number", r),
			"put a space between a number and a name")
	}
}

// scanString reads a string literal. Text keeps the raw text between the
// quotes, escapes included. The parser decodes escapes and splits `{expr}`
// parts, so it can tell `{x}` (interpolation) from `\{x\}` (literal braces).
func (l *Lexer) scanString() Token {
	p := l.pos()
	start := l.off
	l.advance() // opening quote
	bodyStart := l.off
	bodyEnd := l.off
	for {
		if l.off >= len(l.src) {
			l.errorAt(p, 1, "E0106", "unterminated string: missing closing `\"`",
				"add a `\"` at the end of the string")
			bodyEnd = l.off
			break
		}
		r := l.peek()
		if r == '\n' {
			l.errorAt(p, 1, "E0106", "unterminated string: missing closing `\"`",
				"add a `\"` at the end of the string")
			bodyEnd = l.off
			break
		}
		if r == '"' {
			bodyEnd = l.off
			l.advance()
			break
		}
		if r == '\\' {
			escPos := l.pos()
			l.advance()
			if l.off >= len(l.src) || l.peek() == '\n' {
				l.errorAt(p, 1, "E0106", "unterminated string: missing closing `\"`",
					"add a `\"` at the end of the string")
				bodyEnd = l.off
				break
			}
			e := l.advance()
			switch e {
			case 'n', 't', 'r', '"', '\'', '\\', '{', '}':
			default:
				l.errorAt(escPos, 2, "E0105",
					fmt.Sprintf("unknown escape sequence `\\%c` in string", e),
					`use \n, \t, \r, \", \', \\, \{ or \}`)
			}
			continue
		}
		l.advance()
	}
	return Token{Kind: STRING, Text: l.src[bodyStart:bodyEnd], Pos: p, Len: len([]rune(l.src[start:l.off]))}
}

func (l *Lexer) scanPunct() Token {
	p := l.pos()
	r := l.peek()
	three := func(k Kind, text string) Token {
		l.advance()
		l.advance()
		l.advance()
		return Token{Kind: k, Text: text, Pos: p, Len: 3}
	}
	two := func(k Kind, text string) Token {
		l.advance()
		l.advance()
		return Token{Kind: k, Text: text, Pos: p, Len: 2}
	}
	one := func(k Kind, text string) Token {
		l.advance()
		return Token{Kind: k, Text: text, Pos: p, Len: 1}
	}
	switch r {
	case '(':
		return one(LPAREN, "(")
	case ')':
		return one(RPAREN, ")")
	case '{':
		return one(LBRACE, "{")
	case '}':
		return one(RBRACE, "}")
	case '[':
		return one(LBRACKET, "[")
	case ']':
		return one(RBRACKET, "]")
	case ',':
		return one(COMMA, ",")
	case ':':
		return one(COLON, ":")
	case '*':
		if l.peekAt(1) == '=' {
			return two(STAR_ASSIGN, "*=")
		}
		return one(STAR, "*")
	case '/':
		if l.peekAt(1) == '=' {
			return two(SLASH_ASSIGN, "/=")
		}
		return one(SLASH, "/")
	case '%':
		if l.peekAt(1) == '=' {
			return two(PERCENT_ASSIGN, "%=")
		}
		return one(PERCENT, "%")
	case '+':
		if l.peekAt(1) == '+' {
			return two(PLUSPLUS, "++")
		}
		if l.peekAt(1) == '=' {
			return two(PLUS_ASSIGN, "+=")
		}
		return one(PLUS, "+")
	case '-':
		if l.peekAt(1) == '>' {
			return two(ARROW, "->")
		}
		if l.peekAt(1) == '-' {
			return two(MINUSMINUS, "--")
		}
		if l.peekAt(1) == '=' {
			return two(MINUS_ASSIGN, "-=")
		}
		return one(MINUS, "-")
	case '.':
		if l.peekAt(1) == '.' {
			if l.peekAt(2) == '=' {
				return three(DOTDOT_EQ, "..=")
			}
			return two(DOTDOT, "..")
		}
		return one(DOT, ".")
	case '=':
		if l.peekAt(1) == '=' {
			return two(EQ, "==")
		}
		return one(ASSIGN, "=")
	case '!':
		if l.peekAt(1) == '=' {
			return two(NE, "!=")
		}
		return one(BANG, "!")
	case '<':
		if l.peekAt(1) == '<' {
			if l.peekAt(2) == '=' {
				return three(SHL_ASSIGN, "<<=")
			}
			return two(SHL, "<<")
		}
		if l.peekAt(1) == '=' {
			return two(LE, "<=")
		}
		return one(LT, "<")
	case '>':
		if l.peekAt(1) == '>' {
			if l.peekAt(2) == '=' {
				return three(SHR_ASSIGN, ">>=")
			}
			return two(SHR, ">>")
		}
		if l.peekAt(1) == '=' {
			return two(GE, ">=")
		}
		return one(GT, ">")
	case '&':
		if l.peekAt(1) == '&' {
			return two(AND, "&&")
		}
		if l.peekAt(1) == '=' {
			return two(AMP_ASSIGN, "&=")
		}
		return one(AMP, "&")
	case '|':
		if l.peekAt(1) == '|' {
			return two(OR, "||")
		}
		if l.peekAt(1) == '=' {
			return two(PIPE_ASSIGN, "|=")
		}
		return one(PIPE, "|")
	case '^':
		if l.peekAt(1) == '=' {
			return two(CARET_ASSIGN, "^=")
		}
		return one(CARET, "^")
	case '~':
		return one(TILDE, "~")
	}
	l.errorAt(p, 1, "E0101", fmt.Sprintf("unexpected character `%c`", r),
		"remove it, or check the spelling")
	l.advance()
	return Token{Kind: BAD, Text: string(r), Pos: p, Len: 1}
}

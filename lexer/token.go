// Package lexer turns Strix source text into tokens with line and column.
package lexer

import (
	"fmt"
	"strix/diag"
)

// Kind identifies what a token is.
type Kind int

const (
	EOF Kind = iota
	NEWLINE
	IDENT
	INT
	FLOAT
	STRING

	// Keywords.
	FN
	DEF
	RETURN
	IF
	ELSE
	ELIF
	WHILE
	FOR
	IN
	BREAK
	CONTINUE
	PRINT
	CONST
	STRUCT
	SWITCH
	CASE
	STEP
	USE
	TRUE
	FALSE

	// Type keywords.
	I32
	I64
	F64
	BOOL
	STR

	// BAD marks a character the lexer could not read. The lexer already
	// reported an error for it; the parser skips it without a second error.
	BAD

	// Punctuation and operators.
	LPAREN
	RPAREN
	LBRACE
	RBRACE
	LBRACKET
	RBRACKET
	COMMA
	COLON
	DOT
	DOTDOT
	DOTDOT_EQ
	ARROW
	ASSIGN
	PLUS_ASSIGN
	MINUS_ASSIGN
	PLUSPLUS
	MINUSMINUS
	STAR_ASSIGN
	SLASH_ASSIGN
	PERCENT_ASSIGN
	AMP_ASSIGN
	PIPE_ASSIGN
	CARET_ASSIGN
	SHL_ASSIGN
	SHR_ASSIGN
	EQ
	NE
	LT
	LE
	GT
	GE
	PLUS
	MINUS
	STAR
	SLASH
	PERCENT
	BANG
	AND
	OR
	AMP
	PIPE
	CARET
	TILDE
	SHL
	SHR
)

// Token is one lexed item.
// Text is the source text. For STRING it is the raw text between the quotes
// (escapes not decoded). Len is the source length in runes.
type Token struct {
	Kind Kind
	Text string
	Pos  diag.Pos
	Len  int
	// Indent is the number of spaces before the first code token on this
	// line. Block comments count as whitespace, so a comment before code
	// does not change the indentation.
	Indent int
}

// keywords maps fixed words to their token kind.
// `let` and `mut` are NOT keywords: variables are Python-style now.
// `def` is kept only so the parser can hint that functions use `fn`.
var keywords = map[string]Kind{
	"fn":       FN,
	"def":      DEF,
	"return":   RETURN,
	"if":       IF,
	"else":     ELSE,
	"elif":     ELIF,
	"while":    WHILE,
	"for":      FOR,
	"in":       IN,
	"break":    BREAK,
	"continue": CONTINUE,
	"print":    PRINT,
	"const":    CONST,
	"struct":   STRUCT,
	"switch":   SWITCH,
	"case":     CASE,
	"step":     STEP,
	"use":      USE,
	"true":     TRUE,
	"false":    FALSE,
	"i32":      I32,
	"i64":      I64,
	"f64":      F64,
	"bool":     BOOL,
	"str":      STR,
}

// String returns a short name for error messages.
func (k Kind) String() string {
	switch k {
	case EOF:
		return "end of file"
	case NEWLINE:
		return "end of line"
	case IDENT:
		return "an identifier"
	case INT, FLOAT:
		return "a number"
	case STRING:
		return "a string"
	case BAD:
		return "an invalid character"
	case FN, DEF, RETURN, IF, ELSE, ELIF, WHILE, FOR, IN, BREAK, CONTINUE, PRINT, CONST, STRUCT, SWITCH, CASE, STEP, USE, TRUE, FALSE:
		return "keyword"
	case I32, I64, F64, BOOL, STR:
		return "type name"
	case LPAREN:
		return "`(`"
	case RPAREN:
		return "`)`"
	case LBRACE:
		return "`{`"
	case RBRACE:
		return "`}`"
	case LBRACKET:
		return "`[`"
	case RBRACKET:
		return "`]`"
	case COMMA:
		return "`,`"
	case COLON:
		return "`:`"
	case DOT:
		return "`.`"
	case DOTDOT:
		return "`..`"
	case DOTDOT_EQ:
		return "`..=`"
	case ARROW:
		return "`->`"
	case ASSIGN:
		return "`=`"
	case PLUS_ASSIGN:
		return "`+=`"
	case MINUS_ASSIGN:
		return "`-=`"
	case STAR_ASSIGN:
		return "`*=`"
	case SLASH_ASSIGN:
		return "`/=`"
	case PERCENT_ASSIGN:
		return "`%=`"
	case AMP_ASSIGN:
		return "`&=`"
	case PIPE_ASSIGN:
		return "`|=`"
	case CARET_ASSIGN:
		return "`^=`"
	case SHL_ASSIGN:
		return "`<<=`"
	case SHR_ASSIGN:
		return "`>>=`"
	case EQ:
		return "`==`"
	case NE:
		return "`!=`"
	case LT:
		return "`<`"
	case LE:
		return "`<=`"
	case GT:
		return "`>`"
	case GE:
		return "`>=`"
	case PLUS:
		return "`+`"
	case MINUS:
		return "`-`"
	case STAR:
		return "`*`"
	case SLASH:
		return "`/`"
	case PERCENT:
		return "`%`"
	case BANG:
		return "`!`"
	case AND:
		return "`&&`"
	case OR:
		return "`||`"
	case AMP:
		return "`&`"
	case PIPE:
		return "`|`"
	case CARET:
		return "`^`"
	case TILDE:
		return "`~`"
	case SHL:
		return "`<<`"
	case SHR:
		return "`>>`"
	}
	return fmt.Sprintf("token %d", int(k))
}

// Describe returns a short readable name for a token, for error messages.
// Words and symbols are written as the user wrote them.
func (t Token) Describe() string {
	switch t.Kind {
	case EOF:
		return "end of file"
	case NEWLINE:
		return "end of line"
	case IDENT:
		return fmt.Sprintf("`%s`", t.Text)
	case INT, FLOAT:
		return fmt.Sprintf("number `%s`", t.Text)
	case STRING:
		return "string"
	}
	return "`" + t.Text + "`"
}

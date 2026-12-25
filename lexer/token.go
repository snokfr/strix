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
	LET
	MUT
	FN
	RETURN
	IF
	ELSE
	WHILE
	FOR
	IN
	PRINT
	TRUE
	FALSE

	// Type keywords.
	I32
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
	COMMA
	COLON
	ARROW
	DOTDOT
	ASSIGN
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
)

// Token is one lexed item.
// Text is the source text, except for STRING where it is the decoded value.
// Len is the source length in runes.
type Token struct {
	Kind Kind
	Text string
	Pos  diag.Pos
	Len  int
}

// keywords maps fixed words to their token kind.
var keywords = map[string]Kind{
	"let":    LET,
	"mut":    MUT,
	"fn":     FN,
	"return": RETURN,
	"if":     IF,
	"else":   ELSE,
	"while":  WHILE,
	"for":    FOR,
	"in":     IN,
	"print":  PRINT,
	"true":   TRUE,
	"false":  FALSE,
	"i32":    I32,
	"f64":    F64,
	"bool":   BOOL,
	"str":    STR,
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
	case LET, MUT, FN, RETURN, IF, ELSE, WHILE, FOR, IN, PRINT, TRUE, FALSE:
		return "keyword"
	case I32, F64, BOOL, STR:
		return "type name"
	case LPAREN:
		return "`(`"
	case RPAREN:
		return "`)`"
	case LBRACE:
		return "`{`"
	case RBRACE:
		return "`}`"
	case COMMA:
		return "`,`"
	case COLON:
		return "`:`"
	case ARROW:
		return "`->`"
	case DOTDOT:
		return "`..`"
	case ASSIGN:
		return "`=`"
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
	case BAD:
		return fmt.Sprintf("`%s`", t.Text)
	}
	return "`" + t.Text + "`"
}

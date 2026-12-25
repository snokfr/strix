package lexer_test

import (
	"testing"

	"strix/diag"
	"strix/lexer"
)

func kinds(toks []lexer.Token) []lexer.Kind {
	out := make([]lexer.Kind, len(toks))
	for i, t := range toks {
		out[i] = t.Kind
	}
	return out
}

func sameKinds(got, want []lexer.Kind) bool {
	if len(got) != len(want) {
		return false
	}
	for i := range got {
		if got[i] != want[i] {
			return false
		}
	}
	return true
}

func TestLexTokens(t *testing.T) {
	src := "let mut x: i32 = 0x1F + 3.5\n// a comment\nx = x - 1"
	errs := diag.NewList("t.st", src)
	toks := lexer.Lex("t.st", src, errs)
	want := []lexer.Kind{
		lexer.LET, lexer.MUT, lexer.IDENT, lexer.COLON, lexer.I32, lexer.ASSIGN,
		lexer.INT, lexer.PLUS, lexer.FLOAT, lexer.NEWLINE,
		lexer.NEWLINE, // the comment line still ends with a newline
		lexer.IDENT, lexer.ASSIGN, lexer.IDENT, lexer.MINUS, lexer.INT,
		lexer.EOF,
	}
	if !sameKinds(kinds(toks), want) {
		t.Fatalf("token kinds:\n got %v\nwant %v", kinds(toks), want)
	}
	if errs.Len() != 0 {
		t.Fatalf("unexpected errors: %s", errs.Format(false))
	}
	if toks[6].Text != "0x1F" || toks[6].Pos.Line != 1 || toks[6].Pos.Col != 18 {
		t.Errorf("hex token = %q at %d:%d, want 0x1F at 1:18", toks[6].Text, toks[6].Pos.Line, toks[6].Pos.Col)
	}
	if toks[8].Text != "3.5" || toks[8].Pos.Col != 25 {
		t.Errorf("float token = %q at col %d, want 3.5 at col 25", toks[8].Text, toks[8].Pos.Col)
	}
	if toks[11].Pos.Line != 3 || toks[11].Pos.Col != 1 {
		t.Errorf("token after comment at %d:%d, want 3:1", toks[11].Pos.Line, toks[11].Pos.Col)
	}
}

func TestLexRangeDotDot(t *testing.T) {
	src := "0..10"
	errs := diag.NewList("t.st", src)
	toks := lexer.Lex("t.st", src, errs)
	want := []lexer.Kind{lexer.INT, lexer.DOTDOT, lexer.INT, lexer.EOF}
	if !sameKinds(kinds(toks), want) {
		t.Fatalf("`0..10` token kinds = %v, want %v", kinds(toks), want)
	}
}

func TestLexBadCharacterKeepsGoing(t *testing.T) {
	src := "let x: i32 = @\nlet y: i32 = 1\n"
	errs := diag.NewList("t.st", src)
	toks := lexer.Lex("t.st", src, errs)
	if errs.Len() != 1 {
		t.Fatalf("got %d errors, want 1:\n%s", errs.Len(), errs.Format(false))
	}
	lets := 0
	for _, tk := range toks {
		if tk.Kind == lexer.LET {
			lets++
		}
	}
	if lets != 2 {
		t.Errorf("lexer stopped after the bad character: found %d `let` tokens, want 2", lets)
	}
}

func TestLexStringKeepsRawEscapes(t *testing.T) {
	src := `print("a\nb \{x\}")`
	errs := diag.NewList("t.st", src)
	toks := lexer.Lex("t.st", src, errs)
	if errs.Len() != 0 {
		t.Fatalf("unexpected errors: %s", errs.Format(false))
	}
	if toks[2].Kind != lexer.STRING || toks[2].Text != `a\nb \{x\}` {
		t.Errorf("string token = %q, want raw text %q", toks[2].Text, `a\nb \{x\}`)
	}
}

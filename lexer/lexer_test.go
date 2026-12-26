package lexer_test

import (
	"strings"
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
	src := "x: i32 = 0x1F + 3.5\n// a comment\nx += 1"
	errs := diag.NewList("t.st", src)
	toks := lexer.Lex("t.st", src, errs)
	want := []lexer.Kind{
		lexer.IDENT, lexer.COLON, lexer.I32, lexer.ASSIGN,
		lexer.INT, lexer.PLUS, lexer.FLOAT, lexer.NEWLINE,
		lexer.NEWLINE, // the comment line still ends with a newline
		lexer.IDENT, lexer.PLUS_ASSIGN, lexer.INT,
		lexer.EOF,
	}
	if !sameKinds(kinds(toks), want) {
		t.Fatalf("token kinds:\n got %v\nwant %v", kinds(toks), want)
	}
	if errs.Len() != 0 {
		t.Fatalf("unexpected errors: %s", errs.Format(false))
	}
	if toks[4].Text != "0x1F" || toks[4].Pos.Line != 1 || toks[4].Pos.Col != 10 {
		t.Errorf("hex token = %q at %d:%d, want 0x1F at 1:10", toks[4].Text, toks[4].Pos.Line, toks[4].Pos.Col)
	}
	if toks[6].Text != "3.5" || toks[6].Pos.Col != 17 {
		t.Errorf("float token = %q at col %d, want 3.5 at col 17", toks[6].Text, toks[6].Pos.Col)
	}
	if toks[9].Pos.Line != 3 || toks[9].Pos.Col != 1 {
		t.Errorf("token after comment at %d:%d, want 3:1", toks[9].Pos.Line, toks[9].Pos.Col)
	}
}

func TestLexRangeAndNewOperators(t *testing.T) {
	src := "for i in 0..=5 { a[0] += 1 }"
	errs := diag.NewList("t.st", src)
	toks := lexer.Lex("t.st", src, errs)
	want := []lexer.Kind{
		lexer.FOR, lexer.IDENT, lexer.IN, lexer.INT, lexer.DOTDOT_EQ, lexer.INT, lexer.LBRACE,
		lexer.IDENT, lexer.LBRACKET, lexer.INT, lexer.RBRACKET, lexer.PLUS_ASSIGN, lexer.INT, lexer.RBRACE,
		lexer.EOF,
	}
	if !sameKinds(kinds(toks), want) {
		t.Fatalf("token kinds:\n got %v\nwant %v", kinds(toks), want)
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

func TestLexKeywords(t *testing.T) {
	src := "break continue const struct i64 let mut"
	errs := diag.NewList("t.st", src)
	toks := lexer.Lex("t.st", src, errs)
	want := []lexer.Kind{
		lexer.BREAK, lexer.CONTINUE, lexer.CONST, lexer.STRUCT, lexer.I64,
		lexer.IDENT, lexer.IDENT, // `let` and `mut` are plain names now
		lexer.EOF,
	}
	if !sameKinds(kinds(toks), want) {
		t.Fatalf("token kinds = %v, want %v", kinds(toks), want)
	}
}

func TestLexBadCharacterKeepsGoing(t *testing.T) {
	src := "x = @\ny = 1\n"
	errs := diag.NewList("t.st", src)
	toks := lexer.Lex("t.st", src, errs)
	if errs.Len() != 1 {
		t.Fatalf("got %d errors, want 1:\n%s", errs.Len(), errs.Format(false))
	}
	ints := 0
	for _, tk := range toks {
		if tk.Kind == lexer.INT {
			ints++
		}
	}
	if ints != 1 {
		t.Errorf("lexer stopped after the bad character: found %d numbers, want 1", ints)
	}
}

func TestLexBlockCommentSeparatorsAndBases(t *testing.T) {
	src := "a = 1_000 + 0b1010 + 0o17 + 0xFF_FF /* mid */\nb = 1_234.5_6\n/* two\nlines */\nc = 1\n"
	errs := diag.NewList("t.st", src)
	toks := lexer.Lex("t.st", src, errs)
	if errs.Len() != 0 {
		t.Fatalf("unexpected errors: %s", errs.Format(false))
	}
	var texts []string
	cLine, cCol := 0, 0
	for i, tk := range toks {
		if tk.Kind == lexer.EOF {
			break
		}
		if tk.Kind == lexer.IDENT && tk.Text == "c" && i+1 < len(toks) && toks[i+1].Kind == lexer.ASSIGN {
			cLine, cCol = tk.Pos.Line, tk.Pos.Col
		}
		if tk.Kind == lexer.INT || tk.Kind == lexer.FLOAT {
			texts = append(texts, tk.Text)
		}
	}
	want := []string{"1_000", "0b1010", "0o17", "0xFF_FF", "1_234.5_6", "1"}
	if strings.Join(texts, "|") != strings.Join(want, "|") {
		t.Errorf("number tokens = %v, want %v", texts, want)
	}
	if cLine != 5 || cCol != 1 {
		t.Errorf("token after block comment at %d:%d, want 5:1", cLine, cCol)
	}
}

func TestLexBlockCommentIndent(t *testing.T) {
	src := "    /* c */ x = 1\n/* d */ y = 2\n"
	errs := diag.NewList("t.st", src)
	toks := lexer.Lex("t.st", src, errs)
	if errs.Len() != 0 {
		t.Fatalf("unexpected errors: %s", errs.Format(false))
	}
	var xs, ys int
	foundX, foundY := false, false
	for i, tk := range toks {
		if tk.Kind == lexer.IDENT && tk.Text == "x" && i+1 < len(toks) && toks[i+1].Kind == lexer.ASSIGN {
			xs, foundX = tk.Indent, true
			if tk.Pos.Col != 13 {
				t.Errorf("x visual column = %d, want 13", tk.Pos.Col)
			}
		}
		if tk.Kind == lexer.IDENT && tk.Text == "y" && i+1 < len(toks) && toks[i+1].Kind == lexer.ASSIGN {
			ys, foundY = tk.Indent, true
		}
	}
	if !foundX || !foundY {
		t.Fatal("did not find x and y tokens")
	}
	if xs != 4 || ys != 0 {
		t.Errorf("logical indents = x:%d y:%d, want 4 and 0", xs, ys)
	}
}

func TestLexUnterminatedBlockComment(t *testing.T) {
	src := "x = 1\n/* never closed\ny = 2\n"
	errs := diag.NewList("t.st", src)
	lexer.Lex("t.st", src, errs)
	if errs.Len() != 1 {
		t.Fatalf("got %d errors, want 1:\n%s", errs.Len(), errs.Format(false))
	}
	if text := errs.Format(false); !strings.Contains(text, "unterminated block comment") {
		t.Errorf("error text = %s, want unterminated block comment", text)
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

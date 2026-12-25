package diag_test

import (
	"testing"

	"strix/diag"
)

func TestFormatSingleError(t *testing.T) {
	src := "let x: i32 = 1\nx = 2\n"
	l := diag.NewList("demo.st", src)
	l.Add(diag.Diag{
		Code: "E0301",
		Pos:  diag.Pos{Line: 2, Col: 1},
		Len:  1,
		Msg:  "cannot reassign `x`: it is not declared `mut`",
		Help: "declare it as `let mut x: i32 = ...`",
	})
	want := "error[E0301]: cannot reassign `x`: it is not declared `mut`\n" +
		" --> demo.st:2:1\n" +
		"  |\n" +
		"2 | x = 2\n" +
		"  | ^ help: declare it as `let mut x: i32 = ...`\n" +
		"  |\n"
	if got := l.Format(false); got != want {
		t.Errorf("Format mismatch\n--- got ---\n%s\n--- want ---\n%s", got, want)
	}
	if got := diag.Summary(l.Count(), "demo.st", false); got != "error: found 1 error in demo.st" {
		t.Errorf("Summary = %q", got)
	}
}

func TestFormatSortsAndClamps(t *testing.T) {
	src := "ab\n"
	l := diag.NewList("x.st", src)
	// Line 2 is past the end of the file, and the span is too long.
	l.Add(diag.Diag{Pos: diag.Pos{Line: 2, Col: 1}, Len: 5, Msg: "second"})
	l.Add(diag.Diag{Pos: diag.Pos{Line: 1, Col: 2}, Len: 9, Msg: "first"})
	got := l.Format(false)
	// The first error must come first, with its caret clamped to the line.
	want := "error: first\n" +
		" --> x.st:1:2\n" +
		"  |\n" +
		"1 | ab\n" +
		"  |  ^\n" +
		"  |\n" +
		"error: second\n" +
		" --> x.st:2:1\n" +
		"  |\n" +
		"2 | \n" +
		"  | ^\n" +
		"  |\n"
	if got != want {
		t.Errorf("Format mismatch\n--- got ---\n%s\n--- want ---\n%s", got, want)
	}
}

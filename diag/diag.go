// Package diag holds Strix diagnostics: errors with source positions, and a
// pretty printer that shows the source line and marks the bad span.
package diag

import (
	"fmt"
	"sort"
	"strconv"
	"strings"
)

// Pos is a source position. Line and Col count from 1. Col counts runes.
// File is the source file name. It is empty for positions made by hand; the
// error list then fills in its main file.
type Pos struct {
	File string
	Line int
	Col  int
}

// Diag is one error. Len is the number of runes to mark, at least 1.
type Diag struct {
	Code string
	Pos  Pos
	Len  int
	Msg  string
	Help string
}

// List collects every error for one program. File and Src are the main file;
// Sources holds the text of every file that was read, keyed by file name, so
// errors from imported libraries show their own line and source text.
type List struct {
	File    string
	Src     string
	Sources map[string]string
	Items   []Diag
}

// NewList makes an empty error list for a file.
func NewList(file, src string) *List {
	l := &List{File: file, Src: src, Sources: map[string]string{}}
	l.Sources[file] = src
	return l
}

// AddSource remembers the text of a library file, for error messages.
func (l *List) AddSource(file, src string) {
	if l.Sources == nil {
		l.Sources = map[string]string{}
	}
	if _, ok := l.Sources[file]; !ok {
		l.Sources[file] = src
	}
}

// sourceOf returns the text of a file, falling back to the main source.
func (l *List) sourceOf(file string) string {
	if l.Sources != nil {
		if src, ok := l.Sources[file]; ok {
			return src
		}
	}
	return l.Src
}

// Add appends an error. Len below 1 becomes 1 so every error marks something.
// A position without a file name gets the main file name.
func (l *List) Add(d Diag) {
	if d.Len < 1 {
		d.Len = 1
	}
	if d.Pos.File == "" {
		d.Pos.File = l.File
	}
	l.Items = append(l.Items, d)
}

// Len returns the number of errors.
func (l *List) Len() int { return len(l.Items) }

// HasErrors reports whether any error was added.
func (l *List) HasErrors() bool { return len(l.Items) > 0 }

// Count returns the number of errors after duplicates are removed.
func (l *List) Count() int { return len(l.sorted()) }

// Summary is the one-line total printed after the errors.
func Summary(n int, file string, color bool) string {
	var s string
	if n == 1 {
		s = fmt.Sprintf("found 1 error in %s", file)
	} else {
		s = fmt.Sprintf("found %d errors in %s", n, file)
	}
	if color {
		return "\x1b[1;31merror\x1b[0m: " + s
	}
	return "error: " + s
}

// sorted returns the errors in source order, with exact duplicates removed.
// Errors from the main file come first, then errors from library files in
// name order; inside a file they are sorted by line and column.
func (l *List) sorted() []Diag {
	out := make([]Diag, len(l.Items))
	copy(out, l.Items)
	rank := func(file string) int {
		if file == l.File || file == "" {
			return 0
		}
		return 1
	}
	sort.SliceStable(out, func(i, j int) bool {
		a, b := out[i], out[j]
		if rank(a.Pos.File) != rank(b.Pos.File) {
			return rank(a.Pos.File) < rank(b.Pos.File)
		}
		if a.Pos.File != b.Pos.File {
			return a.Pos.File < b.Pos.File
		}
		if a.Pos.Line != b.Pos.Line {
			return a.Pos.Line < b.Pos.Line
		}
		return a.Pos.Col < b.Pos.Col
	})
	dedup := out[:0]
	for i, d := range out {
		if i > 0 && d == out[i-1] {
			continue
		}
		dedup = append(dedup, d)
	}
	return dedup
}

// ansi wraps text in a color code when color is true.
func ansi(color bool, code, text string) string {
	if !color {
		return text
	}
	return "\x1b[" + code + "m" + text + "\x1b[0m"
}

// Format renders all errors as text. Use color=true only for a terminal.
func (l *List) Format(color bool) string {
	if len(l.Items) == 0 {
		return ""
	}
	items := l.sorted()
	lineCache := map[string][]string{}
	linesOf := func(file string) []string {
		if ls, ok := lineCache[file]; ok {
			return ls
		}
		ls := strings.Split(l.sourceOf(file), "\n")
		lineCache[file] = ls
		return ls
	}
	maxLine := 0
	for _, d := range items {
		if d.Pos.Line > maxLine {
			maxLine = d.Pos.Line
		}
	}
	w := len(strconv.Itoa(maxLine))

	red := func(s string) string { return ansi(color, "1;31", s) }
	bold := func(s string) string { return ansi(color, "1", s) }
	cyan := func(s string) string { return ansi(color, "36", s) }
	blue := func(s string) string { return ansi(color, "34", s) }
	green := func(s string) string { return ansi(color, "32", s) }

	var sb strings.Builder
	pad := strings.Repeat(" ", w)
	emptyGutter := blue(pad) + " " + blue("|")

	for _, d := range items {
		head := "error"
		if d.Code != "" {
			head += "[" + d.Code + "]"
		}
		file := d.Pos.File
		if file == "" {
			file = l.File
		}
		sb.WriteString(red(head) + ": " + bold(d.Msg) + "\n")
		sb.WriteString(pad + cyan("-->") + " " + file + ":" +
			strconv.Itoa(d.Pos.Line) + ":" + strconv.Itoa(d.Pos.Col) + "\n")
		sb.WriteString(emptyGutter + "\n")

		lines := linesOf(file)
		lineText := ""
		if d.Pos.Line >= 1 && d.Pos.Line <= len(lines) {
			lineText = strings.TrimRight(lines[d.Pos.Line-1], "\r")
		}
		runes := []rune(lineText)
		num := fmt.Sprintf("%*d", w, d.Pos.Line)
		sb.WriteString(blue(num) + " " + blue("|") + " " + lineText + "\n")

		// Clamp the caret span to the source line.
		start := d.Pos.Col - 1
		if start < 0 {
			start = 0
		}
		if start > len(runes) {
			start = len(runes)
		}
		length := d.Len
		if start+length > len(runes) {
			length = len(runes) - start
		}
		if length < 1 {
			length = 1
		}
		marks := strings.Repeat("^", length)
		caretLine := pad + " " + blue("|") + " " + strings.Repeat(" ", start) + red(marks)
		if d.Help != "" {
			caretLine += " " + green("help:") + " " + d.Help
		}
		sb.WriteString(caretLine + "\n")
		sb.WriteString(emptyGutter + "\n")
	}
	return sb.String()
}

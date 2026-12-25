//go:build windows

package main

import (
	"context"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"syscall"
	"testing"
	"time"
	"unsafe"
)

// This file tests the error colors and the build-anyway prompt in a REAL
// Windows console, not a simulated one.
//
// `go test` runs without a console (its stdout is a pipe), and AllocConsole
// can fail there. So TestConsoleColorsAndPrompt starts a copy of the test
// program in a new, hidden console window (CREATE_NEW_CONSOLE). The child,
// TestConsoleChild, writes the compiler output to CONOUT$ of that console,
// reads the screen buffer back, and checks the text and the cell colors.
// The parent fails if the child fails and shows the child's output.

const (
	consoleChildEnv  = "STRIX_CONSOLE_CHILD"
	consoleReportEnv = "STRIX_CONSOLE_REPORT"
)

// TestConsoleColorsAndPrompt checks colors and the build-anyway prompt in a
// real Windows console window (hidden while the test runs).
func TestConsoleColorsAndPrompt(t *testing.T) {
	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found; the console test builds a debug binary")
	}
	ctx, cancel := context.WithTimeout(context.Background(), 90*time.Second)
	defer cancel()
	report := filepath.Join(t.TempDir(), "report.txt")
	cmd := exec.CommandContext(ctx, os.Args[0], "-test.run=^TestConsoleChild$", "-test.v")
	cmd.Env = append(os.Environ(),
		consoleChildEnv+"=1",
		consoleReportEnv+"="+report,
		"TERM=xterm",
		"NO_COLOR=",
	)
	// 0x00000010 = CREATE_NEW_CONSOLE. HideWindow hides the new window.
	cmd.SysProcAttr = &syscall.SysProcAttr{CreationFlags: 0x00000010, HideWindow: true}
	out, err := cmd.CombinedOutput()
	if ctx.Err() == context.DeadlineExceeded {
		t.Fatalf("real-console child test did not finish in 90s (child process killed)\n%s", out)
	}
	if b, rerr := os.ReadFile(report); rerr == nil {
		if txt := strings.TrimSpace(string(b)); strings.HasPrefix(txt, "SKIP:") {
			t.Skip(txt)
		}
	}
	if err != nil {
		t.Fatalf("real-console child test failed: %v\n%s", err, out)
	}
}

// Console screen buffer structures and helpers.

type consoleCoord struct{ X, Y int16 }
type consoleRect struct{ Left, Top, Right, Bottom int16 }
type consoleScreenInfo struct {
	size       consoleCoord
	cursor     consoleCoord
	attributes uint16
	window     consoleRect
	maxWindow  consoleCoord
}

type screenLine struct {
	text string
	attr []uint16
}

type consoleScreen struct {
	kernel            *syscall.LazyDLL
	h                 syscall.Handle
	width, height     int
	winTop, winBottom int
}

func coordArg(x, y int16) uintptr {
	return uintptr(uint32(uint16(x)) | uint32(uint16(y))<<16)
}

func openConsoleScreen(f *os.File) (*consoleScreen, error) {
	k := syscall.NewLazyDLL("kernel32.dll")
	var info consoleScreenInfo
	r, _, e := k.NewProc("GetConsoleScreenBufferInfo").Call(uintptr(f.Fd()), uintptr(unsafe.Pointer(&info)))
	if r == 0 {
		return nil, e
	}
	return &consoleScreen{
		kernel:    k,
		h:         syscall.Handle(f.Fd()),
		width:     int(info.size.X),
		height:    int(info.size.Y),
		winTop:    int(info.window.Top),
		winBottom: int(info.window.Bottom),
	}, nil
}

// lines reads the rows of the console that hold the latest output (up to 40
// rows above the cursor), trimming trailing spaces. Reading from the cursor
// keeps the test working on a console window of any height.
func (s *consoleScreen) lines() []screenLine {
	var out []screenLine
	first, last := s.winTop, s.winBottom
	var info consoleScreenInfo
	if r, _, _ := s.kernel.NewProc("GetConsoleScreenBufferInfo").Call(uintptr(s.h), uintptr(unsafe.Pointer(&info))); r != 0 {
		s.width = int(info.size.X)
		last = int(info.cursor.Y)
		first = last - 40
		if first < 0 {
			first = 0
		}
		if first < int(info.window.Top) && last < int(info.window.Bottom) {
			first = int(info.window.Top)
		}
	}
	for y := first; y <= last; y++ {
		buf := make([]uint16, s.width)
		var n uint32
		r, _, _ := s.kernel.NewProc("ReadConsoleOutputCharacterW").Call(
			uintptr(s.h),
			uintptr(unsafe.Pointer(&buf[0])),
			uintptr(s.width),
			coordArg(0, int16(y)),
			uintptr(unsafe.Pointer(&n)),
		)
		if r == 0 || n == 0 {
			continue
		}
		attrs := make([]uint16, len(buf))
		var an uint32
		s.kernel.NewProc("ReadConsoleOutputAttribute").Call(
			uintptr(s.h),
			uintptr(unsafe.Pointer(&attrs[0])),
			uintptr(len(buf)),
			coordArg(0, int16(y)),
			uintptr(unsafe.Pointer(&an)),
		)
		text := syscall.UTF16ToString(buf[:n])
		text = strings.TrimRight(text, " \x00")
		if text == "" {
			out = append(out, screenLine{})
			continue
		}
		out = append(out, screenLine{text: text, attr: attrs[:len(text)]})
	}
	return out
}

// clear wipes the console screen and puts the cursor at the top left.
func (s *consoleScreen) clear() {
	total := uintptr(s.width * s.height)
	var n uint32
	s.kernel.NewProc("FillConsoleOutputCharacterW").Call(uintptr(s.h), uintptr(' '), total, coordArg(0, 0), uintptr(unsafe.Pointer(&n)))
	s.kernel.NewProc("FillConsoleOutputAttribute").Call(uintptr(s.h), 7, total, coordArg(0, 0), uintptr(unsafe.Pointer(&n)))
	s.kernel.NewProc("SetConsoleCursorPosition").Call(uintptr(s.h), coordArg(0, 0))
}

// Windows console attribute bits.
const (
	attrBlue      = 0x0001
	attrGreen     = 0x0002
	attrRed       = 0x0004
	attrIntensity = 0x0008
)

func isRed(a uint16) bool {
	return a&attrRed != 0 && a&(attrGreen|attrBlue) == 0
}

func isCyan(a uint16) bool {
	return a&(attrGreen|attrBlue) == attrGreen|attrBlue && a&attrRed == 0
}

func isBlue(a uint16) bool {
	return a&attrBlue != 0 && a&(attrGreen|attrRed) == 0
}

func isGreen(a uint16) bool {
	return a&attrGreen != 0 && a&(attrRed|attrBlue) == 0
}

func isPlain(a uint16) bool {
	return a&(attrRed|attrGreen|attrBlue) == attrRed|attrGreen|attrBlue && a&attrIntensity == 0
}

func findLine(lines []screenLine, substr string) int {
	for i, ln := range lines {
		if strings.Contains(ln.text, substr) {
			return i
		}
	}
	return -1
}

func screenText(lines []screenLine) string {
	parts := make([]string, len(lines))
	for i, ln := range lines {
		parts[i] = ln.text
	}
	return strings.Join(parts, "\n")
}

// checkColoredErrors checks the rendered error block and the summary on the
// console screen: the right text, and the right cell colors.
func checkColoredErrors(t *testing.T, lines []screenLine, label string) {
	t.Helper()
	all := screenText(lines)
	if strings.ContainsAny(all, "\x1b") || strings.Contains(all, "[1;31m") || strings.Contains(all, "[36m") {
		t.Fatalf("%s: raw color codes are on the screen; the console did not render them:\n%s", label, all)
	}

	// error[E0xxx]: the word `error[...]` is red.
	ei := findLine(lines, "error[")
	if ei < 0 {
		t.Fatalf("%s: no error line on the screen:\n%s", label, all)
	}
	ln := lines[ei]
	if !strings.HasPrefix(ln.text, "error[") {
		t.Fatalf("%s: error line does not start at the left edge: %q", label, ln.text)
	}
	for _, i := range []int{0, 1, 4, 5} {
		if !isRed(ln.attr[i]) {
			t.Errorf("%s: `error[` at cell %d is not red (attr 0x%x) in %q", label, i, ln.attr[i], ln.text)
		}
	}
	if colon := strings.IndexByte(ln.text, ':'); colon > 0 && !isPlain(ln.attr[colon]) {
		t.Errorf("%s: `:` after the error code should be plain (attr 0x%x)", label, ln.attr[colon])
	}
	// The message after `error[...]: ` is bold.
	msgStart := strings.Index(ln.text, ": ")
	if msgStart >= 0 && len(ln.text) > msgStart+2 {
		if a := ln.attr[msgStart+2]; a&attrIntensity == 0 {
			t.Errorf("%s: error message is not bold (attr 0x%x) in %q", label, a, ln.text)
		}
	}

	// -->: cyan (it follows the line-number gutter padding).
	ai := findLine(lines, "-->")
	if ai < 0 {
		t.Fatalf("%s: no `-->` line on the screen:\n%s", label, all)
	}
	al := lines[ai]
	arrow := strings.Index(al.text, "-->")
	for _, i := range []int{arrow, arrow + 1, arrow + 2} {
		if !isCyan(al.attr[i]) {
			t.Errorf("%s: `-->` cell %d is not cyan (attr 0x%x)", label, i, al.attr[i])
		}
	}

	// Source line: the line number and the `|` are blue; the code is plain.
	// The row after `-->` is the gutter, the row after that is the source.
	if ai+2 < len(lines) {
		sl := lines[ai+2]
		bar := strings.IndexByte(sl.text, '|')
		if bar > 0 {
			num := 0
			for num < bar && sl.text[num] == ' ' {
				num++
			}
			if !isBlue(sl.attr[num]) {
				t.Errorf("%s: line number is not blue (attr 0x%x) in %q", label, sl.attr[num], sl.text)
			}
			if !isBlue(sl.attr[bar]) {
				t.Errorf("%s: `|` is not blue (attr 0x%x) in %q", label, sl.attr[bar], sl.text)
			}
			if bar+2 < len(sl.text) && !isPlain(sl.attr[bar+2]) {
				t.Errorf("%s: source code should be plain (attr 0x%x) in %q", label, sl.attr[bar+2], sl.text)
			}
		}
	}

	// Caret line: the `^` marks are red and the `help:` label is green.
	ci := findLine(lines, "help:")
	if ci < 0 {
		t.Fatalf("%s: no `help:` line on the screen:\n%s", label, all)
	}
	cl := lines[ci]
	caret := strings.IndexByte(cl.text, '^')
	if caret < 0 {
		t.Fatalf("%s: no caret on the help line: %q", label, cl.text)
	}
	if !isRed(cl.attr[caret]) {
		t.Errorf("%s: caret is not red (attr 0x%x) in %q", label, cl.attr[caret], cl.text)
	}
	hi := strings.Index(cl.text, "help:")
	if !isGreen(cl.attr[hi]) {
		t.Errorf("%s: `help:` label is not green (attr 0x%x) in %q", label, cl.attr[hi], cl.text)
	}
	if hi+5 < len(cl.text) && !isPlain(cl.attr[hi+5]) {
		t.Errorf("%s: help text should be plain (attr 0x%x) in %q", label, cl.attr[hi+5], cl.text)
	}

	// Summary: `error` is red; the rest of the line is plain.
	si := -1
	for i := len(lines) - 1; i >= 0; i-- {
		if strings.HasPrefix(lines[i].text, "error: found") {
			si = i
			break
		}
	}
	if si < 0 {
		t.Fatalf("%s: no summary line on the screen:\n%s", label, all)
	}
	sl := lines[si]
	for _, i := range []int{0, 1, 4} {
		if !isRed(sl.attr[i]) {
			t.Errorf("%s: summary `error` cell %d is not red (attr 0x%x)", label, i, sl.attr[i])
		}
	}
	if rest := strings.Index(sl.text, ": found"); rest >= 0 {
		if !isPlain(sl.attr[rest]) {
			t.Errorf("%s: summary text after `error` should be plain (attr 0x%x)", label, sl.attr[rest])
		}
	}
}

// TestConsoleChild runs inside the new console window. It is skipped when
// started as a normal test.
func TestConsoleChild(t *testing.T) {
	if os.Getenv(consoleChildEnv) != "1" {
		t.Skip("helper: started by TestConsoleColorsAndPrompt in a hidden console")
	}
	report := os.Getenv(consoleReportEnv)
	fail := func(format string, args ...any) {
		msg := "FAIL: " + fmt.Sprintf(format, args...)
		if report != "" {
			_ = os.WriteFile(report, []byte(msg), 0o644)
		}
		t.Fatalf("%s", msg)
	}

	kernel := syscall.NewLazyDLL("kernel32.dll")
	hwnd, _, _ := kernel.NewProc("GetConsoleWindow").Call()
	if hwnd == 0 {
		if report != "" {
			_ = os.WriteFile(report, []byte("SKIP: the child process has no console window"), 0o644)
		}
		return
	}
	syscall.NewLazyDLL("user32.dll").NewProc("ShowWindow").Call(hwnd, 0) // SW_HIDE

	conout, err := os.OpenFile("CONOUT$", os.O_RDWR, 0)
	if err != nil {
		fail("cannot open CONOUT$: %v", err)
	}
	defer conout.Close()
	screen, err := openConsoleScreen(conout)
	if err != nil {
		fail("GetConsoleScreenBufferInfo: %v", err)
	}

	dir := t.TempDir()
	src := filepath.Join(dir, "bad.st")
	if err := os.WriteFile(src, []byte("const x = 1\nx = 2\nprint(\"x = {x}\")\n"), 0o644); err != nil {
		fail("write source: %v", err)
	}
	exeNo := filepath.Join(dir, "no.exe")
	exeYes := filepath.Join(dir, "yes.exe")

	// --- Run 1: answer Enter (shown as n) to the prompt. ---
	screen.clear()
	code := run([]string{src, "-o", exeNo}, strings.NewReader("n\n"), true, conout, conout)
	lines := screen.lines()
	all := screenText(lines)
	if code != 1 {
		fail("answer n: exit code = %d, want 1\nscreen:\n%s", code, all)
	}
	checkColoredErrors(t, lines, "answer n")
	if !strings.Contains(all, "Errors were found. Build anyway? [y/N]") {
		fail("answer n: prompt text is not on the console screen:\n%s", all)
	}
	if strings.Contains(all, "debug build") || strings.Contains(all, "compiled") {
		fail("answer n: the build must not run:\n%s", all)
	}
	if _, err := os.Stat(exeNo); err == nil {
		fail("answer n: binary %s was written", exeNo)
	}

	// --- Run 2: clear the console, answer y to the prompt. ---
	screen.clear()
	code = run([]string{src, "-o", exeYes}, strings.NewReader("y\n"), true, conout, conout)
	lines = screen.lines()
	all = screenText(lines)
	if code != 0 {
		fail("answer y: exit code = %d, want 0\nscreen:\n%s", code, all)
	}
	checkColoredErrors(t, lines, "answer y")
	if !strings.Contains(all, "Errors were found. Build anyway? [y/N]") {
		fail("answer y: prompt text is not on the console screen:\n%s", all)
	}
	if !strings.Contains(all, "note: building with errors (debug build)") {
		fail("answer y: debug-build note is not on the console screen:\n%s", all)
	}
	if !strings.Contains(all, "compiled ") {
		fail("answer y: `compiled` message is not on the console screen:\n%s", all)
	}
	if _, err := os.Stat(exeYes); err != nil {
		fail("answer y: binary was not written: %v\nscreen:\n%s", err, all)
	}
	// The debug build runs the code as written.
	out, err := exec.Command(exeYes).CombinedOutput()
	if err != nil {
		fail("answer y: run debug build: %v\n%s", err, out)
	}
	if strings.TrimSpace(string(out)) != "x = 2" {
		fail("answer y: debug build output = %q, want %q", strings.TrimSpace(string(out)), "x = 2")
	}

	if report != "" {
		_ = os.WriteFile(report, []byte("OK"), 0o644)
	}
}

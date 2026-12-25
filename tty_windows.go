//go:build windows

package main

import (
	"os"
	"strings"
	"syscall"
)

const (
	enableProcessedOutput           = 0x0001
	enableVirtualTerminalProcessing = 0x0004
)

// consoleMode returns the output mode of a real console handle.
func consoleMode(f *os.File) (uint32, bool) {
	var mode uint32
	if syscall.GetConsoleMode(syscall.Handle(f.Fd()), &mode) == nil {
		return mode, true
	}
	return 0, false
}

// setConsoleMode sets the output mode of a real console handle.
func setConsoleMode(f *os.File, mode uint32) bool {
	r, _, _ := syscall.NewLazyDLL("kernel32.dll").NewProc("SetConsoleMode").Call(uintptr(f.Fd()), uintptr(mode))
	return r != 0
}

// isTerminal reports whether f is a real console. A file, a pipe, or the NUL
// device is not a terminal. On Windows, Git Bash uses pipes, so output there
// counts as piped: no colors and no build prompt.
func isTerminal(f *os.File) bool {
	if _, ok := consoleMode(f); ok {
		return true
	}
	fi, err := f.Stat()
	if err != nil {
		return false
	}
	name := strings.ToUpper(fi.Name())
	if name == "NUL" || name == "/DEV/NULL" {
		return false
	}
	return fi.Mode()&os.ModeCharDevice != 0
}

// colorSupported reports whether f can show ANSI colors. On a Windows console
// it first turns on virtual terminal processing; without that, older consoles
// print the color codes as raw text.
func colorSupported(f *os.File) bool {
	if !isTerminal(f) {
		return false
	}
	if mode, ok := consoleMode(f); ok {
		setConsoleMode(f, mode|enableProcessedOutput|enableVirtualTerminalProcessing)
	}
	return true
}

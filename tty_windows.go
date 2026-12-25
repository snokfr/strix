//go:build windows

package main

import (
	"os"
	"strings"
	"syscall"
)

// isTerminal reports whether f is a real console. A file, a pipe, or the NUL
// device is not a terminal. On Windows, Git Bash uses pipes, so output there
// counts as piped: no colors and no build prompt.
func isTerminal(f *os.File) bool {
	var mode uint32
	if syscall.GetConsoleMode(syscall.Handle(f.Fd()), &mode) == nil {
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

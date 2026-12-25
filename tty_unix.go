//go:build !windows

package main

import "os"

// isTerminal reports whether f is a terminal, not a file or a pipe.
func isTerminal(f *os.File) bool {
	fi, err := f.Stat()
	if err != nil {
		return false
	}
	return fi.Mode()&os.ModeCharDevice != 0
}

// colorSupported reports whether f can show ANSI colors. Terminals on Linux
// and macOS understand them already.
func colorSupported(f *os.File) bool {
	return isTerminal(f)
}

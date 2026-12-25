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

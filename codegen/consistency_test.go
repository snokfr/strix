package codegen

import (
	"testing"

	"strix/check"
)

// TestBuiltinNamesReserved makes sure a variable with a built-in name is always
// renamed in the generated C, so it cannot hide a helper or C library call.
// New built-ins must also be added to reservedNames.
func TestBuiltinNamesReserved(t *testing.T) {
	for _, name := range check.BuiltinNames() {
		if !reservedNames[name] {
			t.Errorf("built-in %q is missing from codegen reservedNames", name)
		}
	}
}

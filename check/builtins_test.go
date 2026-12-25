package check

import (
	"testing"

	"strix/ast"
)

// TestCapBuiltinsMatchBuiltins keeps the v8.0 argument-type table in step with
// the arity table. checkBuiltin indexes argTypes by capBuiltins.args, so a
// mismatch could check the wrong arguments or panic.
func TestCapBuiltinsMatchBuiltins(t *testing.T) {
	for name, cb := range capBuiltins {
		b, ok := builtins[name]
		if !ok {
			t.Errorf("capBuiltins[%q] has no entry in builtins", name)
			continue
		}
		if b.minArgs != len(cb.args) || b.maxArgs != len(cb.args) {
			t.Errorf("%s: builtins allows %d..%d arguments, capBuiltins has %d", name, b.minArgs, b.maxArgs, len(cb.args))
		}
		if cb.usage == "" {
			t.Errorf("%s: capBuiltins has empty usage text", name)
		}
		if cb.ret.Kind == ast.TypeInvalid {
			t.Errorf("%s: capBuiltins has an invalid return type", name)
		}
		for i, kind := range cb.args {
			if kind != ast.TypeStr && kind != ast.TypeI32 {
				t.Errorf("%s: argument %d has unexpected kind %v", name, i+1, kind)
			}
		}
	}
}

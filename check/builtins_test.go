package check

import (
	"os"
	"strings"
	"testing"

	"strix/ast"
)

// TestCapBuiltinsMatchBuiltins keeps the fixed-argument table in step with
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
		got, ok := inferBuiltinType(name, nil)
		if !ok || !got.Equal(cb.ret) {
			t.Errorf("%s: inferBuiltinType with fixed args = (%s, %v), want (%s, true)", name, got, ok, cb.ret)
		}
	}
}

// TestInferCoversEveryBuiltin catches the mistake of adding a built-in to the
// arity table without giving it an inference rule. Fixed-argument built-ins
// use capBuiltins directly (checked by inferBuiltinType above). Every other
// built-in needs its name in a case of inferBuiltinType in infer.go.
func TestInferCoversEveryBuiltin(t *testing.T) {
	src, err := os.ReadFile("infer.go")
	if err != nil {
		t.Fatal(err)
	}
	text := string(src)
	for _, name := range BuiltinNames() {
		if _, ok := capBuiltins[name]; ok {
			continue
		}
		if !strings.Contains(text, `"`+name+`"`) {
			t.Errorf("built-in %q is not in capBuiltins and has no inferBuiltinType case in infer.go", name)
		}
	}
}

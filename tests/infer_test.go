package tests

import (
	"fmt"
	"strings"
	"testing"

	"strix/driver"
)

// TestDeepInferenceChain checks that a long chain of `def` functions that only
// return the next function's value still gets every type. A flat round limit
// that is too low would wrongly report E0358 for the first functions.
func TestDeepInferenceChain(t *testing.T) {
	const depth = 320
	var b strings.Builder
	// Names use a `g` prefix: `f64` would be the f64 keyword, not a name.
	for i := 0; i < depth; i++ {
		fmt.Fprintf(&b, "def g%d():\n    return g%d()\n\n", i, i+1)
	}
	fmt.Fprintf(&b, "def g%d():\n    return 1\n\nprint(g0())\n", depth)
	res := driver.Run("deep.st", b.String())
	if res.Errors.HasErrors() {
		t.Fatalf("deep chain reported errors:\n%s", res.Errors.Format(false))
	}
	if !res.CanBuild {
		t.Fatal("deep chain did not generate C")
	}
	if !strings.Contains(res.C, "int32_t g0(void)") {
		t.Errorf("g0 was not inferred as returning i32")
	}
}

package check

import (
	"fmt"

	"strix/ast"
	"strix/diag"
)

// This file infers the types that a Python-style function leaves out:
//
//   - a parameter with no `: type` takes the type of the values used when the
//     function is called (`fn greet(name):` + `greet("Ada")` makes `name` a str);
//   - a function with no `-> type` takes its return type from its `return` values
//     (no `return` value at all means the function returns nothing).
//
// The types are found by repeating a light walk over the whole program until
// nothing changes. The normal checker then runs on the program with all types
// filled in, and reports the real errors.

type fnState struct {
	fn        *ast.FnDecl
	params    []ast.Type
	paramLit  []bool // i32 that came only from integer literals so far
	paramFlex []bool // i64 that came only from integer literals so far (can drop to i32)
	conflict  []bool // an inference error was already recorded for this param
	ret       ast.Type
	retLit    bool
	// sawValueRet is true when the function has a `return <value>`.
	sawValueRet bool
}

type inferDiag struct {
	pos    diag.Pos
	length int
	code   string
	msg    string
	help   string
}

type inferer struct {
	c       *Checker
	states  map[string]*fnState
	list    []*fnState
	changed bool
	pending []inferDiag
}

// inferFuncTypes fills in missing parameter types and inferred return types
// in prog, before the normal checks run.
func (c *Checker) inferFuncTypes(prog *ast.Program) {
	in := &inferer{c: c, states: map[string]*fnState{}}
	need := false
	for _, fn := range prog.Funcs {
		if c.funcs[fn.Name] != fn {
			continue // duplicate or bad name: reported by collectFuncs
		}
		fs := &fnState{
			fn:        fn,
			params:    make([]ast.Type, len(fn.Params)),
			paramLit:  make([]bool, len(fn.Params)),
			paramFlex: make([]bool, len(fn.Params)),
			conflict:  make([]bool, len(fn.Params)),
			ret:       fn.RetType,
		}
		c.inferred[fn] = true
		if fn.InferRet {
			fs.ret = ast.InvalidType
		}
		for i, p := range fn.Params {
			fs.params[i] = p.Type // InvalidType when the type was left out
			if p.Type.Kind == ast.TypeInvalid {
				need = true
			}
		}
		if fn.InferRet {
			need = true
		}
		in.states[fn.Name] = fs
		in.list = append(in.list, fs)
	}
	if !need {
		return
	}

	// Each type slot can change only a few times (unknown -> literal-only ->
	// real type, or literal-only i64 -> i64 or i32). Give the walk enough
	// rounds for long call chains: every round can resolve one more link.
	slots := 0
	for _, fs := range in.list {
		slots += len(fs.params) + 1
	}
	maxRounds := 4*slots + 20
	for iter := 0; iter < maxRounds; iter++ {
		in.changed = false
		// Top-level statements first: their calls often give the first clue.
		top := map[string]ast.Type{}
		for _, s := range prog.Stmts {
			in.stmt(s, top, nil)
		}
		for _, fs := range in.list {
			env := map[string]ast.Type{}
			for i, p := range fs.fn.Params {
				if p.Type.Kind == ast.TypeInvalid {
					env[p.Name] = fs.params[i]
				} else {
					env[p.Name] = p.Type
				}
			}
			for _, s := range fs.fn.Body.Stmts {
				in.stmt(s, env, fs)
			}
		}
		if !in.changed {
			break
		}
	}

	// Write the results back into the AST.
	for _, fs := range in.list {
		fn := fs.fn
		for i := range fn.Params {
			if fn.Params[i].Type.Kind == ast.TypeInvalid && fs.params[i].Kind != ast.TypeInvalid {
				fn.Params[i].Type = fs.params[i]
			}
		}
		if fn.InferRet && fn.RetType.Kind == ast.TypeInvalid {
			switch {
			case fs.ret.Kind != ast.TypeInvalid:
				fn.RetType = fs.ret
			case !fs.sawValueRet:
				fn.RetType = ast.VoidType // no return value: returns nothing
			}
			// Otherwise RetType stays InvalidType and checkFn reports E0358.
		}
	}
	for _, d := range in.pending {
		in.c.errAt(d.pos, d.length, d.code, d.msg, d.help)
	}
}

// copyEnv makes a child scope for an inner block.
func copyEnv(env map[string]ast.Type) map[string]ast.Type {
	out := make(map[string]ast.Type, len(env))
	for k, v := range env {
		out[k] = v
	}
	return out
}

func (in *inferer) block(b *ast.BlockStmt, env map[string]ast.Type, fs *fnState) {
	if b == nil {
		return
	}
	inner := copyEnv(env)
	for _, s := range b.Stmts {
		in.stmt(s, inner, fs)
	}
}

// unifyParam records the type of one argument passed to an untyped parameter.
// lit is true for an integer literal (small or big). anyI64 is true when the
// call has an i64 argument: a small literal then fits i64 too, but only while
// the parameter is not already a real i32.
func (in *inferer) unifyParam(fs *fnState, i int, arg ast.Type, lit, anyI64 bool) {
	if arg.Kind == ast.TypeInvalid || fs.conflict[i] {
		return
	}
	if fs.fn.Params[i].Type.Kind != ast.TypeInvalid {
		return // the type was written in the code; the normal check handles it
	}
	cur := fs.params[i]
	curLit := fs.paramLit[i]
	curFlex := fs.paramFlex[i]
	set := func(t ast.Type, fromLit, flex bool) {
		if fs.params[i] != t {
			fs.params[i] = t
			in.changed = true
		}
		fs.paramLit[i] = fromLit
		fs.paramFlex[i] = flex
	}
	if cur.Kind == ast.TypeInvalid {
		switch {
		case lit && arg.Kind == ast.TypeI32 && anyI64:
			set(ast.I64Type, false, true) // small literal in an i64 call
		case lit && arg.Kind == ast.TypeI32:
			set(ast.I32Type, true, false)
		default:
			set(arg, false, false)
		}
		return
	}
	if lit && arg.Kind == ast.TypeI32 {
		// Small integer literal: fits i32 and adapts to i64.
		switch {
		case cur.Kind == ast.TypeI32 && curLit && anyI64:
			set(ast.I64Type, false, true) // literal-only param follows the i64 call
			return
		case cur.Kind == ast.TypeI32 || cur.Kind == ast.TypeI64:
			return
		}
	} else if lit && arg.Kind == ast.TypeI64 {
		// Big integer literal: must be i64.
		switch {
		case cur.Kind == ast.TypeI64:
			if curFlex {
				set(ast.I64Type, false, false) // a big literal settles it as i64
			}
			return
		case cur.Kind == ast.TypeI32 && curLit:
			set(ast.I64Type, false, false)
			return
		}
	} else {
		// A real value.
		switch {
		case cur.Equal(arg):
			if curLit {
				fs.paramLit[i] = false
			}
			fs.paramFlex[i] = false
			return
		case cur.Kind == ast.TypeI32 && arg.Kind == ast.TypeI64 && (curLit || curFlex):
			set(ast.I64Type, false, false)
			return
		case cur.Kind == ast.TypeI32 && curLit && arg.Kind == ast.TypeI32:
			set(ast.I32Type, false, false)
			return
		case curFlex && arg.Kind == ast.TypeI32:
			set(ast.I32Type, false, false) // a real i32 value: drop to i32
			return
		}
	}
	// Two different types were passed for one parameter.
	fs.conflict[i] = true
	p := fs.fn.Params[i]
	in.pending = append(in.pending, inferDiag{
		pos:    p.NamePos,
		length: len([]rune(p.Name)),
		code:   "E0355",
		msg: fmt.Sprintf("cannot tell the type of parameter `%s` of `%s`: it gets `%s` in one call and `%s` in another",
			p.Name, fnLabel(fs.fn), cur, arg),
		help: fmt.Sprintf("convert one of the call values, or write `%s: i32` (or another type) to set the type", p.Name),
	})
}

// unifyRet records the type of one returned value of an inferred function.
func (in *inferer) unifyRet(fs *fnState, t ast.Type, lit bool) {
	if t.Kind == ast.TypeInvalid || t.Kind == ast.TypeVoid {
		return
	}
	cur := fs.ret
	set := func(nt ast.Type, fromLit bool) {
		if fs.ret != nt {
			fs.ret = nt
			in.changed = true
		}
		fs.retLit = fromLit
	}
	if cur.Kind == ast.TypeInvalid {
		if lit && t.Kind == ast.TypeI32 {
			set(ast.I32Type, true)
		} else if lit && t.Kind == ast.TypeI64 {
			set(ast.I64Type, true)
		} else {
			set(t, false)
		}
		return
	}
	if lit {
		switch {
		case t.Kind == ast.TypeI32 && (cur.Kind == ast.TypeI32 || cur.Kind == ast.TypeI64):
			return
		case t.Kind == ast.TypeI64 && cur.Kind == ast.TypeI64:
			return
		case t.Kind == ast.TypeI64 && cur.Kind == ast.TypeI32 && fs.retLit:
			set(ast.I64Type, false)
			return
		}
		return // a different return type: keep the first; checkReturn reports it
	}
	if cur.Equal(t) {
		fs.retLit = false
		return
	}
	if cur.Kind == ast.TypeI32 && fs.retLit && t.Kind == ast.TypeI64 {
		set(ast.I64Type, false)
	}
	// Any other difference: keep the first type. The normal check then reports
	// the return with the wrong type (E0333).
}

func (in *inferer) stmt(s ast.Stmt, env map[string]ast.Type, fs *fnState) {
	switch st := s.(type) {
	case *ast.DeclStmt:
		vt := in.typeOf(st.Value, env)
		t := vt
		if st.Type.Kind != ast.TypeInvalid {
			t = st.Type
			if t.Kind == ast.TypeArray && t.Len == 0 && vt.Kind == ast.TypeArray {
				t = vt // take the length from the value
			}
		}
		env[st.Name] = t
	case *ast.AssignStmt:
		if id, ok := st.Target.(*ast.IdentExpr); ok && st.Op == "=" {
			vt := in.typeOf(st.Value, env)
			if _, exists := env[id.Name]; !exists {
				env[id.Name] = vt
			}
			return
		}
		in.typeOf(st.Target, env)
		in.typeOf(st.Value, env)
	case *ast.IfStmt:
		in.typeOf(st.Cond, env)
		in.block(st.Then, env, fs)
		switch e := st.Else.(type) {
		case *ast.BlockStmt:
			in.block(e, env, fs)
		case *ast.IfStmt:
			in.stmt(e, env, fs)
		}
	case *ast.WhileStmt:
		in.typeOf(st.Cond, env)
		in.block(st.Body, env, fs)
	case *ast.ForRangeStmt:
		in.typeOf(st.Start, env)
		in.typeOf(st.End, env)
		if st.Step != nil {
			in.typeOf(st.Step, env)
		}
		inner := copyEnv(env)
		inner[st.Var] = ast.I32Type
		for _, b := range st.Body.Stmts {
			in.stmt(b, inner, fs)
		}
	case *ast.ForEachStmt:
		it := in.typeOf(st.Iter, env)
		inner := copyEnv(env)
		elem := ast.InvalidType
		if it.Kind == ast.TypeArray && it.Elem != nil {
			elem = *it.Elem
		}
		inner[st.Var] = elem
		for _, b := range st.Body.Stmts {
			in.stmt(b, inner, fs)
		}
	case *ast.SwitchStmt:
		in.typeOf(st.Value, env)
		for _, cs := range st.Cases {
			for _, v := range cs.Values {
				in.typeOf(v, env)
			}
			in.block(cs.Body, env, fs)
		}
		if st.Else != nil {
			in.block(st.Else, env, fs)
		}
	case *ast.ReturnStmt:
		if fs == nil {
			return
		}
		if st.Value == nil {
			return
		}
		fs.sawValueRet = true
		vt := in.typeOf(st.Value, env)
		if fs.fn.InferRet {
			in.unifyRet(fs, vt, isIntLitLike(st.Value))
		}
	case *ast.PrintStmt:
		for _, part := range st.Parts {
			if part.Expr != nil {
				in.typeOf(part.Expr, env)
			}
		}
	case *ast.BlockStmt:
		in.block(st, env, fs)
	case *ast.ExprStmt:
		in.typeOf(st.X, env)
	}
}

// inferBuiltinType gives the result type of a built-in call when it is known.
// The normal checker still reports wrong argument types.
func inferBuiltinType(name string, args []ast.Type) (ast.Type, bool) {
	switch name {
	case "abs":
		if len(args) == 1 && args[0].IsNumber() {
			return args[0], true
		}
	case "sqrt", "floor", "ceil", "round", "sin", "cos", "tan", "log", "log2", "log10", "exp", "pow", "atan", "asin", "acos", "sinh", "cosh", "tanh", "degrees", "radians", "atan2", "trunc", "cbrt", "log1p", "expm1", "fmod", "fmin", "fmax", "copysign", "random_float", "asinh", "acosh", "atanh", "dist", "logn":
		return ast.F64Type, true
	case "min", "max":
		if len(args) == 2 && args[0].Kind != ast.TypeInvalid && args[1].Kind != ast.TypeInvalid &&
			args[0].IsNumber() && args[1].IsNumber() {
			switch {
			case args[0].Kind == ast.TypeI64 || args[1].Kind == ast.TypeI64:
				return ast.I64Type, true
			case args[0].Kind == ast.TypeF64 || args[1].Kind == ast.TypeF64:
				if args[0].Kind == ast.TypeF64 && args[1].Kind == ast.TypeF64 {
					return ast.F64Type, true
				}
				return ast.InvalidType, false
			case args[0].Kind == args[1].Kind:
				return args[0], true
			}
		}
	case "upper", "lower", "trim", "trim_start", "trim_end", "reverse", "repeat", "str", "read_line", "chr", "substr", "char_at":
		return ast.StrType, true
	case "contains", "starts_with", "ends_with":
		return ast.BoolType, true
	case "index_of", "last_index_of", "len", "read_int", "ord", "parse_int":
		return ast.I32Type, true
	case "read_f64", "parse_float":
		return ast.F64Type, true
	case "exit":
		return ast.VoidType, true
	case "join_text":
		if len(args) == 2 && args[0].Kind == ast.TypeArray && args[0].Elem != nil &&
			args[0].Elem.Kind == ast.TypeStr && args[1].Kind == ast.TypeStr {
			return ast.StrType, true
		}
	case "sum":
		if len(args) == 1 && args[0].Kind == ast.TypeArray && args[0].Elem != nil && args[0].Elem.IsNumber() {
			return *args[0].Elem, true
		}
	case "sort":
		if len(args) == 1 && args[0].Kind == ast.TypeArray && args[0].Elem != nil {
			switch args[0].Elem.Kind {
			case ast.TypeI32, ast.TypeI64, ast.TypeF64, ast.TypeStr:
				return ast.VoidType, true
			}
		}
	}
	if cb, ok := capBuiltins[name]; ok {
		return cb.ret, true
	}
	if _, ok := builtins[name]; ok {
		return ast.InvalidType, false
	}
	return ast.InvalidType, false
}

func inferBinaryResult(op string, lt, rt ast.Type) ast.Type {
	if lt.Kind == ast.TypeInvalid || rt.Kind == ast.TypeInvalid {
		return ast.InvalidType
	}
	switch op {
	case "+":
		if lt.Kind == ast.TypeStr && rt.Kind == ast.TypeStr {
			return ast.StrType
		}
		if lt.IsNumber() && lt.Kind == rt.Kind {
			return lt
		}
	case "-", "*", "/", "%":
		if lt.IsNumber() && lt.Kind == rt.Kind {
			return lt
		}
	case "&", "|", "^", "<<", ">>":
		if lt.IsInt() && lt.Kind == rt.Kind {
			return lt
		}
	case "==", "!=":
		if lt.IsPrimitive() && rt.IsPrimitive() && lt.Kind == rt.Kind {
			return ast.BoolType
		}
	case "<", "<=", ">", ">=":
		if (lt.IsNumber() && rt.IsNumber() && lt.Kind == rt.Kind) || (lt.Kind == ast.TypeStr && rt.Kind == ast.TypeStr) {
			return ast.BoolType
		}
	case "&&", "||":
		if lt.Kind == ast.TypeBool && rt.Kind == ast.TypeBool {
			return ast.BoolType
		}
	case "in":
		if rt.Kind == ast.TypeStr && lt.Kind == ast.TypeStr {
			return ast.BoolType
		}
		if rt.Kind == ast.TypeArray && rt.Elem != nil && lt.Equal(*rt.Elem) {
			return ast.BoolType
		}
	}
	return ast.InvalidType
}

// typeOf gives the type of an expression while inferring. It also records the
// argument types of calls to user functions. Unknown is InvalidType.
func (in *inferer) typeOf(e ast.Expr, env map[string]ast.Type) ast.Type {
	switch x := e.(type) {
	case *ast.IntLitExpr:
		if x.Value > maxI32 {
			return ast.I64Type
		}
		return ast.I32Type
	case *ast.FloatLitExpr:
		return ast.F64Type
	case *ast.BoolLitExpr:
		return ast.BoolType
	case *ast.StringLitExpr:
		for _, part := range x.Parts {
			if part.Expr != nil {
				in.typeOf(part.Expr, env)
			}
		}
		return ast.StrType
	case *ast.IdentExpr:
		if t, ok := env[x.Name]; ok {
			return t
		}
		return ast.InvalidType
	case *ast.UnaryExpr:
		t := in.typeOf(x.X, env)
		if t.Kind == ast.TypeInvalid {
			return ast.InvalidType
		}
		switch x.Op {
		case "!":
			if t.Kind == ast.TypeBool {
				return ast.BoolType
			}
		case "~":
			if t.IsInt() {
				return t
			}
		case "-":
			if t.IsNumber() {
				return t
			}
		}
		return ast.InvalidType
	case *ast.BinaryExpr:
		lt := in.typeOf(x.Left, env)
		rt := in.typeOf(x.Right, env)
		// An integer literal next to an i64 value becomes i64 too.
		if isIntLitLike(x.Left) && rt.Kind == ast.TypeI64 {
			lt = ast.I64Type
		}
		if isIntLitLike(x.Right) && lt.Kind == ast.TypeI64 {
			rt = ast.I64Type
		}
		return inferBinaryResult(x.Op, lt, rt)
	case *ast.CondExpr:
		in.typeOf(x.Cond, env)
		tt := in.typeOf(x.Then, env)
		et := in.typeOf(x.Else, env)
		if tt.Kind == ast.TypeI32 && et.Kind == ast.TypeI64 {
			return et
		}
		if tt.Kind == ast.TypeI64 && et.Kind == ast.TypeI32 {
			return tt
		}
		if tt.Kind != ast.TypeInvalid {
			return tt
		}
		return et
	case *ast.CastExpr:
		in.typeOf(x.X, env)
		return x.Type
	case *ast.IndexExpr:
		bt := in.typeOf(x.X, env)
		in.typeOf(x.Index, env)
		if bt.Kind == ast.TypeStr {
			return ast.StrType
		}
		if bt.Kind == ast.TypeArray && bt.Elem != nil {
			return *bt.Elem
		}
		return ast.InvalidType
	case *ast.SliceExpr:
		bt := in.typeOf(x.X, env)
		if x.Start != nil {
			in.typeOf(x.Start, env)
		}
		if x.End != nil {
			in.typeOf(x.End, env)
		}
		if bt.Kind == ast.TypeStr {
			return ast.StrType
		}
		return ast.InvalidType
	case *ast.FieldExpr:
		bt := in.typeOf(x.X, env)
		if bt.Kind == ast.TypeStruct {
			if si, ok := in.c.structs[bt.Name]; ok {
				if ft, ok := si.fields[x.Field]; ok {
					return ft
				}
			}
		}
		if x.Field == "len" && (bt.Kind == ast.TypeArray || bt.Kind == ast.TypeStr) {
			return ast.I32Type
		}
		return ast.InvalidType
	case *ast.ArrayLitExpr:
		var types []ast.Type
		var elems []ast.Expr
		for _, el := range x.Elems {
			types = append(types, in.typeOf(el, env))
			elems = append(elems, el)
		}
		elem := ast.InvalidType
		have := false
		for i, el := range elems {
			if isIntLitLike(el) {
				continue
			}
			t := types[i]
			if t.Kind == ast.TypeInvalid {
				return ast.InvalidType
			}
			if !have {
				elem = t
				have = true
			} else if !elem.Equal(t) {
				return ast.InvalidType
			}
		}
		if !have {
			elem = ast.I32Type
			for _, el := range elems {
				if isIntLitLike(el) && intLitValue(el) > maxI32 {
					elem = ast.I64Type
				}
			}
		}
		return ast.ArrayOf(elem, len(x.Elems))
	case *ast.StructLitExpr:
		for _, f := range x.Fields {
			in.typeOf(f.Value, env)
		}
		if _, ok := in.c.structs[x.TypeName]; ok {
			return ast.NamedType(x.TypeName)
		}
		return ast.InvalidType
	case *ast.CallExpr:
		argTypes := make([]ast.Type, len(x.Args))
		for i, a := range x.Args {
			argTypes[i] = in.typeOf(a, env)
		}
		if fs, ok := in.states[x.Name]; ok && fs.fn == in.c.funcs[x.Name] {
			// One i64 value in a call: small integer literals in the same call
			// fit i64 too (`add(big, 1)`), so the parameters can agree.
			anyI64 := false
			for _, t := range argTypes {
				if t.Kind == ast.TypeI64 {
					anyI64 = true
				}
			}
			for i := range x.Args {
				if i >= len(fs.params) {
					continue
				}
				in.unifyParam(fs, i, argTypes[i], isIntLitLike(x.Args[i]), anyI64)
			}
			ret := fs.ret
			if ret.Kind == ast.TypeInvalid || ret.Kind == ast.TypeVoid {
				return ast.InvalidType
			}
			return ret
		}
		if t, ok := inferBuiltinType(x.Name, argTypes); ok {
			return t
		}
		return ast.InvalidType
	}
	return ast.InvalidType
}

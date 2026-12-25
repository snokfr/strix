// Package check does the semantic checks: names, types, mutability, returns,
// and calls. It checks every statement and records every error, so the
// compiler reports all errors in one run.
package check

import (
	"fmt"

	"strix/ast"
	"strix/diag"
)

const maxI32 = 2147483647

type varInfo struct {
	typ     ast.Type
	mutable bool
	kind    string // "local", "param", or "for"
	name    string
}

type scope struct {
	parent *scope
	vars   map[string]varInfo
}

// Checker walks a Program and records errors in errs.
type Checker struct {
	errs  *diag.List
	funcs map[string]*ast.FnDecl
	scope *scope
	inFn  *ast.FnDecl
}

// Check runs all semantic checks on prog.
func Check(errs *diag.List, prog *ast.Program) {
	c := &Checker{errs: errs, funcs: map[string]*ast.FnDecl{}}
	for _, fn := range prog.Funcs {
		if prev, ok := c.funcs[fn.Name]; ok {
			c.errAt(fn.NamePos, len([]rune(fn.Name)), "E0401",
				fmt.Sprintf("function `%s` is already defined", fn.Name),
				fmt.Sprintf("the first `%s` is on line %d", fn.Name, prev.NamePos.Line))
			continue
		}
		c.funcs[fn.Name] = fn
	}
	for _, fn := range prog.Funcs {
		c.checkFn(fn)
	}
	c.inFn = nil
	c.push()
	for _, st := range prog.Stmts {
		c.checkStmt(st)
	}
	c.pop()
}

func (c *Checker) errAt(pos diag.Pos, length int, code, msg, help string) {
	c.errs.Add(diag.Diag{Code: code, Pos: pos, Len: length, Msg: msg, Help: help})
}

func (c *Checker) push() {
	c.scope = &scope{parent: c.scope, vars: map[string]varInfo{}}
}

func (c *Checker) pop() {
	if c.scope.parent != nil {
		c.scope = c.scope.parent
	}
}

func (c *Checker) declare(v varInfo) bool {
	if _, exists := c.scope.vars[v.name]; exists {
		return false
	}
	c.scope.vars[v.name] = v
	return true
}

func (c *Checker) lookup(name string) (varInfo, bool) {
	for s := c.scope; s != nil; s = s.parent {
		if v, ok := s.vars[name]; ok {
			return v, true
		}
	}
	return varInfo{}, false
}

func (c *Checker) checkFn(fn *ast.FnDecl) {
	c.inFn = fn
	c.push()
	for _, prm := range fn.Params {
		if !c.declare(varInfo{typ: prm.Type, mutable: false, kind: "param", name: prm.Name}) {
			c.errAt(prm.NamePos, len([]rune(prm.Name)), "E0402",
				fmt.Sprintf("parameter `%s` is already declared", prm.Name),
				"give each parameter a different name")
		}
	}
	c.checkStmts(fn.Body.Stmts)
	if fn.RetType != ast.TypeVoid && !alwaysReturns(fn.Body) {
		c.errAt(fn.NamePos, len([]rune(fn.Name)), "E0410",
			fmt.Sprintf("missing return: function `%s` returns `%s` but can reach the end without returning", fn.Name, fn.RetType),
			fmt.Sprintf("add `return <value>` at the end of `%s`", fn.Name))
	}
	c.pop()
	c.inFn = nil
}

func (c *Checker) checkStmts(stmts []ast.Stmt) {
	for _, st := range stmts {
		c.checkStmt(st)
	}
}

func (c *Checker) checkStmt(st ast.Stmt) {
	switch s := st.(type) {
	case *ast.LetStmt:
		c.checkLet(s)
	case *ast.AssignStmt:
		c.checkAssign(s)
	case *ast.IfStmt:
		c.checkIf(s)
	case *ast.WhileStmt:
		c.checkCond(s.Cond, "while")
		c.push()
		c.checkStmts(s.Body.Stmts)
		c.pop()
	case *ast.ForStmt:
		c.checkFor(s)
	case *ast.ReturnStmt:
		c.checkReturn(s)
	case *ast.PrintStmt:
		c.checkPrint(s)
	case *ast.BlockStmt:
		c.push()
		c.checkStmts(s.Stmts)
		c.pop()
	case *ast.ExprStmt:
		c.checkExpr(s.X)
	}
}

func (c *Checker) checkLet(s *ast.LetStmt) {
	vt, ok := c.checkExpr(s.Value)
	if ok && vt != ast.TypeInvalid && vt != s.Type {
		c.errAt(s.Value.ExprPos(), 1, "E0302",
			fmt.Sprintf("cannot give `%s` a value of type `%s`; `%s` has type `%s`", s.Name, vt, s.Name, s.Type),
			valueHint(vt, s.Type))
	}
	if !c.declare(varInfo{typ: s.Type, mutable: s.Mutable, kind: "local", name: s.Name}) {
		help := fmt.Sprintf("use `%s = ...` to change it, or pick a new name", s.Name)
		if !s.Mutable {
			help = "pick a new name, or use `let mut` and `=` to change it"
		}
		c.errAt(s.NamePos, len([]rune(s.Name)), "E0403",
			fmt.Sprintf("`%s` is already declared in this scope", s.Name), help)
	}
}

func (c *Checker) checkAssign(s *ast.AssignStmt) {
	v, found := c.lookup(s.Name)
	vt, ok := c.checkExpr(s.Value)
	if !found {
		c.errAt(s.NamePos, len([]rune(s.Name)), "E0300",
			fmt.Sprintf("undefined name `%s`", s.Name),
			fmt.Sprintf("declare it first: `let %s: <type> = ...`", s.Name))
		return
	}
	if !v.mutable {
		switch v.kind {
		case "param":
			c.errAt(s.NamePos, len([]rune(s.Name)), "E0301",
				fmt.Sprintf("cannot reassign parameter `%s`: parameters are read-only", s.Name),
				fmt.Sprintf("copy it into a `let mut` variable first: `let mut x: %s = %s`", v.typ, s.Name))
		case "for":
			c.errAt(s.NamePos, len([]rune(s.Name)), "E0301",
				fmt.Sprintf("cannot reassign `%s`: it is the loop variable in `for`", s.Name),
				"use a separate `let mut` variable for the value you change")
		default:
			c.errAt(s.NamePos, len([]rune(s.Name)), "E0301",
				fmt.Sprintf("cannot reassign `%s`: it is not declared `mut`", s.Name),
				fmt.Sprintf("declare it as `let mut %s: %s = ...`", s.Name, v.typ))
		}
	}
	if ok && vt != ast.TypeInvalid && vt != v.typ {
		c.errAt(s.Value.ExprPos(), 1, "E0303",
			fmt.Sprintf("cannot give `%s` a value of type `%s`; `%s` has type `%s`", s.Name, vt, s.Name, v.typ),
			valueHint(vt, v.typ))
	}
}

func (c *Checker) checkIf(s *ast.IfStmt) {
	c.checkCond(s.Cond, "if")
	c.push()
	c.checkStmts(s.Then.Stmts)
	c.pop()
	switch e := s.Else.(type) {
	case *ast.BlockStmt:
		c.push()
		c.checkStmts(e.Stmts)
		c.pop()
	case *ast.IfStmt:
		c.checkIf(e)
	}
}

func (c *Checker) checkCond(cond ast.Expr, kw string) {
	t, ok := c.checkExpr(cond)
	if ok && t != ast.TypeInvalid && t != ast.TypeBool {
		c.errAt(cond.ExprPos(), 1, "E0320",
			fmt.Sprintf("the condition of `%s` must be `bool`, found `%s`", kw, t),
			"write a comparison, for example `x > 0`")
	}
}

func (c *Checker) checkFor(s *ast.ForStmt) {
	st, stOK := c.checkExpr(s.Start)
	if stOK && st != ast.TypeInvalid && st != ast.TypeI32 {
		c.errAt(s.Start.ExprPos(), 1, "E0321",
			fmt.Sprintf("the start of the `for` range must be `i32`, found `%s`", st),
			"write an `i32` value, for example `0`")
	}
	et, etOK := c.checkExpr(s.End)
	if etOK && et != ast.TypeInvalid && et != ast.TypeI32 {
		c.errAt(s.End.ExprPos(), 1, "E0322",
			fmt.Sprintf("the end of the `for` range must be `i32`, found `%s`", et),
			"write an `i32` value, for example `10`")
	}
	c.push()
	c.declare(varInfo{typ: ast.TypeI32, mutable: false, kind: "for", name: s.Var})
	c.checkStmts(s.Body.Stmts)
	c.pop()
}

func (c *Checker) checkReturn(s *ast.ReturnStmt) {
	if c.inFn == nil {
		c.errAt(s.Pos, len("return"), "E0330",
			"`return` can only be used inside a function",
			"remove it, or move this code into a `fn`")
		if s.Value != nil {
			c.checkExpr(s.Value)
		}
		return
	}
	ret := c.inFn.RetType
	if s.Value == nil {
		if ret != ast.TypeVoid {
			c.errAt(s.Pos, len("return"), "E0331",
				fmt.Sprintf("`%s` returns `%s`, so `return` needs a value", c.inFn.Name, ret),
				"write `return <value>`")
		}
		return
	}
	vt, ok := c.checkExpr(s.Value)
	if ret == ast.TypeVoid {
		c.errAt(s.Value.ExprPos(), 1, "E0332",
			fmt.Sprintf("function `%s` does not return a value, so `return` cannot have one", c.inFn.Name),
			"write `return` with no value")
		return
	}
	if ok && vt != ast.TypeInvalid && vt != ret {
		c.errAt(s.Value.ExprPos(), 1, "E0333",
			fmt.Sprintf("cannot return a value of type `%s` from `%s`, which returns `%s`", vt, c.inFn.Name, ret),
			valueHint(vt, ret))
	}
}

func (c *Checker) checkPrint(s *ast.PrintStmt) {
	for _, part := range s.Parts {
		if part.Expr == nil {
			continue
		}
		t, ok := c.checkExpr(part.Expr)
		if ok && t == ast.TypeVoid {
			c.errAt(part.Pos, 1, "E0340",
				"cannot print a value of type `void`",
				"this call does not return a value; print a number or `bool` instead")
		}
	}
}

// checkExpr returns the type of e and ok=false when e has an error.
func (c *Checker) checkExpr(e ast.Expr) (ast.Type, bool) {
	switch x := e.(type) {
	case *ast.BadExpr:
		return ast.TypeInvalid, false

	case *ast.IntLitExpr:
		if x.Value > maxI32 {
			c.errAt(x.Pos, len(x.Raw), "E0310",
				fmt.Sprintf("number `%s` is too big for `i32`", x.Raw),
				"`i32` holds values from -2147483648 to 2147483647")
			return ast.TypeI32, false
		}
		return ast.TypeI32, true

	case *ast.FloatLitExpr:
		return ast.TypeF64, true

	case *ast.BoolLitExpr:
		return ast.TypeBool, true

	case *ast.IdentExpr:
		v, found := c.lookup(x.Name)
		if !found {
			c.errAt(x.Pos, len(x.Name), "E0300",
				fmt.Sprintf("undefined name `%s`", x.Name),
				fmt.Sprintf("declare it first: `let %s: <type> = ...`", x.Name))
			return ast.TypeInvalid, false
		}
		return v.typ, true

	case *ast.UnaryExpr:
		t, ok := c.checkExpr(x.X)
		if !ok {
			return ast.TypeInvalid, false
		}
		if x.Op == "-" {
			if !t.IsNumber() {
				c.errAt(x.Pos, 1, "E0311",
					fmt.Sprintf("cannot use `-` on a value of type `%s`", t),
					"unary `-` works on `i32` and `f64`")
				return ast.TypeInvalid, false
			}
			return t, true
		}
		if t != ast.TypeBool {
			c.errAt(x.Pos, 1, "E0312",
				fmt.Sprintf("cannot use `!` on a value of type `%s`", t),
				"`!` works on `bool`")
			return ast.TypeInvalid, false
		}
		return ast.TypeBool, true

	case *ast.BinaryExpr:
		return c.checkBinary(x)

	case *ast.CastExpr:
		t, ok := c.checkExpr(x.X)
		if !ok {
			return ast.TypeInvalid, false
		}
		if !t.IsNumber() {
			c.errAt(x.Pos, 1+len([]rune(x.Type.String())), "E0318",
				fmt.Sprintf("cannot convert a value of type `%s` to `%s`", t, x.Type),
				"`i32(x)` and `f64(x)` work on numbers")
			return ast.TypeInvalid, false
		}
		return x.Type, true

	case *ast.CallExpr:
		return c.checkCall(x)
	}
	return ast.TypeInvalid, false
}

func (c *Checker) checkBinary(x *ast.BinaryExpr) (ast.Type, bool) {
	lt, lok := c.checkExpr(x.Left)
	rt, rok := c.checkExpr(x.Right)
	if !lok || !rok {
		return ast.TypeInvalid, false
	}
	switch x.Op {
	case "+", "-", "*", "/", "%":
		if !lt.IsNumber() {
			c.errAt(x.Pos, 1, "E0313",
				fmt.Sprintf("cannot use `%s` with a value of type `%s`", x.Op, lt),
				fmt.Sprintf("`%s` works on numbers: `i32` or `f64`", x.Op))
			return ast.TypeInvalid, false
		}
		if !rt.IsNumber() {
			c.errAt(x.Pos, 1, "E0313",
				fmt.Sprintf("cannot use `%s` with a value of type `%s`", x.Op, rt),
				fmt.Sprintf("`%s` works on numbers: `i32` or `f64`", x.Op))
			return ast.TypeInvalid, false
		}
		if lt != rt {
			c.errAt(x.Pos, 1, "E0314",
				fmt.Sprintf("cannot use `%s` between `%s` and `%s`", x.Op, lt, rt),
				castHint(lt, rt))
			return ast.TypeInvalid, false
		}
		return lt, true

	case "<", "<=", ">", ">=":
		if !lt.IsNumber() || !rt.IsNumber() {
			c.errAt(x.Pos, 1, "E0315",
				fmt.Sprintf("cannot compare `%s` and `%s` with `%s`", lt, rt, x.Op),
				"`<`, `<=`, `>`, and `>=` work on numbers: `i32` or `f64`")
			return ast.TypeInvalid, false
		}
		if lt != rt {
			c.errAt(x.Pos, 1, "E0316",
				fmt.Sprintf("cannot compare `%s` with `%s`", lt, rt),
				castHint(lt, rt))
			return ast.TypeInvalid, false
		}
		return ast.TypeBool, true

	case "==", "!=":
		if lt != rt {
			c.errAt(x.Pos, 1, "E0316",
				fmt.Sprintf("cannot compare `%s` with `%s`", lt, rt),
				castHint(lt, rt))
			return ast.TypeInvalid, false
		}
		return ast.TypeBool, true

	case "&&", "||":
		if lt != ast.TypeBool {
			c.errAt(x.Pos, 1, "E0317",
				fmt.Sprintf("cannot use `%s` with a value of type `%s`", x.Op, lt),
				fmt.Sprintf("`%s` works on `bool`", x.Op))
			return ast.TypeInvalid, false
		}
		if rt != ast.TypeBool {
			c.errAt(x.Pos, 1, "E0317",
				fmt.Sprintf("cannot use `%s` with a value of type `%s`", x.Op, rt),
				fmt.Sprintf("`%s` works on `bool`", x.Op))
			return ast.TypeInvalid, false
		}
		return ast.TypeBool, true
	}
	return ast.TypeInvalid, false
}

func (c *Checker) checkCall(x *ast.CallExpr) (ast.Type, bool) {
	fn, found := c.funcs[x.Name]
	if !found {
		c.errAt(x.Pos, len(x.Name), "E0350",
			fmt.Sprintf("unknown function `%s`", x.Name),
			fmt.Sprintf("declare it with `fn %s(...) { ... }`, or check the spelling", x.Name))
	}
	argTypes := make([]ast.Type, len(x.Args))
	argOK := make([]bool, len(x.Args))
	for i, a := range x.Args {
		argTypes[i], argOK[i] = c.checkExpr(a)
	}
	if !found {
		return ast.TypeInvalid, false
	}
	if len(x.Args) != len(fn.Params) {
		c.errAt(x.Pos, len(x.Name), "E0351",
			fmt.Sprintf("`%s` expects %s, but %d %s given", x.Name, argCount(len(fn.Params)), len(x.Args), wasWere(len(x.Args))),
			"")
		return fn.RetType, true
	}
	for i, a := range x.Args {
		if !argOK[i] || argTypes[i] == ast.TypeInvalid {
			continue
		}
		want := fn.Params[i].Type
		if argTypes[i] != want {
			c.errAt(a.ExprPos(), 1, "E0352",
				fmt.Sprintf("argument %d of `%s` has type `%s`; expected `%s`", i+1, x.Name, argTypes[i], want),
				valueHint(argTypes[i], want))
		}
	}
	return fn.RetType, true
}

func argCount(n int) string {
	if n == 1 {
		return "1 argument"
	}
	return fmt.Sprintf("%d arguments", n)
}

func wasWere(n int) string {
	if n == 1 {
		return "was"
	}
	return "were"
}

// valueHint suggests a fix when a value has the wrong type.
func valueHint(got, want ast.Type) string {
	if got.IsNumber() && want.IsNumber() {
		return fmt.Sprintf("convert the value with `%s(...)`", want)
	}
	return fmt.Sprintf("the value must have type `%s`", want)
}

// castHint suggests how to make two number types match.
func castHint(a, b ast.Type) string {
	if a.IsNumber() && b.IsNumber() {
		return "both sides must have the same type: convert one side with `f64(x)` or `i32(x)`"
	}
	return "both sides must have the same type"
}

// alwaysReturns reports whether the block always runs a `return`.
func alwaysReturns(block *ast.BlockStmt) bool {
	for _, st := range block.Stmts {
		if stmtAlwaysReturns(st) {
			return true
		}
	}
	return false
}

func stmtAlwaysReturns(st ast.Stmt) bool {
	switch s := st.(type) {
	case *ast.ReturnStmt:
		return true
	case *ast.IfStmt:
		if s.Else == nil {
			return false
		}
		return alwaysReturns(s.Then) && stmtAlwaysReturns(s.Else)
	case *ast.BlockStmt:
		return alwaysReturns(s)
	}
	return false
}

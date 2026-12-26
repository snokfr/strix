package codegen

import "strix/ast"

// usedNames returns every variable name that a function body reads or
// assigns. The generator uses it to emit `(void)param;` for parameters a
// function never touches, so gcc -Wextra stays quiet for library functions
// that keep a regular parameter list.
func usedNames(b *ast.BlockStmt) map[string]bool {
	used := map[string]bool{}
	if b == nil {
		return used
	}
	for _, st := range b.Stmts {
		markStmt(st, used)
	}
	return used
}

func markStmt(st ast.Stmt, used map[string]bool) {
	switch s := st.(type) {
	case *ast.DeclStmt:
		markExpr(s.Value, used)
	case *ast.AssignStmt:
		// A plain `x = v` on a direct variable does not read x. Other targets
		// (a[i] = v, p.x = v) and compound assignments (+= etc.) do read it.
		if s.Op != "=" {
			markExpr(s.Target, used)
		} else if _, direct := s.Target.(*ast.IdentExpr); !direct {
			markExpr(s.Target, used)
		}
		markExpr(s.Value, used)
	case *ast.IfStmt:
		markExpr(s.Cond, used)
		if s.Then != nil {
			for _, inner := range s.Then.Stmts {
				markStmt(inner, used)
			}
		}
		if s.Else != nil {
			markStmt(s.Else, used)
		}
	case *ast.WhileStmt:
		markExpr(s.Cond, used)
		if s.Body != nil {
			for _, inner := range s.Body.Stmts {
				markStmt(inner, used)
			}
		}
	case *ast.ForRangeStmt:
		markExpr(s.Start, used)
		markExpr(s.End, used)
		if s.Step != nil {
			markExpr(s.Step, used)
		}
		if s.Body != nil {
			for _, inner := range s.Body.Stmts {
				markStmt(inner, used)
			}
		}
	case *ast.ForEachStmt:
		markExpr(s.Iter, used)
		if s.Body != nil {
			for _, inner := range s.Body.Stmts {
				markStmt(inner, used)
			}
		}
	case *ast.SwitchStmt:
		markExpr(s.Value, used)
		for _, cs := range s.Cases {
			for _, v := range cs.Values {
				markExpr(v, used)
			}
			if cs.Body != nil {
				for _, inner := range cs.Body.Stmts {
					markStmt(inner, used)
				}
			}
		}
		if s.Else != nil {
			for _, inner := range s.Else.Stmts {
				markStmt(inner, used)
			}
		}
	case *ast.ReturnStmt:
		if s.Value != nil {
			markExpr(s.Value, used)
		}
	case *ast.PrintStmt:
		for _, part := range s.Parts {
			if part.Expr != nil {
				markExpr(part.Expr, used)
			}
		}
	case *ast.BlockStmt:
		for _, inner := range s.Stmts {
			markStmt(inner, used)
		}
	case *ast.ExprStmt:
		markExpr(s.X, used)
	}
}

func markExpr(e ast.Expr, used map[string]bool) {
	if e == nil {
		return
	}
	switch x := e.(type) {
	case *ast.IdentExpr:
		used[x.Name] = true
	case *ast.UnaryExpr:
		markExpr(x.X, used)
	case *ast.BinaryExpr:
		markExpr(x.Left, used)
		markExpr(x.Right, used)
	case *ast.CondExpr:
		markExpr(x.Then, used)
		markExpr(x.Cond, used)
		markExpr(x.Else, used)
	case *ast.CallExpr:
		for _, a := range x.Args {
			markExpr(a, used)
		}
	case *ast.CastExpr:
		markExpr(x.X, used)
	case *ast.IndexExpr:
		markExpr(x.X, used)
		markExpr(x.Index, used)
	case *ast.SliceExpr:
		markExpr(x.X, used)
		markExpr(x.Start, used)
		markExpr(x.End, used)
	case *ast.FieldExpr:
		markExpr(x.X, used)
	case *ast.ArrayLitExpr:
		for _, el := range x.Elems {
			markExpr(el, used)
		}
	case *ast.StructLitExpr:
		for _, f := range x.Fields {
			markExpr(f.Value, used)
		}
	case *ast.StringLitExpr:
		if x.HasInterp {
			for _, part := range x.Parts {
				if part.Expr != nil {
					markExpr(part.Expr, used)
				}
			}
		}
	}
}

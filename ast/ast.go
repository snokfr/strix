// Package ast holds the Strix syntax tree: expressions, statements, functions.
package ast

import "strix/diag"

// Pos is a source position for a node.
type Pos = diag.Pos

// Type is a Strix type.
type Type int

const (
	TypeInvalid Type = iota
	TypeI32
	TypeF64
	TypeBool
	TypeStr
	TypeVoid
)

// String returns the Strix name of a type.
func (t Type) String() string {
	switch t {
	case TypeI32:
		return "i32"
	case TypeF64:
		return "f64"
	case TypeBool:
		return "bool"
	case TypeStr:
		return "str"
	case TypeVoid:
		return "void"
	}
	return "invalid"
}

// IsNumber reports whether t is i32 or f64.
func (t Type) IsNumber() bool { return t == TypeI32 || t == TypeF64 }

// Expr is any expression node.
type Expr interface {
	ExprPos() Pos
	exprNode()
}

// Stmt is any statement node.
type Stmt interface {
	StmtPos() Pos
	stmtNode()
}

// PosOf returns the source position of any expression node.
func PosOf(e Expr) Pos {
	if e == nil {
		return Pos{}
	}
	return e.ExprPos()
}

// Program is a whole .st file: functions plus top-level statements.
// Top-level statements run inside C main.
type Program struct {
	File  string
	Funcs []*FnDecl
	Stmts []Stmt
}

// Param is one function parameter.
type Param struct {
	Name    string
	NamePos Pos
	Type    Type
	TypePos Pos
}

// FnDecl is a function declaration: fn name(a: i32) -> i32 { ... }.
type FnDecl struct {
	Pos     Pos // position of `fn`
	Name    string
	NamePos Pos
	Params  []Param
	RetType Type // TypeVoid when no `-> type` is written
	RetPos  Pos
	Body    *BlockStmt
}

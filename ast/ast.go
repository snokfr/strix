// Package ast holds the Strix syntax tree: types, expressions, statements,
// functions, and structs.
package ast

import (
	"fmt"

	"strix/diag"
)

// Pos is a source position for a node.
type Pos = diag.Pos

// TypeKind says what kind of type a Type is.
type TypeKind int

const (
	TypeInvalid TypeKind = iota
	TypeVoid
	TypeI32
	TypeI64
	TypeF64
	TypeBool
	TypeStr
	TypeArray
	TypeStruct
)

// Type is a Strix type value.
// For arrays, Elem points at the item type and Len is the number of items
// (0 in a type annotation means "length comes from the value").
// For structs, Name is the struct name.
type Type struct {
	Kind TypeKind
	Elem *Type
	Len  int
	Name string
}

// Common types.
var (
	InvalidType = Type{Kind: TypeInvalid}
	VoidType    = Type{Kind: TypeVoid}
	I32Type     = Type{Kind: TypeI32}
	I64Type     = Type{Kind: TypeI64}
	F64Type     = Type{Kind: TypeF64}
	BoolType    = Type{Kind: TypeBool}
	StrType     = Type{Kind: TypeStr}
)

// ArrayOf returns the array type with the given item type and length.
func ArrayOf(elem Type, length int) Type {
	return Type{Kind: TypeArray, Elem: &elem, Len: length}
}

// NamedType returns the type of a struct with the given name.
func NamedType(name string) Type {
	return Type{Kind: TypeStruct, Name: name}
}

// IsIntLitLike reports whether e is an integer literal, also with a unary
// minus in front (`-5`). These literals adapt to `i64` like plain literals.
func IsIntLitLike(e Expr) bool {
	if _, ok := e.(*IntLitExpr); ok {
		return true
	}
	if u, ok := e.(*UnaryExpr); ok && u.Op == "-" {
		_, ok = u.X.(*IntLitExpr)
		return ok
	}
	return false
}

// CondResultType gives the result type of `a if cond else b` when the two
// branches have types thenType and otherType. litThen and litOther say whether
// that branch is an integer literal, which can adapt from i32 to i64. It
// returns false when the branch types do not match.
func CondResultType(thenType, otherType Type, litThen, litOther bool) (Type, bool) {
	switch {
	case thenType.Equal(otherType):
		return thenType, true
	case litThen && thenType.Kind == TypeI32 && otherType.Kind == TypeI64:
		return otherType, true
	case litOther && otherType.Kind == TypeI32 && thenType.Kind == TypeI64:
		return thenType, true
	}
	return InvalidType, false
}

// String returns the Strix name of a type.
func (t Type) String() string {
	switch t.Kind {
	case TypeI32:
		return "i32"
	case TypeI64:
		return "i64"
	case TypeF64:
		return "f64"
	case TypeBool:
		return "bool"
	case TypeStr:
		return "str"
	case TypeVoid:
		return "void"
	case TypeArray:
		elem := "?"
		if t.Elem != nil {
			elem = t.Elem.String()
		}
		if t.Len > 0 {
			return fmt.Sprintf("[%s; %d]", elem, t.Len)
		}
		return "[" + elem + "]"
	case TypeStruct:
		return t.Name
	}
	return "invalid"
}

// IsInt reports whether t is i32 or i64.
func (t Type) IsInt() bool { return t.Kind == TypeI32 || t.Kind == TypeI64 }

// IsFloat reports whether t is f64.
func (t Type) IsFloat() bool { return t.Kind == TypeF64 }

// IsNumber reports whether t is an integer or a float type.
func (t Type) IsNumber() bool { return t.IsInt() || t.IsFloat() }

// IsPrimitive reports whether t is a simple scalar type: i32, i64, f64, bool, str.
func (t Type) IsPrimitive() bool {
	switch t.Kind {
	case TypeI32, TypeI64, TypeF64, TypeBool, TypeStr:
		return true
	}
	return false
}

// Equal reports whether two types are exactly the same.
func (t Type) Equal(o Type) bool {
	if t.Kind != o.Kind {
		return false
	}
	switch t.Kind {
	case TypeArray:
		if t.Len != o.Len || t.Elem == nil || o.Elem == nil {
			return false
		}
		return t.Elem.Equal(*o.Elem)
	case TypeStruct:
		return t.Name == o.Name
	}
	return true
}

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

// Program is a whole .st file: structs, functions, and top-level statements.
// Top-level statements run inside C main.
type Program struct {
	File    string
	Uses    []*UseDecl
	Structs []*StructDecl
	Funcs   []*FnDecl
	Stmts   []Stmt
}

// UseDecl is `use name` (a bundled library) or `use "file.st"` (a library
// file). Name is the module name used in qualified calls like `name.fn(...)`.
// IsPath is true for the string form; Raw is the file path as written.
type UseDecl struct {
	Pos     Pos
	Name    string
	NamePos Pos
	Raw     string
	IsPath  bool
}

// Param is one function parameter. Type is InvalidType when the type was
// left out (`fn add(a, b):`); the type then comes from the call sites.
type Param struct {
	Name    string
	NamePos Pos
	Type    Type
	TypePos Pos
}

// FnDecl is a function declaration: `fn name(a: i32) -> i32 { ... }` (classic)
// or `fn name(a, b):` with an indented body (Python style).
type FnDecl struct {
	Pos      Pos // position of `fn`
	Name     string
	NamePos  Pos
	Params   []Param
	RetType  Type // VoidType when no `-> type` and no value return; InvalidType while inferred
	InferRet bool // true when there is no `-> type`: the return type comes from the `return` values
	RetPos   Pos
	Body     *BlockStmt
	// Display is how the function is named in error messages. The module
	// loader sets it for library functions (for example `math.gcd`).
	Display string
}

// StructField is one field inside a struct declaration.
type StructField struct {
	Name    string
	NamePos Pos
	Type    Type
	TypePos Pos
}

// StructDecl is a struct declaration: struct Point { x: i32, y: i32 }.
type StructDecl struct {
	Pos     Pos
	Name    string
	NamePos Pos
	Fields  []StructField
	End     Pos
}

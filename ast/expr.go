package ast

// IntLitExpr is a decimal or hex integer literal. Value is the parsed number.
// The checker makes it i32 when it fits, otherwise i64.
type IntLitExpr struct {
	Pos   Pos
	Value int64
	Raw   string
}

// FloatLitExpr is a floating point literal.
type FloatLitExpr struct {
	Pos   Pos
	Value float64
	Raw   string
}

// BoolLitExpr is `true` or `false`.
type BoolLitExpr struct {
	Pos   Pos
	Value bool
}

// StringLitExpr is a string value. For a plain string, Value is the decoded
// text and HasInterp is false. For a string with `{expr}` parts, Parts holds
// the decoded text pieces and the expressions, and the value is built at run
// time.
type StringLitExpr struct {
	Pos       Pos
	Value     string
	Parts     []PrintPart
	HasInterp bool
}

// IdentExpr is a variable name.
type IdentExpr struct {
	Pos  Pos
	Name string
}

// UnaryExpr is `-x` or `!x`.
type UnaryExpr struct {
	Pos Pos
	Op  string
	X   Expr
}

// BinaryExpr is `a op b`.
type BinaryExpr struct {
	Pos   Pos // position of the operator
	Op    string
	Left  Expr
	Right Expr
}

// CondExpr is `then if cond else other` (a Python-style conditional value).
// Pos is the position of `if`.
type CondExpr struct {
	Pos  Pos
	Then Expr
	Cond Expr
	Else Expr
}

// CallExpr is a function call or built-in call: name(a, b).
// For a library call `mod.name(a, b)`, Module holds `mod` and ModulePos is
// the position of the module name. The module loader resolves these calls and
// clears Module before the checker runs.
type CallExpr struct {
	Pos       Pos
	Module    string
	ModulePos Pos
	Name      string
	Args      []Expr
}

// CastExpr is an explicit conversion: i32(x), i64(x), or f64(x).
type CastExpr struct {
	Pos  Pos
	Type Type
	X    Expr
}

// IndexExpr is `items[index]`.
type IndexExpr struct {
	Pos   Pos // position of `[`
	X     Expr
	Index Expr
}

// SliceExpr is a text slice: `text[start:end]`. Start or End may be nil when
// that side is left empty, as in `text[:3]` or `text[2:]`.
type SliceExpr struct {
	Pos   Pos // position of `[`
	X     Expr
	Start Expr
	End   Expr
}

// FieldExpr is `x.field` or `x.len`.
type FieldExpr struct {
	Pos      Pos // position of `.`
	X        Expr
	Field    string
	FieldPos Pos
}

// ArrayLitExpr is `[a, b, c]`.
type ArrayLitExpr struct {
	Pos   Pos
	Elems []Expr
}

// FieldInit is one `name: value` pair in a struct value.
type FieldInit struct {
	Name    string
	NamePos Pos
	Value   Expr
}

// StructLitExpr is `Point { x: 1, y: 2 }`.
type StructLitExpr struct {
	Pos      Pos
	TypeName string
	TypePos  Pos
	Fields   []FieldInit
	End      Pos
}

// BadExpr replaces an expression that failed to parse. It lets the parser and
// checker keep going so all errors can be reported.
type BadExpr struct {
	Pos Pos
}

func (e *IntLitExpr) ExprPos() Pos    { return e.Pos }
func (e *FloatLitExpr) ExprPos() Pos  { return e.Pos }
func (e *BoolLitExpr) ExprPos() Pos   { return e.Pos }
func (e *StringLitExpr) ExprPos() Pos { return e.Pos }
func (e *IdentExpr) ExprPos() Pos     { return e.Pos }
func (e *UnaryExpr) ExprPos() Pos     { return e.Pos }
func (e *BinaryExpr) ExprPos() Pos    { return e.Pos }
func (e *CondExpr) ExprPos() Pos      { return e.Pos }
func (e *CallExpr) ExprPos() Pos      { return e.Pos }
func (e *CastExpr) ExprPos() Pos      { return e.Pos }
func (e *IndexExpr) ExprPos() Pos     { return e.Pos }
func (e *SliceExpr) ExprPos() Pos     { return e.Pos }
func (e *FieldExpr) ExprPos() Pos     { return e.Pos }
func (e *ArrayLitExpr) ExprPos() Pos  { return e.Pos }
func (e *StructLitExpr) ExprPos() Pos { return e.Pos }
func (e *BadExpr) ExprPos() Pos       { return e.Pos }

func (*IntLitExpr) exprNode()    {}
func (*FloatLitExpr) exprNode()  {}
func (*BoolLitExpr) exprNode()   {}
func (*StringLitExpr) exprNode() {}
func (*IdentExpr) exprNode()     {}
func (*UnaryExpr) exprNode()     {}
func (*BinaryExpr) exprNode()    {}
func (*CondExpr) exprNode()      {}
func (*CallExpr) exprNode()      {}
func (*CastExpr) exprNode()      {}
func (*IndexExpr) exprNode()     {}
func (*SliceExpr) exprNode()     {}
func (*FieldExpr) exprNode()     {}
func (*ArrayLitExpr) exprNode()  {}
func (*StructLitExpr) exprNode() {}
func (*BadExpr) exprNode()       {}

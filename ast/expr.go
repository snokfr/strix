package ast

// IntLitExpr is a decimal or hex integer literal. Value is the parsed number.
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

// CallExpr is a function call: name(a, b).
type CallExpr struct {
	Pos  Pos
	Name string
	Args []Expr
}

// CastExpr is an explicit conversion: f64(x) or i32(x).
type CastExpr struct {
	Pos  Pos
	Type Type
	X    Expr
}

// BadExpr replaces an expression that failed to parse. It lets the parser and
// checker keep going so all errors can be reported.
type BadExpr struct {
	Pos Pos
}

func (e *IntLitExpr) ExprPos() Pos   { return e.Pos }
func (e *FloatLitExpr) ExprPos() Pos { return e.Pos }
func (e *BoolLitExpr) ExprPos() Pos  { return e.Pos }
func (e *IdentExpr) ExprPos() Pos    { return e.Pos }
func (e *UnaryExpr) ExprPos() Pos    { return e.Pos }
func (e *BinaryExpr) ExprPos() Pos   { return e.Pos }
func (e *CallExpr) ExprPos() Pos     { return e.Pos }
func (e *CastExpr) ExprPos() Pos     { return e.Pos }
func (e *BadExpr) ExprPos() Pos      { return e.Pos }

func (*IntLitExpr) exprNode()   {}
func (*FloatLitExpr) exprNode() {}
func (*BoolLitExpr) exprNode()  {}
func (*IdentExpr) exprNode()    {}
func (*UnaryExpr) exprNode()    {}
func (*BinaryExpr) exprNode()   {}
func (*CallExpr) exprNode()     {}
func (*CastExpr) exprNode()     {}
func (*BadExpr) exprNode()      {}

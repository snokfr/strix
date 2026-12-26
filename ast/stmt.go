package ast

// DeclStmt is an explicit declaration:
//
//	const NAME = value
//	const NAME: type = value
//	name: type = value
//
// A plain `name = value` is an AssignStmt; it declares the variable when the
// name is new, and reassigns it when it exists.
type DeclStmt struct {
	Pos     Pos
	Name    string
	NamePos Pos
	Const   bool
	Type    Type // InvalidType when no `: type` was written
	TypePos Pos
	Value   Expr
}

// AssignStmt is `target = value` or a compound form like `target += value`.
// Op is "=", "+=", "-=", "*=", "/=", or "%=".
type AssignStmt struct {
	Pos    Pos
	Target Expr
	Op     string
	OpPos  Pos
	Value  Expr
}

// IfStmt is `if cond { ... } else ...`. Else is nil, *BlockStmt, or *IfStmt.
type IfStmt struct {
	Pos  Pos
	Cond Expr
	Then *BlockStmt
	Else Stmt
}

// WhileStmt is `while cond { ... }`.
type WhileStmt struct {
	Pos  Pos
	Cond Expr
	Body *BlockStmt
}

// ForRangeStmt is `for i in start..end { ... }`, `for i in start..=end { ... }`,
// with an optional `step n`. Inclusive is true for `..=`; the plain `..` stops
// before end. Step is nil when no `step` was written (then the step is 1).
type ForRangeStmt struct {
	Pos       Pos
	Var       string
	VarPos    Pos
	Start     Expr
	End       Expr
	Step      Expr // nil when no `step` was written
	Inclusive bool
	Body      *BlockStmt
}

// ForEachStmt is `for item in items { ... }` where items is an array.
type ForEachStmt struct {
	Pos    Pos
	Var    string
	VarPos Pos
	Iter   Expr
	Body   *BlockStmt
}

// SwitchCase is one `case v1, v2 { ... }` arm of a switch.
type SwitchCase struct {
	Pos    Pos
	Values []Expr
	Ranges []CaseRange
	Body   *BlockStmt
}

// CaseRange is one `case lo..hi` or `case lo..=hi` item. `..` stops before
// hi; `..=` includes hi, the same boundaries as `for` ranges.
type CaseRange struct {
	Pos       Pos
	Lo, Hi    Expr
	Inclusive bool
}

// SwitchStmt is:
//
//	switch value {
//	    case 1, 2 { ... }
//	    case 3 { ... }
//	    else { ... }
//	}
//
// Cases do not fall through. Else is nil when there is no `else` arm.
type SwitchStmt struct {
	Pos     Pos
	Value   Expr
	Cases   []SwitchCase
	Else    *BlockStmt
	ElsePos Pos
	End     Pos // position of the closing brace
}

// BreakStmt is `break`.
type BreakStmt struct {
	Pos Pos
}

// ContinueStmt is `continue`.
type ContinueStmt struct {
	Pos Pos
}

// ReturnStmt is `return` or `return value`.
type ReturnStmt struct {
	Pos   Pos
	Value Expr
}

// PrintPart is one piece of a print argument: literal text, or an expression.
type PrintPart struct {
	Text string
	Expr Expr // nil for a text part
	Pos  Pos
}

// PrintStmt is `print("text {expr}")`.
type PrintStmt struct {
	Pos   Pos
	Parts []PrintPart
}

// BlockStmt is `{ ... }`.
type BlockStmt struct {
	Pos   Pos
	Stmts []Stmt
	End   Pos // position of the closing brace
}

// ExprStmt is an expression used as a statement, for example a call.
type ExprStmt struct {
	Pos Pos
	X   Expr
}

func (s *DeclStmt) StmtPos() Pos     { return s.Pos }
func (s *AssignStmt) StmtPos() Pos   { return s.Pos }
func (s *IfStmt) StmtPos() Pos       { return s.Pos }
func (s *WhileStmt) StmtPos() Pos    { return s.Pos }
func (s *ForRangeStmt) StmtPos() Pos { return s.Pos }
func (s *ForEachStmt) StmtPos() Pos  { return s.Pos }
func (s *BreakStmt) StmtPos() Pos    { return s.Pos }
func (s *ContinueStmt) StmtPos() Pos { return s.Pos }
func (s *ReturnStmt) StmtPos() Pos   { return s.Pos }
func (s *SwitchStmt) StmtPos() Pos   { return s.Pos }
func (s *PrintStmt) StmtPos() Pos    { return s.Pos }
func (s *BlockStmt) StmtPos() Pos    { return s.Pos }
func (s *ExprStmt) StmtPos() Pos     { return s.Pos }

func (*DeclStmt) stmtNode()     {}
func (*AssignStmt) stmtNode()   {}
func (*IfStmt) stmtNode()       {}
func (*WhileStmt) stmtNode()    {}
func (*ForRangeStmt) stmtNode() {}
func (*ForEachStmt) stmtNode()  {}
func (*BreakStmt) stmtNode()    {}
func (*ContinueStmt) stmtNode() {}
func (*ReturnStmt) stmtNode()   {}
func (*SwitchStmt) stmtNode()   {}
func (*PrintStmt) stmtNode()    {}
func (*BlockStmt) stmtNode()    {}
func (*ExprStmt) stmtNode()     {}

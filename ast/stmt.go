package ast

// LetStmt is `let [mut] name: type = value`.
type LetStmt struct {
	Pos     Pos
	Name    string
	NamePos Pos
	Mutable bool
	Type    Type
	TypePos Pos
	Value   Expr
}

// AssignStmt is `name = value`.
type AssignStmt struct {
	Pos     Pos
	Name    string
	NamePos Pos
	Value   Expr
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

// ForStmt is `for name in start..end { ... }`.
type ForStmt struct {
	Pos    Pos
	Var    string
	VarPos Pos
	Start  Expr
	End    Expr
	Body   *BlockStmt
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

func (s *LetStmt) StmtPos() Pos    { return s.Pos }
func (s *AssignStmt) StmtPos() Pos { return s.Pos }
func (s *IfStmt) StmtPos() Pos     { return s.Pos }
func (s *WhileStmt) StmtPos() Pos  { return s.Pos }
func (s *ForStmt) StmtPos() Pos    { return s.Pos }
func (s *ReturnStmt) StmtPos() Pos { return s.Pos }
func (s *PrintStmt) StmtPos() Pos  { return s.Pos }
func (s *BlockStmt) StmtPos() Pos  { return s.Pos }
func (s *ExprStmt) StmtPos() Pos   { return s.Pos }

func (*LetStmt) stmtNode()    {}
func (*AssignStmt) stmtNode() {}
func (*IfStmt) stmtNode()     {}
func (*WhileStmt) stmtNode()  {}
func (*ForStmt) stmtNode()    {}
func (*ReturnStmt) stmtNode() {}
func (*PrintStmt) stmtNode()  {}
func (*BlockStmt) stmtNode()  {}
func (*ExprStmt) stmtNode()   {}

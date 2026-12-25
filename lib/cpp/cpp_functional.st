// cpp_functional - operator and predicate helpers
// Ported subset of C++ <functional>.

fn apply_op(op: str, a: i32, b: i32) -> i32:
    if op == "+":
        return a + b
    if op == "-":
        return a - b
    if op == "*":
        return a * b
    if op == "/":
        if b == 0:
            return 0
        return a / b
    if op == "%":
        if b == 0:
            return 0
        return a % b
    return 0

fn apply_compare(op: str, a: i32, b: i32) -> bool:
    if op == "==":
        return a == b
    if op == "!=":
        return a != b
    if op == "<":
        return a < b
    if op == "<=":
        return a <= b
    if op == ">":
        return a > b
    if op == ">=":
        return a >= b
    return false

fn both_true(a: bool, b: bool) -> bool:
    return a && b

fn either_true(a: bool, b: bool) -> bool:
    return a || b

fn logical_xor(a: bool, b: bool) -> bool:
    return (a || b) && !(a && b)

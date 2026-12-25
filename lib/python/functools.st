// functools - small function-combining helpers
// Ported subset of Python's functools library.

fn identity(x: i32) -> i32:
    return x

fn apply_op(op: str, x: i32) -> i32:
    if op == "inc":
        return x + 1
    if op == "dec":
        return x - 1
    if op == "double":
        return x * 2
    if op == "square":
        return x * x
    if op == "negate":
        return -x
    if op == "half":
        return x / 2
    return x

fn apply_twice(op: str, x: i32) -> i32:
    return apply_op(op, apply_op(op, x))

fn apply_times(op: str, x: i32, n: i32) -> i32:
    if n <= 0:
        return x
    v = x
    for i in 0..n:
        v = apply_op(op, v)
    return v

fn pipeline(op1: str, op2: str, x: i32) -> i32:
    return apply_op(op2, apply_op(op1, x))

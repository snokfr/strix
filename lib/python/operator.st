// operator - apply an operator chosen by its name
// Ported subset of Python's operator library.

fn apply_i32(op: str, a: i32, b: i32) -> i32:
    if op == "add":
        return a + b
    if op == "sub":
        return a - b
    if op == "mul":
        return a * b
    if op == "div":
        if b == 0:
            return 0
        return a / b
    if op == "mod":
        if b == 0:
            return 0
        return a % b
    return 0

fn apply_decimal(op: str, a: f64, b: f64) -> f64:
    if op == "add":
        return a + b
    if op == "sub":
        return a - b
    if op == "mul":
        return a * b
    if op == "div":
        if b == 0.0:
            return 0.0
        return a / b
    return 0.0

fn compare_i32(a: i32, b: i32) -> i32:
    if a < b:
        return -1
    if a > b:
        return 1
    return 0

fn clamp_i32(x: i32, lo: i32, hi: i32) -> i32:
    if hi < lo:
        return lo
    if x < lo:
        return lo
    if x > hi:
        return hi
    return x

fn in_range(x: i32, lo: i32, hi: i32) -> bool:
    return x >= lo && x <= hi

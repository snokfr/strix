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

// apply_i64 applies add/sub/mul/div/mod on 64-bit integers; bad or zero
// divisions give 0.
fn apply_i64(op: str, a: i64, b: i64) -> i64:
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

// apply_compare compares two i32 values with lt/le/gt/ge/eq/ne names.
fn apply_compare(op: str, a: i32, b: i32) -> bool:
    if op == "lt":
        return a < b
    if op == "le":
        return a <= b
    if op == "gt":
        return a > b
    if op == "ge":
        return a >= b
    if op == "eq":
        return a == b
    if op == "ne":
        return a != b
    return false

// apply_bool applies and/or/xor/nand/nor/xnor/imply to booleans.
fn apply_bool(op: str, a: bool, b: bool) -> bool:
    if op == "and":
        return a && b
    if op == "or":
        return a || b
    if op == "xor":
        return a != b
    if op == "nand":
        return !(a && b)
    if op == "nor":
        return !(a || b)
    if op == "xnor":
        return a == b
    if op == "imply":
        return !a || b
    return false

// text_relation compares or tests two strings by operation name.
fn text_relation(op: str, a: str, b: str) -> bool:
    if op == "eq":
        return a == b
    if op == "ne":
        return a != b
    if op == "lt":
        return a < b
    if op == "le":
        return a <= b
    if op == "gt":
        return a > b
    if op == "ge":
        return a >= b
    if op == "starts":
        return starts_with(a, b)
    if op == "ends":
        return ends_with(a, b)
    if op == "contains":
        return contains(a, b)
    return false

// pow_i64 raises base to a non-negative i32 power.
fn pow_i64(base: i64, exp: i32) -> i64:
    if exp < 0:
        return 0
    out = i64(1)
    for i in 0..exp:
        out = out * base
    return out

fn _gcd64(a: i64, b: i64) -> i64:
    x = a
    y = b
    if x < 0:
        x = -x
    if y < 0:
        y = -y
    while y != 0:
        t = x % y
        x = y
        y = t
    return x

// gcd_i32 gives the non-negative greatest common divisor.
fn gcd_i32(a: i32, b: i32) -> i32:
    return i32(_gcd64(i64(a), i64(b)))

// lcm_i64 gives the non-negative least common multiple (0 if either is 0).
fn lcm_i64(a: i64, b: i64) -> i64:
    x = a
    y = b
    if x < 0:
        x = -x
    if y < 0:
        y = -y
    if x == 0 || y == 0:
        return 0
    return (x / _gcd64(x, y)) * y

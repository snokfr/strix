// cpp_compare - three-way comparisons and range checks
// Ported subset of C++ <compare>.

fn cmp_i32(a: i32, b: i32) -> i32:
    if a < b:
        return -1
    if a > b:
        return 1
    return 0

fn cmp_i64(a: i64, b: i64) -> i32:
    if a < b:
        return -1
    if a > b:
        return 1
    return 0

fn cmp_decimal(a: f64, b: f64) -> i32:
    if a < b:
        return -1
    if a > b:
        return 1
    return 0

fn cmp_str(a: str, b: str) -> i32:
    n = len(a)
    if len(b) < n:
        n = len(b)
    for i in 0..n:
        ca = ord(char_at(a, i))
        cb = ord(char_at(b, i))
        if ca < cb:
            return -1
        if ca > cb:
            return 1
    if len(a) < len(b):
        return -1
    if len(a) > len(b):
        return 1
    return 0

fn sign_of(n: i32) -> i32:
    if n < 0:
        return -1
    if n > 0:
        return 1
    return 0

fn between(x: i32, lo: i32, hi: i32) -> bool:
    return x >= lo && x <= hi

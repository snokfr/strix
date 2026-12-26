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

fn cmp_bool(a: bool, b: bool) -> i32:
    if a == b:
        return 0
    if a:
        return 1
    return -1

fn cmp_ignore_case(a: str, b: str) -> i32:
    return cmp_str(lower(a), lower(b))

fn clamp_i64(x: i64, lo: i64, hi: i64) -> i64:
    if x < lo:
        return lo
    if x > hi:
        return hi
    return x

fn range_size(lo: i32, hi: i32) -> i64:
    if hi < lo:
        return 0
    return i64(hi) - i64(lo) + 1

fn median3_i32(a: i32, b: i32, c: i32) -> i32:
    x = a
    y = b
    z = c
    if x > y:
        t = x
        x = y
        y = t
    if y > z:
        t = y
        y = z
        z = t
    if x > y:
        t = x
        x = y
        y = t
    return y

fn sort3_i32(a: i32, b: i32, c: i32) -> str:
    x = a
    y = b
    z = c
    if x > y:
        t = x
        x = y
        y = t
    if y > z:
        t = y
        y = z
        z = t
    if x > y:
        t = x
        x = y
        y = t
    return str(x) + "," + str(y) + "," + str(z)

fn approx_cmp(a: f64, b: f64, eps: f64) -> i32:
    d = a - b
    if d < 0.0:
        d = -d
    e = eps
    if e < 0.0:
        e = -e
    if d <= e:
        return 0
    if a < b:
        return -1
    return 1

fn compare_length(a: str, b: str) -> i32:
    if len(a) < len(b):
        return -1
    if len(a) > len(b):
        return 1
    return 0

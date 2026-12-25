// fractions - exact fractions kept as a numerator and a denominator
// Ported subset of Python's fractions library.

fn gcd_i(a: i64, b: i64) -> i64:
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

fn reduce_num(num: i64, den: i64) -> i64:
    if den == 0:
        return num
    if den < 0:
        num = -num
        den = -den
    g = gcd_i(num, den)
    if g != 0:
        num = num / g
    return num

fn reduce_den(num: i64, den: i64) -> i64:
    if den == 0:
        return 0
    if den < 0:
        num = -num
        den = -den
    g = gcd_i(num, den)
    if g != 0:
        den = den / g
    return den

fn add_num(a: i64, b: i64, c: i64, d: i64) -> i64:
    return reduce_num(a * d + c * b, b * d)

fn add_den(a: i64, b: i64, c: i64, d: i64) -> i64:
    return reduce_den(a * d + c * b, b * d)

fn compare(a: i64, b: i64, c: i64, d: i64) -> i32:
    if b == 0 || d == 0:
        return 0
    left = a * d
    right = c * b
    if left < right:
        return -1
    if left > right:
        return 1
    return 0

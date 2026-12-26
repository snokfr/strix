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

fn sub_num(a: i64, b: i64, c: i64, d: i64) -> i64:
    return reduce_num(a * d - c * b, b * d)

fn sub_den(a: i64, b: i64, c: i64, d: i64) -> i64:
    return reduce_den(a * d - c * b, b * d)

fn mul_num(a: i64, b: i64, c: i64, d: i64) -> i64:
    return reduce_num(a * c, b * d)

fn mul_den(a: i64, b: i64, c: i64, d: i64) -> i64:
    return reduce_den(a * c, b * d)

fn div_num(a: i64, b: i64, c: i64, d: i64) -> i64:
    if c == 0:
        return 0
    return reduce_num(a * d, b * c)

fn div_den(a: i64, b: i64, c: i64, d: i64) -> i64:
    if c == 0:
        return 0
    return reduce_den(a * d, b * c)

fn to_decimal(a: i64, b: i64) -> f64:
    if b == 0:
        return 0.0
    return f64(a) / f64(b)

fn is_whole(a: i64, b: i64) -> bool:
    if b == 0:
        return false
    return a % b == 0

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

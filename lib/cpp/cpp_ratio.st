// cpp_ratio - fraction values, arithmetic and comparison
// Ported subset of C++ <ratio>.

fn gcd64(a: i64, b: i64) -> i64:
    x = a
    if x < 0:
        x = -x
    y = b
    if y < 0:
        y = -y
    while y != 0:
        t = x % y
        x = y
        y = t
    return x

fn ratio_value(num: i64, den: i64) -> f64:
    if den == 0:
        return 0.0
    return f64(num) / f64(den)

fn ratio_add(n1: i64, d1: i64, n2: i64, d2: i64) -> f64:
    if d1 == 0 || d2 == 0:
        return 0.0
    return f64(n1) / f64(d1) + f64(n2) / f64(d2)

fn ratio_mul(n1: i64, d1: i64, n2: i64, d2: i64) -> f64:
    if d1 == 0 || d2 == 0:
        return 0.0
    return (f64(n1) * f64(n2)) / (f64(d1) * f64(d2))

fn ratio_less(n1: i64, d1: i64, n2: i64, d2: i64) -> bool:
    if d1 == 0 || d2 == 0:
        return false
    a = n1
    b = d1
    c = n2
    d = d2
    if b < 0:
        a = -a
        b = -b
    if d < 0:
        c = -c
        d = -d
    return a * d < c * b

fn ratio_equal(n1: i64, d1: i64, n2: i64, d2: i64) -> bool:
    if d1 == 0 || d2 == 0:
        return false
    a = n1
    b = d1
    c = n2
    d = d2
    if b < 0:
        a = -a
        b = -b
    if d < 0:
        c = -c
        d = -d
    return a * d == c * b

fn ratio_reduce_num(num: i64, den: i64) -> i64:
    if den == 0:
        return num
    g = gcd64(num, den)
    if g == 0:
        return 0
    return num / g

fn ratio_reduce_den(num: i64, den: i64) -> i64:
    if den == 0:
        return 1
    g = gcd64(num, den)
    if g == 0:
        return 1
    r = den / g
    if r < 0:
        r = -r
    return r

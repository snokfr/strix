// cpp_numeric - gcd, lcm, ranges and dot products
// Ported subset of C++ <numeric>.

fn gcd(a: i32, b: i32) -> i32:
    x = abs(a)
    y = abs(b)
    while y != 0:
        t = x % y
        x = y
        y = t
    return x

fn lcm(a: i32, b: i32) -> i32:
    if a == 0 || b == 0:
        return 0
    g = gcd(a, b)
    v = i64(a / g) * i64(b)
    if v < 0:
        v = -v
    return i32(v)

fn sum_range(a: i32, b: i32) -> i64:
    total = i64(0)
    for i in a..=b:
        total += i64(i)
    return total

fn product_range(a: i32, b: i32) -> i64:
    total = i64(1)
    for i in a..=b:
        total *= i64(i)
    return total

fn dot3(a1: f64, a2: f64, a3: f64, b1: f64, b2: f64, b3: f64) -> f64:
    return a1 * b1 + a2 * b2 + a3 * b3

fn mean3(a: f64, b: f64, c: f64) -> f64:
    return (a + b + c) / 3.0

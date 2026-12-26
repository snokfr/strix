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

fn gcd3(a: i32, b: i32, c: i32) -> i32:
    return gcd(gcd(a, b), c)

fn lcm3(a: i32, b: i32, c: i32) -> i32:
    return lcm(lcm(a, b), c)

fn abs_diff(a: i32, b: i32) -> i64:
    d = i64(a) - i64(b)
    if d < 0:
        d = -d
    return d

fn clamp_value(value: i32, low: i32, high: i32) -> i32:
    if high < low:
        t = low
        low = high
        high = t
    if value < low:
        return low
    if value > high:
        return high
    return value

fn lerp(a: f64, b: f64, t: f64) -> f64:
    return a + (b - a) * t

fn sum_squares(a: i32, b: i32) -> i64:
    if b < a:
        return 0
    total = i64(0)
    for i in a..=b:
        total += i64(i) * i64(i)
    return total

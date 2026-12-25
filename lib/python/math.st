// math - small math helpers
// Ported subset of Python's math library.

fn pi() -> f64:
    return 3.141592653589793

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
    return abs(a / gcd(a, b) * b)

fn isqrt(n: i32) -> i32:
    if n <= 0:
        return 0
    r = 0
    while (r + 1) * (r + 1) <= n:
        r += 1
    return r

fn hypot(a: f64, b: f64) -> f64:
    return sqrt(a * a + b * b)

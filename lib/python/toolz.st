// toolz - small functional helpers (toolz-inspired subset)
// Ported subset of toolz.

fn identity(x: i32) -> i32:
    return x

fn clamp(x: i32, lo: i32, hi: i32) -> i32:
    if x < lo:
        return lo
    if x > hi:
        return hi
    return x

fn between(x: i32, lo: i32, hi: i32) -> bool:
    return x >= lo && x <= hi

fn lerp(a: f64, b: f64, t: f64) -> f64:
    return a + (b - a) * t

fn sum_to(n: i32) -> i32:
    if n <= 0:
        return 0
    return n * (n + 1) / 2

fn sign_of(x: i32) -> i32:
    if x > 0:
        return 1
    if x < 0:
        return -1
    return 0

fn clamp_decimal(x: f64, lo: f64, hi: f64) -> f64:
    if x < lo:
        return lo
    if x > hi:
        return hi
    return x

fn between_decimal(x: f64, lo: f64, hi: f64) -> bool:
    return x >= lo && x <= hi

fn sign_decimal(x: f64) -> i32:
    if x > 0.0:
        return 1
    if x < 0.0:
        return -1
    return 0

fn inverse_lerp(a: f64, b: f64, x: f64) -> f64:
    if a == b:
        return 0.0
    t = (x - a) / (b - a)
    if t < 0.0:
        return 0.0
    if t > 1.0:
        return 1.0
    return t

fn map_range(x: f64, in_lo: f64, in_hi: f64, out_lo: f64, out_hi: f64) -> f64:
    t = inverse_lerp(in_lo, in_hi, x)
    return out_lo + (out_hi - out_lo) * t

fn smoothstep(edge0: f64, edge1: f64, x: f64) -> f64:
    if edge0 == edge1:
        return 0.0
    t = inverse_lerp(edge0, edge1, x)
    return t * t * (3.0 - 2.0 * t)

fn approx_equal(a: f64, b: f64, eps: f64) -> bool:
    e = eps
    if e < 0.0:
        e = -e
    d = a - b
    if d < 0.0:
        d = -d
    return d <= e

fn gcd_i32(a: i32, b: i32) -> i32:
    x = a
    y = b
    if x < 0:
        x = -x
    if y < 0:
        y = -y
    while y != 0:
        t = y
        y = x % y
        x = t
    return x

fn lcm_i32(a: i32, b: i32) -> i32:
    if a == 0 || b == 0:
        return 0
    g = gcd_i32(a, b)
    if g == 0:
        return 0
    v = i64(a / g) * i64(b)
    if v < 0:
        v = -v
    return i32(v)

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

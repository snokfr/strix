// numpy - scalar helpers for small vectors and arrays
// Ported subset of the numpy package.

fn dot2(a: f64, b: f64, c: f64, d: f64) -> f64:
    return a * c + b * d

fn norm2(x: f64, y: f64) -> f64:
    return sqrt(x * x + y * y)

fn clip(x: f64, lo: f64, hi: f64) -> f64:
    if hi < lo:
        return lo
    if x < lo:
        return lo
    if x > hi:
        return hi
    return x

fn linspace_step(start: f64, stop: f64, count: i32) -> f64:
    if count <= 1:
        return 0.0
    return (stop - start) / f64(count - 1)

fn avg3(a: f64, b: f64, c: f64) -> f64:
    return (a + b + c) / 3.0

fn argmax3(a: f64, b: f64, c: f64) -> i32:
    if b > a && b >= c:
        return 1
    if c > a && c > b:
        return 2
    return 0

fn lerp(a: f64, b: f64, t: f64) -> f64:
    return a + (b - a) * t

fn midpoint(a: f64, b: f64) -> f64:
    return (a + b) / 2.0

fn sigmoid(x: f64) -> f64:
    return 1.0 / (1.0 + exp(0.0 - x))

fn variance3(a: f64, b: f64, c: f64) -> f64:
    mean = (a + b + c) / 3.0
    d1 = a - mean
    d2 = b - mean
    d3 = c - mean
    return (d1 * d1 + d2 * d2 + d3 * d3) / 3.0

fn stdev3(a: f64, b: f64, c: f64) -> f64:
    return sqrt(variance3(a, b, c))

fn median3(a: f64, b: f64, c: f64) -> f64:
    if (a <= b && b <= c) || (c <= b && b <= a):
        return b
    if (b <= a && a <= c) || (c <= a && a <= b):
        return a
    return c

fn norm3(x: f64, y: f64, z: f64) -> f64:
    return sqrt(x * x + y * y + z * z)

fn dot3(a: f64, b: f64, c: f64, d: f64, e: f64, f: f64) -> f64:
    return a * d + b * e + c * f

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

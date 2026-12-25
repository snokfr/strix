// statistics - mean, spread, and middle of three values
// Ported subset of Python's statistics library.

fn mean3(a: f64, b: f64, c: f64) -> f64:
    return (a + b + c) / 3.0

fn variance3(a: f64, b: f64, c: f64) -> f64:
    m = mean3(a, b, c)
    sq = (a - m) * (a - m) + (b - m) * (b - m) + (c - m) * (c - m)
    return sq / 3.0

fn stddev3(a: f64, b: f64, c: f64) -> f64:
    return sqrt(variance3(a, b, c))

fn median3(a: f64, b: f64, c: f64) -> f64:
    if a > b:
        t = a
        a = b
        b = t
    if b > c:
        t = b
        b = c
        c = t
    if a > b:
        t = a
        a = b
        b = t
    return b

fn range3(a: f64, b: f64, c: f64) -> f64:
    return max(a, max(b, c)) - min(a, min(b, c))

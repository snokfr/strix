// cpp_valarray - numeric operations on short lists of values
// Ported subset of C++ <valarray>.

fn val_sum4(a: f64, b: f64, c: f64, d: f64) -> f64:
    return a + b + c + d

fn val_mean4(a: f64, b: f64, c: f64, d: f64) -> f64:
    return (a + b + c + d) / 4.0

fn val_dot4(a1: f64, a2: f64, a3: f64, a4: f64, b1: f64, b2: f64, b3: f64, b4: f64) -> f64:
    return a1 * b1 + a2 * b2 + a3 * b3 + a4 * b4

fn val_norm4(a: f64, b: f64, c: f64, d: f64) -> f64:
    return sqrt(a * a + b * b + c * c + d * d)

fn val_max4(a: f64, b: f64, c: f64, d: f64) -> f64:
    m = a
    if b > m:
        m = b
    if c > m:
        m = c
    if d > m:
        m = d
    return m

fn val_min4(a: f64, b: f64, c: f64, d: f64) -> f64:
    m = a
    if b < m:
        m = b
    if c < m:
        m = c
    if d < m:
        m = d
    return m

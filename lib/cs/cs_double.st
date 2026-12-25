// cs_double - decimal number helpers
// Ported subset of .NET System.Double helpers.

fn approx_equal(a: f64, b: f64, eps: f64) -> bool:
    d = a - b
    if d < 0.0:
        d = -d
    e = eps
    if e < 0.0:
        e = -e
    return d <= e

fn is_integer_value(x: f64) -> bool:
    return floor(x) == x

fn clamp_float(x: f64, low: f64, high: f64) -> f64:
    if x < low:
        return low
    if x > high:
        return high
    return x

fn lerp(a: f64, b: f64, t: f64) -> f64:
    return a + (b - a) * t

fn round_digits(x: f64, digits: i32) -> f64:
    scale = pow(10.0, f64(digits))
    if x >= 0.0:
        return floor(x * scale + 0.5) / scale
    return -floor(-x * scale + 0.5) / scale

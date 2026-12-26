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

// is_approx_zero is true when |x| is within |eps| of zero.
fn is_approx_zero(x: f64, eps: f64) -> bool:
    e = eps
    if e < 0.0:
        e = -e
    return abs(x) <= e

// min_of gives the smaller of two decimal values.
fn min_of(a: f64, b: f64) -> f64:
    if a < b:
        return a
    return b

// max_of gives the larger of two decimal values.
fn max_of(a: f64, b: f64) -> f64:
    if a > b:
        return a
    return b

// frac_part gives the non-negative fractional part of x (x - floor(x)).
fn frac_part(x: f64) -> f64:
    return x - floor(x)

// round_half_even rounds to the nearest integer, with ties to even.
fn round_half_even(x: f64) -> f64:
    f = floor(x)
    diff = x - f
    if diff < 0.5:
        return f
    if diff > 0.5:
        return f + 1.0
    if floor(f / 2.0) * 2.0 == f:
        return f
    return f + 1.0

// percent_change gives (new - old) / |old| * 100, or 0 when old is 0.
fn percent_change(old: f64, new: f64) -> f64:
    if old == 0.0:
        return 0.0
    return (new - old) / abs(old) * 100.0

// normalize_range maps low..high onto 0..1 and clamps outside values.
fn normalize_range(x: f64, low: f64, high: f64) -> f64:
    if high <= low:
        return 0.0
    return clamp_float((x - low) / (high - low), 0.0, 1.0)

// is_between is true when low <= x <= high.
fn is_between(x: f64, low: f64, high: f64) -> bool:
    return x >= low && x <= high

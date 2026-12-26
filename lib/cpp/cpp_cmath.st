// cpp_cmath - angles, logarithms, closeness and sign helpers
// Ported subset of C++ <cmath>.

fn deg_to_rad(d: f64) -> f64:
    return d * 3.141592653589793 / 180.0

fn rad_to_deg(r: f64) -> f64:
    return r * 180.0 / 3.141592653589793

fn log_base(x: f64, base: f64) -> f64:
    if x <= 0.0 || base <= 0.0 || base == 1.0:
        return 0.0
    return log(x) / log(base)

fn is_close(a: f64, b: f64, eps: f64) -> bool:
    if eps < 0.0:
        eps = -eps
    return abs(a - b) <= eps

fn signum(x: f64) -> i32:
    if x > 0.0:
        return 1
    if x < 0.0:
        return -1
    return 0

fn wrap_angle(deg: f64) -> f64:
    r = deg - 360.0 * floor(deg / 360.0)
    if r < 0.0:
        r += 360.0
    if r >= 360.0:
        r -= 360.0
    return r

// cube_root gives the real cube root, including for negative values.
fn cube_root(x: f64) -> f64:
    if x < 0.0:
        return -pow(-x, 1.0 / 3.0)
    return pow(x, 1.0 / 3.0)

// distance2d gives the Euclidean distance between two points.
fn distance2d(x1: f64, y1: f64, x2: f64, y2: f64) -> f64:
    dx = x2 - x1
    dy = y2 - y1
    return sqrt(dx * dx + dy * dy)

// mod_positive gives a - b * floor(a / b), matching floor modulo; 0 if b is 0.
fn mod_positive(a: f64, b: f64) -> f64:
    if b == 0.0:
        return 0.0
    return a - b * floor(a / b)

// clamp_unit clamps a decimal to the 0..1 interval.
fn clamp_unit(x: f64) -> f64:
    if x < 0.0:
        return 0.0
    if x > 1.0:
        return 1.0
    return x

// percent_error gives |actual - expected| / |expected| * 100, or 0 for expected 0.
fn percent_error(actual: f64, expected: f64) -> f64:
    if expected == 0.0:
        return 0.0
    return abs(actual - expected) / abs(expected) * 100.0

// quadratic_discriminant gives b*b - 4*a*c.
fn quadratic_discriminant(a: f64, b: f64, c: f64) -> f64:
    return b * b - 4.0 * a * c

// is_nan_value is true when a decimal value is NaN.
fn is_nan_value(x: f64) -> bool:
    return x != x

// is_finite_value is true for normal finite decimal values (not NaN or infinity).
fn is_finite_value(x: f64) -> bool:
    return x * 0.0 == 0.0

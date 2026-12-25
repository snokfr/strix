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

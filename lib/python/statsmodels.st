// statsmodels - summary statistics and simple linear regression helpers
// Ported subset of Python's statsmodels library.
//
// The functions take pre-computed sums, so they need no arrays:
// n, sum_x, sum_y, sum_xy, sum_x2, sum_y2.

fn mean(total: f64, n: i32) -> f64:
    if n <= 0:
        return 0.0
    return total / f64(n)

fn variance(sum_sq: f64, total: f64, n: i32) -> f64:
    if n <= 0:
        return 0.0
    m = total / f64(n)
    v = sum_sq / f64(n) - m * m
    if v < 0.0:
        return 0.0
    return v

fn covariance(sum_xy: f64, sum_x: f64, sum_y: f64, n: i32) -> f64:
    if n <= 0:
        return 0.0
    return sum_xy / f64(n) - (sum_x / f64(n)) * (sum_y / f64(n))

fn correlation(sum_xy: f64, sum_x: f64, sum_y: f64, sum_x2: f64, sum_y2: f64, n: i32) -> f64:
    if n <= 0:
        return 0.0
    cov = sum_xy / f64(n) - (sum_x / f64(n)) * (sum_y / f64(n))
    vx = sum_x2 / f64(n) - (sum_x / f64(n)) * (sum_x / f64(n))
    vy = sum_y2 / f64(n) - (sum_y / f64(n)) * (sum_y / f64(n))
    if vx <= 0.0 || vy <= 0.0:
        return 0.0
    return cov / sqrt(vx * vy)

fn ols_slope(sum_xy: f64, sum_x: f64, sum_y: f64, sum_x2: f64, n: i32) -> f64:
    if n <= 0:
        return 0.0
    den = f64(n) * sum_x2 - sum_x * sum_x
    if den == 0.0:
        return 0.0
    return (f64(n) * sum_xy - sum_x * sum_y) / den

fn ols_intercept(sum_xy: f64, sum_x: f64, sum_y: f64, sum_x2: f64, n: i32) -> f64:
    if n <= 0:
        return 0.0
    slope = ols_slope(sum_xy, sum_x, sum_y, sum_x2, n)
    return (sum_y - slope * sum_x) / f64(n)

fn residual(observed: f64, x: f64, slope: f64, intercept: f64) -> f64:
    return observed - (slope * x + intercept)

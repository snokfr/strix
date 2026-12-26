// scipy - numerical integration and statistics helpers
// Ported subset of the scipy package.

fn trapezoid(a: f64, b: f64, fa: f64, fb: f64) -> f64:
    return (b - a) * (fa + fb) / 2.0

fn simpson(a: f64, b: f64, fa: f64, fm: f64, fb: f64) -> f64:
    return (b - a) * (fa + 4.0 * fm + fb) / 6.0

fn sigmoid(x: f64) -> f64:
    return 1.0 / (1.0 + exp(-x))

fn softplus(x: f64) -> f64:
    return log(1.0 + exp(x))

fn zscore(x: f64, mean: f64, std: f64) -> f64:
    if std == 0.0:
        return 0.0
    return (x - mean) / std

fn relu(x: f64) -> f64:
    if x > 0.0:
        return x
    return 0.0

fn leaky_relu(x: f64, alpha: f64) -> f64:
    if x > 0.0:
        return x
    return alpha * x

fn mean3(a: f64, b: f64, c: f64) -> f64:
    return (a + b + c) / 3.0

fn variance3(a: f64, b: f64, c: f64) -> f64:
    m = mean3(a, b, c)
    da = a - m
    db = b - m
    dc = c - m
    return (da * da + db * db + dc * dc) / 3.0

fn stddev3(a: f64, b: f64, c: f64) -> f64:
    return sqrt(variance3(a, b, c))

fn norm3(x: f64, y: f64, z: f64) -> f64:
    return sqrt(x * x + y * y + z * z)

fn binary_entropy(p: f64) -> f64:
    if p <= 0.0 || p >= 1.0:
        return 0.0
    q = 1.0 - p
    return -(p * log2(p) + q * log2(q))

fn clamp(x: f64, lo: f64, hi: f64) -> f64:
    if lo > hi:
        t = lo
        lo = hi
        hi = t
    if x < lo:
        return lo
    if x > hi:
        return hi
    return x

fn gaussian(x: f64, mean: f64, std: f64) -> f64:
    if std <= 0.0:
        return 0.0
    z = (x - mean) / std
    return exp(-0.5 * z * z) / (std * sqrt(2.0 * 3.141592653589793))

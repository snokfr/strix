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

fn gaussian(x: f64, mean: f64, std: f64) -> f64:
    if std <= 0.0:
        return 0.0
    z = (x - mean) / std
    return exp(-0.5 * z * z) / (std * sqrt(2.0 * 3.141592653589793))

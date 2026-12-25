// cmath - helpers for complex numbers given as two decimal parts
// Ported subset of Python's cmath library.

fn modulus(re: f64, im: f64) -> f64:
    return sqrt(re * re + im * im)

fn polar_real(magnitude: f64, angle: f64) -> f64:
    return magnitude * cos(angle)

fn polar_imag(magnitude: f64, angle: f64) -> f64:
    return magnitude * sin(angle)

fn mul_real(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    return ar * br - ai * bi

fn mul_imag(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    return ar * bi + ai * br

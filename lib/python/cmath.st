// cmath - complex-number helpers given as real and imaginary decimal parts
// Ported subset of Python's cmath library: arithmetic, polar form, angle,
// exponential, logarithm, square root, and power helpers.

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

fn add_real(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    return ar + br

fn add_imag(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    return ai + bi

fn sub_real(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    return ar - br

fn sub_imag(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    return ai - bi

fn div_real(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    d = br * br + bi * bi
    if d == 0.0:
        return 0.0
    return (ar * br + ai * bi) / d

fn div_imag(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    d = br * br + bi * bi
    if d == 0.0:
        return 0.0
    return (ai * br - ar * bi) / d

fn conjugate_real(re: f64, im: f64) -> f64:
    return re

fn conjugate_imag(re: f64, im: f64) -> f64:
    return 0.0 - im

// arg gives the polar angle in radians from atan2(im, re).
fn arg(re: f64, im: f64) -> f64:
    return atan2(im, re)

fn exp_real(re: f64, im: f64) -> f64:
    return exp(re) * cos(im)

fn exp_imag(re: f64, im: f64) -> f64:
    return exp(re) * sin(im)

fn log_real(re: f64, im: f64) -> f64:
    m = modulus(re, im)
    if m == 0.0:
        return 0.0
    return log(m)

fn log_imag(re: f64, im: f64) -> f64:
    return atan2(im, re)

fn sqrt_real(re: f64, im: f64) -> f64:
    if re == 0.0 && im == 0.0:
        return 0.0
    if im == 0.0 && re < 0.0:
        return 0.0
    return sqrt(modulus(re, im)) * cos(atan2(im, re) / 2.0)

fn sqrt_imag(re: f64, im: f64) -> f64:
    if re == 0.0 && im == 0.0:
        return 0.0
    if im == 0.0 && re < 0.0:
        return sqrt(0.0 - re)
    if im == 0.0:
        return 0.0
    return sqrt(modulus(re, im)) * sin(atan2(im, re) / 2.0)

fn pow_real(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    m = modulus(ar, ai)
    if m == 0.0:
        if br == 0.0 && bi == 0.0:
            return 1.0
        return 0.0
    a = atan2(ai, ar)
    r = exp(br * log(m) - bi * a)
    return r * cos(br * a + bi * log(m))

fn pow_imag(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    m = modulus(ar, ai)
    if m == 0.0:
        return 0.0
    a = atan2(ai, ar)
    r = exp(br * log(m) - bi * a)
    return r * sin(br * a + bi * log(m))

fn norm_sq(re: f64, im: f64) -> f64:
    return re * re + im * im

fn angle_deg(re: f64, im: f64) -> f64:
    if re == 0.0 && im == 0.0:
        return 0.0
    return degrees(atan2(im, re))

fn is_zero(re: f64, im: f64) -> bool:
    return re == 0.0 && im == 0.0

fn nearly_equal(ar: f64, ai: f64, br: f64, bi: f64) -> bool:
    return modulus(ar - br, ai - bi) < 0.000000001

fn recip_real(re: f64, im: f64) -> f64:
    d = re * re + im * im
    if d == 0.0:
        return 0.0
    return re / d

fn recip_imag(re: f64, im: f64) -> f64:
    d = re * re + im * im
    if d == 0.0:
        return 0.0
    return 0.0 - im / d

fn distance(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    return modulus(ar - br, ai - bi)

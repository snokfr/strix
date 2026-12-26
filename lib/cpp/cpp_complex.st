// cpp_complex - complex number arithmetic using real and imaginary parts
// Ported subset of C++ <complex>.

fn c_mag(re: f64, im: f64) -> f64:
    return sqrt(re * re + im * im)

fn c_add_real(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    return ar + br

fn c_add_imag(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    return ai + bi

fn c_mul_real(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    return ar * br - ai * bi

fn c_mul_imag(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    return ar * bi + ai * br

fn c_pow_mag(re: f64, im: f64, n: i32) -> f64:
    return pow(sqrt(re * re + im * im), f64(n))

fn c_sub_real(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    return ar - br

fn c_sub_imag(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    return ai - bi

fn c_div_real(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    denom = br * br + bi * bi
    if denom == 0.0:
        return 0.0
    return (ar * br + ai * bi) / denom

fn c_div_imag(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    denom = br * br + bi * bi
    if denom == 0.0:
        return 0.0
    return (ai * br - ar * bi) / denom

fn c_conj_imag(ai: f64) -> f64:
    return 0.0 - ai

fn c_arg(re: f64, im: f64) -> f64:
    return atan2(im, re)

fn c_norm_sq(re: f64, im: f64) -> f64:
    return re * re + im * im

fn c_distance(ar: f64, ai: f64, br: f64, bi: f64) -> f64:
    dr = ar - br
    di = ai - bi
    return sqrt(dr * dr + di * di)

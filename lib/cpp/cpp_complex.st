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

// mpmath - series and iterative algorithms for decimal math
// Ported subset of the mpmath package.

fn pi_leibniz(terms: i32) -> f64:
    if terms <= 0:
        return 0.0
    sum = 0.0
    for k in 0..terms:
        term = 4.0 / f64(2 * k + 1)
        if k % 2 == 0:
            sum = sum + term
        else:
            sum = sum - term
    return sum

fn pi_nilakantha(terms: i32) -> f64:
    if terms <= 0:
        return 3.0
    sum = 3.0
    for k in 1..=terms:
        d = f64(2 * k)
        term = 4.0 / (d * (d + 1.0) * (d + 2.0))
        if k % 2 == 1:
            sum = sum + term
        else:
            sum = sum - term
    return sum

fn exp_series(x: f64, terms: i32) -> f64:
    if terms <= 0:
        return 0.0
    sum = 1.0
    term = 1.0
    for k in 1..terms:
        term = term * x / f64(k)
        sum = sum + term
    return sum

fn sin_series(x: f64, terms: i32) -> f64:
    if terms <= 0:
        return 0.0
    sum = x
    term = x
    xx = x * x
    for k in 1..terms:
        term = -term * xx / f64((2 * k) * (2 * k + 1))
        sum = sum + term
    return sum

fn cos_series(x: f64, terms: i32) -> f64:
    if terms <= 0:
        return 0.0
    sum = 1.0
    term = 1.0
    xx = x * x
    for k in 1..terms:
        term = -term * xx / f64((2 * k - 1) * (2 * k))
        sum = sum + term
    return sum

fn newton_sqrt(x: f64, guesses: i32) -> f64:
    if x <= 0.0:
        return 0.0
    g = x / 2.0
    if g == 0.0:
        g = 1.0
    n = guesses
    if n < 1:
        n = 1
    for i in 0..n:
        g = 0.5 * (g + x / g)
    return g

fn sinh_series(x: f64, terms: i32) -> f64:
    if terms <= 0:
        return 0.0
    sum = x
    term = x
    xx = x * x
    for k in 1..terms:
        term = term * xx / f64((2 * k) * (2 * k + 1))
        sum = sum + term
    return sum

fn cosh_series(x: f64, terms: i32) -> f64:
    if terms <= 0:
        return 0.0
    sum = 1.0
    term = 1.0
    xx = x * x
    for k in 1..terms:
        term = term * xx / f64((2 * k - 1) * (2 * k))
        sum = sum + term
    return sum

fn ln1p_series(x: f64, terms: i32) -> f64:
    if terms <= 0 || x <= -1.0:
        return 0.0
    sum = 0.0
    power = x
    for k in 1..=terms:
        term = power / f64(k)
        if k % 2 == 1:
            sum = sum + term
        else:
            sum = sum - term
        power = power * x
    return sum

fn geometric_sum(first: f64, ratio: f64, terms: i32) -> f64:
    if terms <= 0:
        return 0.0
    total = 0.0
    term = first
    for i in 0..terms:
        total = total + term
        term = term * ratio
    return total

fn harmonic_sum(terms: i32) -> f64:
    if terms <= 0:
        return 0.0
    total = 0.0
    for k in 1..=terms:
        total = total + 1.0 / f64(k)
    return total

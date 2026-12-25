// sympy - scalar algebra helpers
// Ported subset of the sympy package.

fn poly2_eval(a: f64, b: f64, c: f64, x: f64) -> f64:
    return a * x * x + b * x + c

fn poly2_discriminant(a: f64, b: f64, c: f64) -> f64:
    return b * b - 4.0 * a * c

fn deriv_poly2_slope(a: f64, b: f64, x: f64) -> f64:
    return 2.0 * a * x + b

fn factor_count(n: i64) -> i32:
    if n < 0:
        n = -n
    if n < 2:
        return 0
    total = 0
    d = i64(2)
    while d <= n / d:
        if n % d == 0:
            total += 1
            while n % d == 0:
                n = n / d
        d += 1
    if n > 1:
        total += 1
    return total

fn divisors_count(n: i64) -> i32:
    if n <= 0:
        return 0
    total = 0
    i = i64(1)
    while i <= n / i:
        if n % i == 0:
            if i == n / i:
                total += 1
            else:
                total += 2
        i += 1
    return total

fn is_perfect_square(n: i64) -> bool:
    if n < 0:
        return false
    if n == 0:
        return true
    lo = i64(1)
    hi = n
    if hi > 3037000499:
        hi = i64(3037000499)
    while lo <= hi:
        mid = lo + (hi - lo) / 2
        q = n / mid
        if mid == q && n % mid == 0:
            return true
        if mid < q:
            lo = mid + 1
        else:
            hi = mid - 1
    return false

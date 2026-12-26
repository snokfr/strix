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

fn gcd_pair(a: i64, b: i64) -> i64:
    x = a
    y = b
    if x < 0:
        x = -x
    if y < 0:
        y = -y
    while y != 0:
        t = x % y
        x = y
        y = t
    return x

fn lcm_pair(a: i64, b: i64) -> i64:
    if a == 0 || b == 0:
        return 0
    g = gcd_pair(a, b)
    if g == 0:
        return 0
    v = (a / g) * b
    if v < 0:
        return -v
    return v

fn factorial_i32(n: i32) -> i64:
    if n < 0 || n > 20:
        return 0
    total = i64(1)
    i = 2
    while i <= n:
        total = total * i64(i)
        i += 1
    return total

fn fib_i64(n: i32) -> i64:
    if n < 0 || n > 92:
        return 0
    a = i64(0)
    b = i64(1)
    for i in 0..n:
        nxt = a + b
        a = b
        b = nxt
    return a

fn is_prime(n: i64) -> bool:
    if n < 2:
        return false
    if n == 2:
        return true
    if n % 2 == 0:
        return false
    d = i64(3)
    while d <= n / d:
        if n % d == 0:
            return false
        d += 2
    return true

fn sum_digits(n: i64) -> i32:
    v = n
    if v < 0:
        v = -v
    total = 0
    while v > 0:
        total += i32(v % 10)
        v = v / 10
    return total

fn reverse_i64(n: i64) -> i64:
    neg = n < 0
    v = n
    if neg:
        v = -v
    rev = i64(0)
    while v > 0:
        rev = rev * 10 + v % 10
        v = v / 10
    if neg:
        return -rev
    return rev

fn poly3_eval(a: f64, b: f64, c: f64, d: f64, x: f64) -> f64:
    return ((a * x + b) * x + c) * x + d

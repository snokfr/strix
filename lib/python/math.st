// math - small math helpers
// Ported subset of Python's math library.

fn pi() -> f64:
    return 3.141592653589793

fn gcd(a: i32, b: i32) -> i32:
    x = abs(a)
    y = abs(b)
    while y != 0:
        t = x % y
        x = y
        y = t
    return x

fn lcm(a: i32, b: i32) -> i32:
    if a == 0 || b == 0:
        return 0
    return abs(a / gcd(a, b) * b)

fn isqrt(n: i32) -> i32:
    if n <= 0:
        return 0
    r = 0
    while r + 1 <= n / (r + 1):
        r += 1
    return r

fn factorial(n: i32) -> i64:
    if n < 0 || n > 20:
        return -1
    out = i64(1)
    for i in 1..n + 1:
        out = out * i64(i)
    return out

fn comb(n: i32, k: i32) -> i64:
    if n < 0 || k < 0 || k > n:
        return 0
    kk = k
    if n - k < kk:
        kk = n - k
    result = i64(1)
    for i in 1..kk + 1:
        num = i64(n - kk + i)
        den = i64(i)
        a = num
        b = den
        while b != 0:
            t = a % b
            a = b
            b = t
        num = num / a
        den = den / a
        c = result
        e = den
        while e != 0:
            t = c % e
            c = e
            e = t
        result = result / c
        den = den / c
        if result > 9223372036854775807 / num:
            return -1
        result = result * num
        if den != 1:
            return -1
    return result

fn perm(n: i32, k: i32) -> i64:
    if n < 0 || k < 0 || k > n:
        return 0
    result = i64(1)
    for i in 0..k:
        num = i64(n - i)
        if result > 9223372036854775807 / num:
            return -1
        result = result * num
    return result

fn fib(n: i32) -> i64:
    if n < 0 || n > 91:
        return -1
    a = i64(0)
    b = i64(1)
    for i in 0..n:
        t = a + b
        a = b
        b = t
    return a

fn clamp(x: i32, lo: i32, hi: i32) -> i32:
    if lo > hi:
        t = lo
        lo = hi
        hi = t
    if x < lo:
        return lo
    if x > hi:
        return hi
    return x

fn sign(x: i32) -> i32:
    if x < 0:
        return -1
    if x > 0:
        return 1
    return 0

fn is_prime(n: i32) -> bool:
    if n < 2:
        return false
    if n % 2 == 0:
        return n == 2
    d = 3
    while d <= n / d:
        if n % d == 0:
            return false
        d += 2
    return true

fn sum_digits(n: i32) -> i32:
    x = i64(n)
    if x < 0:
        x = -x
    out = 0
    while x > 0:
        out += i32(x % 10)
        x = x / 10
    return out

fn digital_root(n: i32) -> i32:
    x = i64(n)
    if x < 0:
        x = -x
    if x == 0:
        return 0
    r = 0
    while x > 0:
        r += i32(x % 10)
        x = x / 10
    while r >= 10:
        r = sum_digits(r)
    return r

fn hypot(a: f64, b: f64) -> f64:
    return sqrt(a * a + b * b)

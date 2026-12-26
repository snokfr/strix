// gmpy2 - 64-bit integer math (gcd, primes, roots, inverses)
// Ported subset of the gmpy2 package.

fn gcd64(a: i64, b: i64) -> i64:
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

fn lcm64(a: i64, b: i64) -> i64:
    if a == 0 || b == 0:
        return 0
    g = gcd64(a, b)
    r = a / g * b
    if r < 0:
        r = -r
    return r

fn powmod(base: i64, exponent: i64, mod: i64) -> i64:
    if mod <= 0 || exponent < 0:
        return 0
    if mod == 1:
        return 0
    r = i64(1) % mod
    b = base % mod
    if b < 0:
        b += mod
    e = exponent
    while e > 0:
        if e % 2 == 1:
            r = (r * b) % mod
        b = (b * b) % mod
        e = e / 2
    return r

fn is_prime64(n: i64) -> bool:
    if n < 2:
        return false
    if n == 2 || n == 3:
        return true
    if n % 2 == 0:
        return false
    i = i64(3)
    while i <= n / i:
        if n % i == 0:
            return false
        i += 2
    return true

fn isqrt64(n: i64) -> i64:
    if n <= 0:
        return 0
    r = i64(0)
    while (r + 1) <= n / (r + 1):
        r += 1
    return r

fn modinv(a: i64, m: i64) -> i64:
    if m <= 0:
        return -1
    old_r = a % m
    if old_r < 0:
        old_r += m
    r = m
    old_s = i64(1)
    s = i64(0)
    while r != 0:
        q = old_r / r
        t = old_r - q * r
        old_r = r
        r = t
        t2 = old_s - q * s
        old_s = s
        s = t2
    if old_r != 1:
        return -1
    if old_s < 0:
        old_s += m
    return old_s

fn is_even(n: i64) -> bool:
    return n % 2 == 0

fn is_odd(n: i64) -> bool:
    return n % 2 != 0

fn divisible(a: i64, b: i64) -> bool:
    if b == 0:
        return false
    return a % b == 0

fn next_prime(n: i64) -> i64:
    if n > 1000000000000:
        return 0
    c = n + 1
    if c < 2:
        c = 2
    if c == 2:
        return 2
    if c % 2 == 0:
        c += 1
    while c <= 1000000000000:
        if is_prime64(c):
            return c
        c += 2
    return 0

fn factorial64(n: i32) -> i64:
    if n < 0 || n > 20:
        return 0
    r: i64 = 1
    i = 2
    while i <= n:
        r = r * i64(i)
        i += 1
    return r

fn binomial64(n: i32, k: i32) -> i64:
    if n < 0 || k < 0 || k > n || n > 62:
        return 0
    kk = k
    if kk > n - kk:
        kk = n - kk
    r: i64 = 1
    i = 1
    while i <= kk:
        num = i64(n - kk + i)
        den = i64(i)
        g = gcd64(num, den)
        num = num / g
        den = den / g
        g2 = gcd64(r, den)
        r = r / g2
        den = den / g2
        r = r * num / den
        i += 1
    return r

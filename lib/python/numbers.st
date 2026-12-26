// numbers - whole-number tests and digit helpers
// Ported subset of Python's numbers library.

fn is_even(n: i64) -> bool:
    return n % 2 == 0

fn is_odd(n: i64) -> bool:
    return !is_even(n)

fn sign(n: i32) -> i32:
    if n < 0:
        return -1
    if n > 0:
        return 1
    return 0

fn digit_sum(n: i64) -> i32:
    x = n
    if x < 0:
        x = -x
    total = 0
    if x == 0:
        return 0
    while x > 0:
        total += i32(x % 10)
        x = x / 10
    return total

fn reverse_digits(n: i64) -> i64:
    x = n
    neg = false
    if x < 0:
        neg = true
        x = -x
    r = i64(0)
    while x > 0:
        r = r * 10 + x % 10
        x = x / 10
    if neg:
        r = -r
    return r

fn is_prime(n: i64) -> bool:
    if n < 2:
        return false
    if n == 2 || n == 3:
        return true
    if n % 2 == 0:
        return false
    i = i64(5)
    while i <= n / i:
        if n % i == 0 || n % (i + 2) == 0:
            return false
        i += 6
    return true

fn is_perfect_square(n: i64) -> bool:
    if n < 0:
        return false
    if n == 0:
        return true
    r = i64(sqrt(f64(n)))
    while r > 0 && r > n / r:
        r -= 1
    while r < 3037000499 && (r + 1) <= n / (r + 1):
        r += 1
    return r * r == n

fn factorial_value(n: i32) -> i64:
    if n < 0 || n > 20:
        return 0
    out = i64(1)
    i = 2
    while i <= n:
        out = out * i64(i)
        i += 1
    return out

fn fibonacci_value(n: i32) -> i64:
    if n < 0:
        return 0
    a = i64(0)
    b = i64(1)
    i = 0
    while i < n:
        t = a + b
        a = b
        b = t
        i += 1
    return a

fn number_gcd(a: i64, b: i64) -> i64:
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

fn number_lcm(a: i64, b: i64) -> i64:
    if a == 0 || b == 0:
        return 0
    g = number_gcd(a, b)
    x = a / g
    if x < 0:
        x = -x
    y = b
    if y < 0:
        y = -y
    return x * y

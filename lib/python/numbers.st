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

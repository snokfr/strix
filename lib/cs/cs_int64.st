// cs_int64 - big whole number helpers
// Ported subset of .NET System.Int64 helpers.

fn sum_digits64(n: i64) -> i32:
    v = n
    if v < 0:
        v = -v
    total = 0
    while v > 0:
        total += i32(v % 10)
        v = v / 10
    return total

fn reverse64(n: i64) -> i64:
    neg = n < 0
    v = n
    if neg:
        v = -v
    acc: i64 = 0
    while v > 0:
        acc = acc * 10 + v % 10
        v = v / 10
    if neg:
        return -acc
    return acc

fn is_palindrome_number(n: i64) -> bool:
    if n < 0:
        return false
    return reverse64(n) == n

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

fn pow10(exp: i32) -> i64:
    if exp < 0:
        return 0
    r: i64 = 1
    i = 0
    while i < exp:
        r = r * 10
        i += 1
    return r

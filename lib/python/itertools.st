// itertools - counting and range products
// Ported subset of Python's itertools library.

fn factorial(n: i32) -> i64:
    if n < 0:
        return 0
    r = i64(1)
    for i in 2..=n:
        r = r * i64(i)
    return r

fn npr(n: i32, r: i32) -> i64:
    if r < 0 || r > n:
        return 0
    p = i64(1)
    for i in 0..r:
        p = p * i64(n - i)
    return p

fn ncr(n: i32, r: i32) -> i64:
    if r < 0 || r > n:
        return 0
    k = r
    if n - k < k:
        k = n - k
    res = i64(1)
    for i in 1..=k:
        res = res * i64(n - k + i) / i64(i)
    return res

fn sum_range(start: i32, end: i32) -> i64:
    total = i64(0)
    if end < start:
        return total
    for i in start..=end:
        total += i64(i)
    return total

fn product_range(start: i32, end: i32) -> i64:
    if end < start:
        return 1
    res = i64(1)
    for i in start..=end:
        res = res * i64(i)
    return res

fn count_pairs(n: i32) -> i64:
    if n < 2:
        return 0
    return i64(n) * i64(n - 1) / 2

fn double_factorial(n: i32) -> i64:
    if n < 0:
        return 0
    r = i64(1)
    i = n
    while i > 1:
        r = r * i64(i)
        i -= 2
    return r

fn power_sum(n: i32, p: i32) -> i64:
    if n <= 0 || p < 0:
        return 0
    total = i64(0)
    for i in 1..=n:
        term = i64(1)
        for j in 0..p:
            term = term * i64(i)
        total += term
    return total

fn alternating_sum(n: i32) -> i32:
    total = 0
    for i in 1..=n:
        if i % 2 == 1:
            total += i
        else:
            total -= i
    return total

fn fibonacci(n: i32) -> i64:
    if n <= 0:
        return 0
    a = i64(0)
    b = i64(1)
    for i in 0..n:
        t = a + b
        a = b
        b = t
    return a

fn gcd_range(a: i32, b: i32) -> i32:
    x = a
    if x < 0:
        x = -x
    y = b
    if y < 0:
        y = -y
    while y != 0:
        t = x % y
        x = y
        y = t
    return x

fn lcm_range(a: i32, b: i32) -> i64:
    if a <= 0 || b <= 0:
        return 0
    g = gcd_range(a, b)
    if g == 0:
        return 0
    return (i64(a) / i64(g)) * i64(b)

fn collatz_steps(n: i32) -> i32:
    if n <= 0:
        return 0
    steps = 0
    v = i64(n)
    while v != 1:
        if v % 2 == 0:
            v = v / 2
        else:
            v = 3 * v + 1
        steps += 1
    return steps

fn is_prime(n: i32) -> bool:
    if n < 2:
        return false
    if n % 2 == 0:
        return n == 2
    d = 3
    while i64(d) * i64(d) <= i64(n):
        if n % d == 0:
            return false
        d += 2
    return true

fn sum_digits(n: i32) -> i32:
    v = i64(n)
    if v < 0:
        v = -v
    total = 0
    while v > 0:
        total += i32(v % 10)
        v = v / 10
    return total

fn reverse_int(n: i32) -> i32:
    v = i64(n)
    sign = 1
    if v < 0:
        sign = -1
        v = -v
    rev = i64(0)
    while v > 0:
        rev = rev * 10 + v % 10
        v = v / 10
    return i32(rev * i64(sign))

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

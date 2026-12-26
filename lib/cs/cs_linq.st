// cs_linq - scalar sequence aggregates
// Ported subset of .NET LINQ aggregate operators.

fn sum_to(n: i32) -> i64:
    if n <= 0:
        return 0
    total: i64 = 0
    for i in 1..=n:
        total = total + i64(i)
    return total

fn sum_of_squares(n: i32) -> i64:
    if n <= 0:
        return 0
    total: i64 = 0
    for i in 1..=n:
        total = total + i64(i) * i64(i)
    return total

fn count_divisible(limit: i32, d: i32) -> i32:
    if d <= 0 || limit < 0:
        return 0
    count = 0
    for i in 1..=limit:
        if i % d == 0:
            count += 1
    return count

fn count_between(a: i32, b: i32) -> i32:
    if b < a:
        return 0
    return b - a + 1

fn first_divisible(limit: i32, d: i32) -> i32:
    if d <= 0 || limit < d:
        return -1
    for i in d..=limit:
        if i % d == 0:
            return i
    return -1

fn average_even(limit: i32) -> f64:
    sum = 0
    count = 0
    for i in 2..=limit step 2:
        sum += i
        count += 1
    if count == 0:
        return 0.0
    return f64(sum) / f64(count)

fn count_odd(limit: i32) -> i32:
    if limit <= 0:
        return 0
    return limit / 2 + limit % 2

fn sum_even(limit: i32) -> i64:
    if limit < 2:
        return 0
    total = i64(0)
    i = 2
    while i <= limit:
        total += i64(i)
        i += 2
    return total

fn product_to(n: i32) -> i64:
    if n <= 1:
        return 1
    res = i64(1)
    for i in 2..=n:
        res = res * i64(i)
    return res

fn last_divisible(limit: i32, d: i32) -> i32:
    if d <= 0 || limit <= 0 || limit < d:
        return -1
    return (limit / d) * d

fn sum_multiples(limit: i32, d: i32) -> i64:
    if limit <= 0 || d <= 0:
        return 0
    total = i64(0)
    i = d
    while i <= limit:
        total += i64(i)
        i += d
    return total

fn count_multiples_range(lo: i32, hi: i32, d: i32) -> i32:
    if d <= 0 || hi < lo:
        return 0
    dd = i64(d)
    a = i64(lo)
    b = i64(hi)
    first = a / dd
    if a % dd != 0 && a > 0:
        first = first + 1
    last = b / dd
    if b % dd != 0 && b < 0:
        last = last - 1
    n = last - first + 1
    if n <= 0:
        return 0
    if n > 2147483647:
        return -1
    return i32(n)

fn count_squares_leq(limit: i32) -> i32:
    if limit < 0:
        return 0
    count = 0
    i = 1
    while i <= limit / i:
        count += 1
        i += 1
    return count

fn alternating_sum(n: i32) -> i32:
    total = 0
    for i in 1..=n:
        if i % 2 == 1:
            total += i
        else:
            total -= i
    return total

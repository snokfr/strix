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

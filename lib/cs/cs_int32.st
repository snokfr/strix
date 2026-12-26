// cs_int32 - whole number digit helpers
// Ported subset of .NET System.Int32 helpers.

fn magnitude_i32(n: i32) -> i64:
    v: i64 = i64(n)
    if v < 0:
        return -v
    return v

fn is_even(n: i32) -> bool:
    return n % 2 == 0

fn is_odd(n: i32) -> bool:
    return n % 2 != 0

fn digit_sum(n: i32) -> i32:
    v = magnitude_i32(n)
    total = 0
    while v > 0:
        total += i32(v % 10)
        v = v / 10
    return total

fn digit_count(n: i32) -> i32:
    v = magnitude_i32(n)
    if v == 0:
        return 1
    count = 0
    while v > 0:
        count += 1
        v = v / 10
    return count

fn reverse_digits(n: i32) -> i32:
    neg = n < 0
    v = magnitude_i32(n)
    acc: i64 = 0
    while v > 0:
        acc = acc * 10 + v % 10
        v = v / 10
    if neg:
        acc = -acc
    return i32(acc)

fn is_palindrome_i32(n: i32) -> bool:
    if n < 0:
        return false
    return reverse_digits(n) == n

fn sum_even_digits(n: i32) -> i32:
    v = magnitude_i32(n)
    total = 0
    while v > 0:
        d = i32(v % 10)
        if d % 2 == 0:
            total += d
        v = v / 10
    return total

fn count_zeros(n: i32) -> i32:
    v = magnitude_i32(n)
    if v == 0:
        return 1
    count = 0
    while v > 0:
        if v % 10 == 0:
            count += 1
        v = v / 10
    return count

fn last_digit(n: i32) -> i32:
    return i32(magnitude_i32(n) % 10)

fn append_digit(n: i32, d: i32) -> i32:
    if d < 0 || d > 9:
        return n
    if n < 0:
        return n * 10 - d
    return n * 10 + d

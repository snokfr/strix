// cpp_utility - pair and range helpers
// Ported subset of C++ <utility>.

fn pair_sum(a: i32, b: i32) -> i32:
    return a + b

fn pair_gap(a: i32, b: i32) -> i32:
    d = a - b
    if d < 0:
        return -d
    return d

fn pair_max(a: i32, b: i32) -> i32:
    if a > b:
        return a
    return b

fn pair_min(a: i32, b: i32) -> i32:
    if a < b:
        return a
    return b

fn in_range(x: i32, lo: i32, hi: i32) -> bool:
    return x >= lo && x <= hi

fn clamp(x: i32, lo: i32, hi: i32) -> i32:
    if lo > hi:
        return x
    if x < lo:
        return lo
    if x > hi:
        return hi
    return x

fn clamp64(x: i64, lo: i64, hi: i64) -> i64:
    if lo > hi:
        return x
    if x < lo:
        return lo
    if x > hi:
        return hi
    return x

fn midpoint(a: i32, b: i32) -> f64:
    return (f64(a) + f64(b)) / 2.0

fn is_even(n: i32) -> bool:
    return n % 2 == 0

fn is_odd(n: i32) -> bool:
    return n % 2 != 0

fn sign_i32(n: i32) -> i32:
    if n > 0:
        return 1
    if n < 0:
        return -1
    return 0

fn abs_diff_i64(a: i64, b: i64) -> i64:
    d = a - b
    if d < 0:
        return -d
    return d

fn between_open(x: i32, lo: i32, hi: i32) -> bool:
    return x > lo && x < hi

fn percent_between(value: i32, lo: i32, hi: i32) -> f64:
    if hi <= lo:
        return 0.0
    v = value
    if v < lo:
        v = lo
    if v > hi:
        v = hi
    return f64(v - lo) / f64(hi - lo)

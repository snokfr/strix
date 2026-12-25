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

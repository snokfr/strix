// cpp_concepts - predicate checks for values
// Ported subset of C++ <concepts>.

fn same_sign(a: i32, b: i32) -> bool:
    if a == 0 || b == 0:
        return false
    return (a > 0 && b > 0) || (a < 0 && b < 0)

fn strictly_increasing3(a: i32, b: i32, c: i32) -> bool:
    return a < b && b < c

fn strictly_decreasing3(a: i32, b: i32, c: i32) -> bool:
    return a > b && b > c

fn is_between(x: i32, lo: i32, hi: i32) -> bool:
    return x >= lo && x <= hi

fn all_positive3(a: i32, b: i32, c: i32) -> bool:
    return a > 0 && b > 0 && c > 0

fn any_zero3(a: i32, b: i32, c: i32) -> bool:
    return a == 0 || b == 0 || c == 0

fn all_distinct3(a: i32, b: i32, c: i32) -> bool:
    return a != b && a != c && b != c

fn any_negative3(a: i32, b: i32, c: i32) -> bool:
    return a < 0 || b < 0 || c < 0

fn all_non_negative3(a: i32, b: i32, c: i32) -> bool:
    return a >= 0 && b >= 0 && c >= 0

fn is_outside(x: i32, lo: i32, hi: i32) -> bool:
    return x < lo || x > hi

fn sign_of(x: i32) -> i32:
    if x < 0:
        return -1
    if x > 0:
        return 1
    return 0

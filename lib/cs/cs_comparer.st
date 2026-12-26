// cs_comparer - three-way comparisons
// Ported subset of .NET System.Collections.Generic.Comparer.

fn compare_ints(a: i32, b: i32) -> i32:
    if a < b:
        return -1
    if a > b:
        return 1
    return 0

fn compare_strings(a: str, b: str) -> i32:
    if a < b:
        return -1
    if a > b:
        return 1
    return 0

fn compare_lengths(a: str, b: str) -> i32:
    la = len(a)
    lb = len(b)
    if la < lb:
        return -1
    if la > lb:
        return 1
    return 0

fn compare_bools(a: bool, b: bool) -> i32:
    if a == b:
        return 0
    if a:
        return 1
    return -1

fn compare_ignore_case(a: str, b: str) -> i32:
    return compare_strings(lower(a), lower(b))

fn is_equal_ignore_case(a: str, b: str) -> bool:
    return lower(a) == lower(b)

fn compare_decimals(a: f64, b: f64) -> i32:
    if a < b:
        return -1
    if a > b:
        return 1
    return 0

fn compare_ints_desc(a: i32, b: i32) -> i32:
    return compare_ints(b, a)

fn compare_strings_desc(a: str, b: str) -> i32:
    return compare_strings(b, a)

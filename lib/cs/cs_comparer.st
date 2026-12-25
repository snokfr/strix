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

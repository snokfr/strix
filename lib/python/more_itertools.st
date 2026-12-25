// more_itertools - counting helpers (more-itertools-inspired subset)
// Ported subset of more-itertools.

fn triangular(n: i32) -> i32:
    if n <= 0:
        return 0
    return n * (n + 1) / 2

fn window_count(n: i32, k: i32) -> i32:
    if k <= 0 || n < k:
        return 0
    return n - k + 1

fn chunk_count(n: i32, size: i32) -> i32:
    if n <= 0 || size <= 0:
        return 0
    return (n + size - 1) / size

fn combinations_count(n: i32, k: i32) -> i64:
    if k < 0 || n < 0 || k > n:
        return 0
    kk = k
    if kk > n - kk:
        kk = n - kk
    res: i64 = 1
    i = 1
    while i <= kk:
        res = res * i64(n - kk + i) / i64(i)
        i += 1
    return res

fn permutations_count(n: i32, k: i32) -> i64:
    if k < 0 || n < 0 || k > n:
        return 0
    res: i64 = 1
    i = 0
    while i < k:
        res = res * i64(n - i)
        i += 1
    return res

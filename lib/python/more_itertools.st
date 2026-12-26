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

fn factorial_count(n: i32) -> i64:
    if n < 0 || n > 20:
        return 0
    res: i64 = 1
    i = 2
    while i <= n:
        res = res * i64(i)
        i += 1
    return res

fn derangements(n: i32) -> i64:
    if n < 0 || n > 20:
        return 0
    if n == 0:
        return 1
    if n == 1:
        return 0
    a: i64 = 1
    b: i64 = 0
    i = 2
    while i <= n:
        c = i64(i - 1) * (a + b)
        a = b
        b = c
        i += 1
    return b

fn chunk_start(index: i32, size: i32) -> i32:
    if index < 0 || size <= 0:
        return 0
    return (index / size) * size

fn chunk_index_of(item: i32, size: i32) -> i32:
    if item < 0 || size <= 0:
        return -1
    return item / size

fn window_start_max(n: i32, k: i32) -> i32:
    if k <= 0 || n < k:
        return -1
    return n - k

fn sum_squares(n: i32) -> i64:
    if n <= 0:
        return 0
    total: i64 = 0
    i = 1
    while i <= n:
        total = total + i64(i) * i64(i)
        i += 1
    return total

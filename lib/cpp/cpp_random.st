// cpp_random - repeatable pseudo-random numbers from a seed
// Ported subset of C++ <random>.

fn lcg_next(seed: i32) -> i32:
    s = seed
    if s <= 0:
        s = 1
    v = (i64(s) * 48271) % 2147483647
    if v < 1:
        v = 1
    return i32(v)

fn lcg_range(seed: i32, lo: i32, hi: i32) -> i32:
    if hi <= lo:
        return lo
    r = lcg_next(seed)
    span = i64(hi) - i64(lo) + 1
    return lo + i32(i64(r) % span)

fn dice_roll(seed: i32, sides: i32) -> i32:
    n = sides
    if n < 2:
        n = 2
    return lcg_range(seed, 1, n)

fn shuffle_index(seed: i32, n: i32) -> i32:
    if n <= 1:
        return 0
    return lcg_range(seed, 0, n - 1)

fn coin_flip(seed: i32) -> bool:
    return (lcg_next(seed) % 2) == 0

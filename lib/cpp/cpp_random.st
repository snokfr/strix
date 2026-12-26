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

fn lcg_float(seed: i32) -> f64:
    return f64(lcg_next(seed)) / 2147483647.0

fn uniform_range(seed: i32, lo: f64, hi: f64) -> f64:
    if hi <= lo:
        return lo
    return lo + (hi - lo) * lcg_float(seed)

fn lcg_sequence(seed: i32, count: i32) -> str:
    if count <= 0:
        return ""
    out = ""
    s = seed
    for i in 0..count:
        v = lcg_next(s)
        if i > 0:
            out = out + ","
        out = out + str(v)
        s = v
    return out

fn dice_total(seed: i32, dice: i32, sides: i32) -> i32:
    if dice <= 0:
        return 0
    total = 0
    s = seed
    for i in 0..dice:
        total += dice_roll(s, sides)
        s = lcg_next(s)
    return total

fn pick_index(seed: i32, count: i32) -> i32:
    if count <= 0:
        return -1
    return lcg_range(seed, 0, count - 1)

fn weighted_pick(seed: i32, weights: str) -> i32:
    n = split_count(weights, ",")
    total = 0
    for i in 0..n:
        w = parse_int(trim(split_get(weights, ",", i)))
        if w > 0:
            total += w
    if total <= 0:
        return -1
    r = lcg_range(seed, 0, total - 1)
    acc = 0
    for i in 0..n:
        w = parse_int(trim(split_get(weights, ",", i)))
        if w > 0:
            acc += w
            if r < acc:
                return i
    return -1

fn pick_bool(seed: i32, percent: i32) -> bool:
    p = percent
    if p <= 0:
        return false
    if p >= 100:
        return true
    return lcg_range(seed, 0, 99) < p

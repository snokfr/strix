// cs_random - seeded pseudo-random helpers
// Ported subset of .NET Random (stateless: pass the seed along).

fn next_seed(seed: i32) -> i32:
    v: i64 = i64(seed) * 1103515245 + 12345
    return i32(v & 2147483647)

fn next_unit(seed: i32) -> f64:
    s = next_seed(seed)
    return f64(s & 65535) / 65535.0

fn next_between(seed: i32, low: i32, high: i32) -> i32:
    if high <= low:
        return low
    s = next_seed(seed)
    span = high - low + 1
    return low + ((s >> 8) % span)

fn coin_flip(seed: i32) -> bool:
    s = next_seed(seed)
    return (s & 1) == 1

fn pick_digit(seed: i32) -> i32:
    s = next_seed(seed)
    return (s >> 16) % 10

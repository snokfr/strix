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

fn next_double(seed: i32, low: f64, high: f64) -> f64:
    lo = low
    hi = high
    if hi < lo:
        lo = high
        hi = low
    return lo + next_unit(seed) * (hi - lo)

fn next_sign(seed: i32) -> i32:
    s = next_seed(seed)
    if (s & 1) == 1:
        return 1
    return -1

fn next_percent(seed: i32) -> i32:
    s = next_seed(seed)
    return s % 101

fn next_letter(seed: i32) -> str:
    s = next_seed(seed)
    return char_at("abcdefghijklmnopqrstuvwxyz", s % 26)

fn next_hex_digit(seed: i32) -> str:
    s = next_seed(seed)
    return char_at("0123456789abcdef", s % 16)

fn next_dice(seed: i32, sides: i32) -> i32:
    if sides <= 0:
        return 0
    return next_between(seed, 1, sides)

fn shuffle_pair(seed: i32, a: i32, b: i32) -> str:
    if coin_flip(seed):
        return str(a) + "," + str(b)
    return str(b) + "," + str(a)

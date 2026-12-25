// random - deterministic pseudo-random numbers without hidden state
// Ported subset of Python's random library.

fn next_seed(seed: i32) -> i32:
    s = seed % 2147483647
    if s <= 0:
        s += 2147483646
    v = i64(s) * 16807
    v = v % 2147483647
    return i32(v)

fn next_unit(seed: i32) -> f64:
    return f64(next_seed(seed)) / 2147483647.0

fn randint(seed: i32, lo: i32, hi: i32) -> i32:
    if hi < lo:
        return lo
    span = i64(hi) - i64(lo) + 1
    v = i64(next_seed(seed))
    return i32(i64(lo) + v % span)

fn shuffle_index(seed: i32, n: i32) -> i32:
    if n <= 0:
        return 0
    return randint(seed, 0, n - 1)

fn seed_from_text(text: str) -> i32:
    h = i64(5381)
    for i in 0..len(text):
        h = (h * 31 + i64(ord(char_at(text, i)))) % 2147483647
    return i32(h)

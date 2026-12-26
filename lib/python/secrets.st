// secrets - deterministic pseudo-random tokens for tests and examples.
// Ported subset of Python's secrets module (seeded LCG, not for real security).

fn _next(state: i64) -> i64:
    return (state * 1103515245 + 12345) % 2147483648

fn _seed(seed: i64) -> i64:
    s = seed
    if s < 0:
        s = -s
    return s % 2147483647 + 1

fn token(seed: i64, n: i32) -> str:
    alpha = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    state = _seed(seed)
    count = i64(len(alpha))
    out = ""
    for i in 0..n:
        state = _next(state)
        out = out + char_at(alpha, i32(state % count))
    return out

fn token_hex(seed: i64, n: i32) -> str:
    alpha = "0123456789abcdef"
    state = _seed(seed)
    out = ""
    for i in 0..n:
        state = _next(state)
        out = out + char_at(alpha, i32(state % 16))
    return out

fn token_urlsafe(seed: i64, n: i32) -> str:
    alpha = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
    state = _seed(seed)
    count = i64(len(alpha))
    out = ""
    for i in 0..n:
        state = _next(state)
        out = out + char_at(alpha, i32(state % count))
    return out

fn randbelow(seed: i64, upper: i32) -> i32:
    if upper <= 0:
        return 0
    state = _seed(seed)
    state = _next(state)
    return i32(state % i64(upper))

fn compare_digest(a: str, b: str) -> bool:
    if len(a) != len(b):
        return false
    diff = 0
    for i in 0..len(a):
        diff = diff | (ord(char_at(a, i)) ^ ord(char_at(b, i)))
    return diff == 0

fn token_digits(seed: i64, n: i32) -> str:
    state = _seed(seed)
    out = ""
    for i in 0..n:
        state = _next(state)
        out = out + char_at("0123456789", i32(state % 10))
    return out

fn token_choices(seed: i64, n: i32, alphabet: str) -> str:
    if len(alphabet) == 0:
        return ""
    state = _seed(seed)
    count = i64(len(alphabet))
    out = ""
    for i in 0..n:
        state = _next(state)
        out = out + char_at(alphabet, i32(state % count))
    return out

fn randbelow_range(seed: i64, lo: i32, hi: i32) -> i32:
    if hi <= lo:
        return lo
    span = i64(hi) - i64(lo) + i64(1)
    state = _seed(seed)
    state = _next(state)
    return i32(i64(lo) + state % span)

fn randbool(seed: i64) -> bool:
    state = _seed(seed)
    state = _next(state)
    return state % 2 == 0

fn token_with_prefix(seed: i64, n: i32, prefix: str) -> str:
    return prefix + token(seed, n)

fn token_upper(seed: i64, n: i32) -> str:
    alpha = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    state = _seed(seed)
    count = i64(len(alpha))
    out = ""
    for i in 0..n:
        state = _next(state)
        out = out + char_at(alpha, i32(state % count))
    return out

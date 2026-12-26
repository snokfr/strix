// cs_collections - hash and key packing helpers
// Ported subset of .NET System.Collections.Generic hashing helpers.

fn pair_key(a: i32, b: i32) -> i64:
    return (i64(a) << 32) | (i64(b) & 4294967295)

fn pair_first(packed: i64) -> i32:
    return i32(packed >> 32)

fn pair_second(packed: i64) -> i32:
    return i32(packed & 4294967295)

fn combine_hash(h1: i32, h2: i32) -> i32:
    v: i64 = (i64(h1) * 397 + i64(h2)) & 4294967295
    return i32(v ^ (v >> 32))

fn next_capacity(count: i32) -> i32:
    cap = i64(4)
    limit = i64(2147483647)
    while cap < i64(count):
        cap = cap * 2
        if cap > limit:
            return -1
    return i32(cap)

fn hash_string(s: str) -> i32:
    h: i64 = i64(2166136261)
    for i in 0..len(s):
        h = h ^ i64(ord(char_at(s, i)))
        h = (h * i64(16777619)) & i64(4294967295)
    return i32(h ^ (h >> 32))

fn combine_hash3(a: i32, b: i32, c: i32) -> i32:
    return combine_hash(combine_hash(a, b), c)

fn bucket_index(hash_value: i32, capacity: i32) -> i32:
    if capacity <= 0:
        return 0
    r = hash_value % capacity
    if r < 0:
        r += capacity
    return r

fn load_factor_percent(count: i32, capacity: i32) -> f64:
    if capacity <= 0 || count < 0:
        return 0.0
    return f64(count) * 100.0 / f64(capacity)

fn is_overloaded(count: i32, capacity: i32, percent: i32) -> bool:
    if capacity <= 0:
        return false
    return i64(count) * i64(100) > i64(capacity) * i64(percent)

fn capacity_for_load(count: i32, load_percent: i32) -> i32:
    if count <= 0:
        return 4
    p = load_percent
    if p <= 0:
        p = 75
    if p > 100:
        p = 100
    cap = i64(4)
    limit = i64(2147483647)
    need = i64(count) * i64(100)
    while cap * i64(p) < need:
        cap = cap * 2
        if cap > limit:
            return -1
    return i32(cap)

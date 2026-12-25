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
    cap = 4
    while cap < count:
        cap = cap * 2
    return cap

// cpp_bitset - bit get, set, clear, toggle and count on 63-bit sets
// Ported subset of C++ <bitset>.

fn bit_get(bits: i64, i: i32) -> bool:
    if i < 0 || i > 62:
        return false
    return ((bits >> i64(i)) & i64(1)) != i64(0)

fn bit_set(bits: i64, i: i32) -> i64:
    if i < 0 || i > 62:
        return bits
    return bits | (i64(1) << i64(i))

fn bit_clear(bits: i64, i: i32) -> i64:
    if i < 0 || i > 62:
        return bits
    return bits & ~(i64(1) << i64(i))

fn bit_toggle(bits: i64, i: i32) -> i64:
    if i < 0 || i > 62:
        return bits
    return bits ^ (i64(1) << i64(i))

fn bit_count(bits: i64) -> i32:
    if bits < 0:
        return -1
    n = bits
    count = 0
    while n > 0:
        count += i32(n & i64(1))
        n = n >> i64(1)
    return count

fn bit_lowest(bits: i64) -> i32:
    if bits <= 0:
        return -1
    for i in 0..=62:
        if bit_get(bits, i):
            return i
    return -1

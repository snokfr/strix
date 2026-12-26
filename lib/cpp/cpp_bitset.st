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

fn bit_highest(bits: i64) -> i32:
    if bits <= 0:
        return -1
    i = 62
    while i >= 0:
        if bit_get(bits, i):
            return i
        i -= 1
    return -1

fn bit_any(bits: i64) -> bool:
    return bits > 0

fn bit_none(bits: i64) -> bool:
    return bits == 0

fn bit_range(bits: i64, lo: i32, hi: i32) -> i32:
    a = lo
    b = hi
    if a < 0:
        a = 0
    if b > 62:
        b = 62
    if a > b || bits <= 0:
        return 0
    count = 0
    for i in a..=b:
        if bit_get(bits, i):
            count += 1
    return count

fn bit_mask(n: i32) -> i64:
    if n <= 0:
        return i64(0)
    if n >= 63:
        return (i64(1) << i64(62)) - i64(1) + (i64(1) << i64(62))
    return (i64(1) << i64(n)) - i64(1)

fn bit_to_text(bits: i64, width: i32) -> str:
    w = width
    if w < 0:
        w = 0
    if w > 63:
        w = 63
    out = ""
    i = w - 1
    while i >= 0:
        if bit_get(bits, i):
            out = out + "1"
        else:
            out = out + "0"
        i -= 1
    return out

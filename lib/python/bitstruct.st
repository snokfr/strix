// bitstruct - bit packing, unpacking, and signed field helpers
// Ported subset of Python's bitstruct library.

fn mask(width: i32) -> i64:
    if width <= 0:
        return 0
    if width >= 63:
        return i64(9223372036854775807)
    return (i64(1) << i64(width)) - 1

fn get_bits(value: i64, offset: i32, width: i32) -> i64:
    if width <= 0 || offset < 0 || offset > 62:
        return 0
    if offset + width > 63:
        width = 63 - offset
    return (value >> i64(offset)) & mask(width)

fn set_bits(value: i64, offset: i32, width: i32, field: i64) -> i64:
    if width <= 0 || offset < 0 || offset > 62:
        return value
    if offset + width > 63:
        width = 63 - offset
    m = mask(width) << i64(offset)
    return (value & ~m) | ((field & mask(width)) << i64(offset))

fn pack_fields(high: i64, high_width: i32, low: i64, low_width: i32) -> i64:
    if high_width < 0:
        high_width = 0
    if low_width < 0:
        low_width = 0
    top = (high & mask(high_width)) << i64(low_width)
    return top | (low & mask(low_width))

fn sign_extend(value: i64, width: i32) -> i64:
    if width <= 0:
        return 0
    if width >= 63:
        return value
    v = value & mask(width)
    if v >= (i64(1) << i64(width - 1)):
        v = v - (i64(1) << i64(width))
    return v

fn bit_count(value: i64) -> i32:
    n = value
    count = 0
    while n > 0:
        if n % 2 == 1:
            count += 1
        n = n / 2
    return count

fn lowest_set_bit(value: i64) -> i32:
    n = value
    if n <= 0:
        return -1
    pos = 0
    while n > 0:
        if n % 2 == 1:
            return pos
        n = n / 2
        pos += 1
    return -1

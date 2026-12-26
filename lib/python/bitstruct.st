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

// rotate_left rotates the low `width` bits (1..63) left by `shift`.
fn rotate_left(value: i64, width: i32, shift: i32) -> i64:
    if width <= 0 || width > 63:
        return 0
    w = width
    s = shift % w
    if s < 0:
        s += w
    v = value & mask(w)
    if s == 0:
        return v
    return ((v << i64(s)) | (v >> i64(w - s))) & mask(w)

// rotate_right rotates the low `width` bits (1..63) right by `shift`.
fn rotate_right(value: i64, width: i32, shift: i32) -> i64:
    if width <= 0 || width > 63:
        return 0
    w = width
    s = shift % w
    if s < 0:
        s += w
    v = value & mask(w)
    if s == 0:
        return v
    return ((v >> i64(s)) | (v << i64(w - s))) & mask(w)

// reverse_bits reverses the order of the low `width` bits.
fn reverse_bits(value: i64, width: i32) -> i64:
    if width <= 0 || width > 63:
        return 0
    out = i64(0)
    for i in 0..width:
        if get_bits(value, i, 1) == 1:
            out = out | (i64(1) << i64(width - 1 - i))
    return out

// parity gives 1 when the low 63 bits have an odd number of set bits, else 0.
fn parity(value: i64) -> i32:
    return bit_count(value & mask(63)) % 2

// count_leading_zeros counts zero bits from the top of a `width`-bit field.
fn count_leading_zeros(value: i64, width: i32) -> i32:
    if width <= 0:
        return 0
    w = width
    if w > 63:
        w = 63
    v = value & mask(w)
    for i in 0..w:
        if get_bits(v, w - 1 - i, 1) == 1:
            return i
    return w

// count_trailing_zeros counts zero bits from the bottom of a `width`-bit field.
fn count_trailing_zeros(value: i64, width: i32) -> i32:
    if width <= 0:
        return 0
    w = width
    if w > 63:
        w = 63
    v = value & mask(w)
    for i in 0..w:
        if get_bits(v, i, 1) == 1:
            return i
    return w

// highest_set_bit gives the index of the top set bit, or -1 for zero.
fn highest_set_bit(value: i64) -> i32:
    v = value & mask(63)
    if v == 0:
        return -1
    i = 62
    while i >= 0:
        if get_bits(v, i, 1) == 1:
            return i
        i -= 1
    return -1

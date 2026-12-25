// construct - integer byte packing and unpacking helpers
// Ported subset of Python's construct library.

fn u16_be(hi: i32, lo: i32) -> i64:
    return (i64(hi & 255) << i64(8)) | i64(lo & 255)

fn u16_le(lo: i32, hi: i32) -> i64:
    return i64(lo & 255) | (i64(hi & 255) << i64(8))

fn u32_be(b3: i32, b2: i32, b1: i32, b0: i32) -> i64:
    a = i64(b3 & 255) << i64(24)
    b = i64(b2 & 255) << i64(16)
    c = i64(b1 & 255) << i64(8)
    d = i64(b0 & 255)
    return a | b | c | d

fn u32_le(b0: i32, b1: i32, b2: i32, b3: i32) -> i64:
    a = i64(b0 & 255)
    b = i64(b1 & 255) << i64(8)
    c = i64(b2 & 255) << i64(16)
    d = i64(b3 & 255) << i64(24)
    return a | b | c | d

fn bytes_needed(value: i64) -> i32:
    if value <= 0:
        return 1
    count = 0
    n = value
    while n > 0:
        count += 1
        n = n / i64(256)
    return count

fn byte_at(value: i64, index: i32) -> i32:
    if index < 0 || index > 7:
        return 0
    shift = i64(index * 8)
    return i32((value >> shift) & i64(255))

fn sign_extend_u8(value: i32) -> i32:
    v = value & 255
    if (v & 128) != 0:
        return v - 256
    return v

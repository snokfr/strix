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

fn u24_be(b2: i32, b1: i32, b0: i32) -> i64:
    return (i64(b2 & 255) << i64(16)) | (i64(b1 & 255) << i64(8)) | i64(b0 & 255)

fn u24_le(b0: i32, b1: i32, b2: i32) -> i64:
    return i64(b0 & 255) | (i64(b1 & 255) << i64(8)) | (i64(b2 & 255) << i64(16))

fn sign_extend_u16(value: i32) -> i32:
    v = value & 65535
    if (v & 32768) != 0:
        return v - 65536
    return v

fn swap_endian16(value: i32) -> i32:
    v = value & 65535
    return ((v & 255) << 8) | ((v >> 8) & 255)

fn swap_endian32(value: i64) -> i64:
    b0 = i64(byte_at(value, 0))
    b1 = i64(byte_at(value, 1))
    b2 = i64(byte_at(value, 2))
    b3 = i64(byte_at(value, 3))
    return (b0 << i64(24)) | (b1 << i64(16)) | (b2 << i64(8)) | b3

fn bits_set(value: i64) -> i32:
    n = value
    count = 0
    while n != 0:
        n = n & (n - i64(1))
        count += 1
    return count

fn align_up(value: i32, alignment: i32) -> i32:
    if alignment <= 0:
        return value
    rem = value % alignment
    if rem == 0:
        return value
    return value + alignment - rem

fn is_power_of_two(v: i64) -> bool:
    return v > 0 && (v & (v - i64(1))) == 0

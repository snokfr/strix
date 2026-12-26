// cs_bitconverter - bit packing helpers
// Ported subset of .NET BitConverter.

fn pack_bytes(b0: i32, b1: i32, b2: i32, b3: i32) -> i32:
    v: i64 = i64(b0 & 255)
    v = v | (i64(b1 & 255) << 8)
    v = v | (i64(b2 & 255) << 16)
    v = v | (i64(b3 & 255) << 24)
    return i32(v)

fn unpack_byte(value: i32, index: i32) -> i32:
    if index < 0 || index > 3:
        return 0
    v: i64 = i64(value) & 4294967295
    shift: i64 = i64(index) * 8
    return i32((v >> shift) & 255)

fn swap_endian32(value: i32) -> i32:
    return pack_bytes(unpack_byte(value, 3), unpack_byte(value, 2), unpack_byte(value, 1), unpack_byte(value, 0))

fn high_word(value: i64) -> i32:
    return i32(value >> 32)

fn low_word(value: i64) -> i32:
    return i32(value & 4294967295)

fn bit_at(value: i32, index: i32) -> i32:
    if index < 0 || index > 31:
        return -1
    v: i64 = i64(value) & 4294967295
    return i32((v >> i64(index)) & 1)

fn set_bit(value: i32, index: i32) -> i32:
    if index < 0 || index > 31:
        return value
    v: i64 = i64(value) & 4294967295
    v = v | (i64(1) << i64(index))
    return i32(v)

fn clear_bit(value: i32, index: i32) -> i32:
    if index < 0 || index > 31:
        return value
    v: i64 = i64(value) & 4294967295
    v = v & (4294967295 - (i64(1) << i64(index)))
    return i32(v)

fn toggle_bit(value: i32, index: i32) -> i32:
    if index < 0 || index > 31:
        return value
    v: i64 = i64(value) & 4294967295
    v = v ^ (i64(1) << i64(index))
    return i32(v)

fn popcount(value: i32) -> i32:
    v: i64 = i64(value) & 4294967295
    n = 0
    while v > 0:
        n += i32(v & 1)
        v = v >> 1
    return n

fn parity(value: i32) -> i32:
    return popcount(value) % 2

fn byte_at(value: i64, index: i32) -> i32:
    if index < 0 || index > 7:
        return 0
    return i32((value >> (i64(index) * 8)) & 255)

fn sign_extend16(value: i32) -> i32:
    b = value & 65535
    if b >= 32768:
        return b - 65536
    return b

fn sign_extend_byte(value: i32) -> i32:
    b = value & 255
    if b >= 128:
        return b - 256
    return b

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

fn sign_extend_byte(value: i32) -> i32:
    b = value & 255
    if b >= 128:
        return b - 256
    return b

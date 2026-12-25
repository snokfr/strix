// hashlib - checksum digests (non-cryptographic subset).
// Ported subset of Python's hashlib module: CRC-32, Adler-32, FNV-1a, djb2, sdbm.

fn _hex32(v: i64, digits: i32) -> str:
    hex = "0123456789abcdef"
    out = ""
    x = v & 4294967295
    for i in 0..digits:
        out = char_at(hex, i32(x & 15)) + out
        x = x >> 4
    return out

fn crc32_hex(s: str) -> str:
    crc = 4294967295
    for i in 0..len(s):
        crc = crc ^ i64(ord(char_at(s, i)))
        for k in 0..8:
            if (crc & 1) == 1:
                crc = (crc >> 1) ^ 3988292384
            else:
                crc = crc >> 1
    return _hex32(crc ^ 4294967295, 8)

fn adler32(s: str) -> i64:
    a = 1
    b = 0
    for i in 0..len(s):
        a = (a + ord(char_at(s, i))) % 65521
        b = (b + a) % 65521
    return i64(b) * 65536 + i64(a)

fn adler32_hex(s: str) -> str:
    return _hex32(adler32(s), 8)

fn fnv1a32(s: str) -> i64:
    h = 2166136261
    for i in 0..len(s):
        h = h ^ i64(ord(char_at(s, i)))
        h = (h * 16777619) & 4294967295
    return h

fn djb2(s: str) -> i64:
    h = i64(5381)
    for i in 0..len(s):
        h = (h * 33 + i64(ord(char_at(s, i)))) & 4294967295
    return h

fn sdbm(s: str) -> i64:
    h = i64(0)
    for i in 0..len(s):
        h = (i64(ord(char_at(s, i))) + (h << 6) + (h << 16) - h) & 4294967295
    return h

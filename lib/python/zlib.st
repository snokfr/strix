// zlib - CRC32, Adler32, and Fletcher16 checksum helpers
// Ported subset of Python's zlib library (checksum functions only, no deflate).

fn to_hex(value: i64, digits: i32) -> str:
    if digits <= 0:
        return ""
    hexes = "0123456789abcdef"
    out = ""
    v = value
    if v < 0:
        v = -v
    for i in 0..digits:
        d = i32(v % i64(16))
        out = char_at(hexes, d) + out
        v = v / i64(16)
    return out

fn crc32(s: str) -> i64:
    crc = i64(4294967295)
    poly = i64(3988292384)
    for i in 0..len(s):
        crc = crc ^ i64(ord(char_at(s, i)))
        for bit in 0..8:
            if crc % i64(2) == i64(1):
                crc = (crc / i64(2)) ^ poly
            else:
                crc = crc / i64(2)
    return crc ^ i64(4294967295)

fn crc32_hex(s: str) -> str:
    return to_hex(crc32(s), 8)

fn adler32(s: str) -> i64:
    mod = i64(65521)
    a = i64(1)
    b = i64(0)
    for i in 0..len(s):
        a = (a + i64(ord(char_at(s, i)))) % mod
        b = (b + a) % mod
    return b * i64(65536) + a

fn adler32_hex(s: str) -> str:
    return to_hex(adler32(s), 8)

fn fletcher16(s: str) -> i32:
    sum1 = 0
    sum2 = 0
    for i in 0..len(s):
        sum1 = (sum1 + ord(char_at(s, i))) % 255
        sum2 = (sum2 + sum1) % 255
    return sum2 * 256 + sum1

fn verify_crc(s: str, expected: i64) -> bool:
    return crc32(s) == expected

fn fnv1a32(s: str) -> i64:
    h = i64(2166136261)
    for i in 0..len(s):
        h = h ^ i64(ord(char_at(s, i)))
        h = (h * 16777619) & 4294967295
    return h

fn fnv1a32_hex(s: str) -> str:
    return to_hex(fnv1a32(s), 8)

fn djb2(s: str) -> i64:
    h = i64(5381)
    for i in 0..len(s):
        h = ((h * 33) + i64(ord(char_at(s, i)))) & 4294967295
    return h

fn djb2_hex(s: str) -> str:
    return to_hex(djb2(s), 8)

fn checksum_xor(s: str) -> i32:
    x = 0
    for i in 0..len(s):
        x = x ^ ord(char_at(s, i))
    return x & 255

fn verify_adler(s: str, expected: i64) -> bool:
    return adler32(s) == expected

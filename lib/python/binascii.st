// binascii - hex conversions and the CRC-CCITT checksum.
// Ported subset of Python's binascii module.

fn _hexval(c: str) -> i32:
    o = ord(c)
    if o >= 48 && o <= 57:
        return o - 48
    if o >= 97 && o <= 102:
        return o - 87
    if o >= 65 && o <= 70:
        return o - 55
    return -1

fn hexlify(s: str) -> str:
    hex = "0123456789abcdef"
    out = ""
    for i in 0..len(s):
        b = ord(char_at(s, i))
        out = out + char_at(hex, b >> 4) + char_at(hex, b & 15)
    return out

fn unhexlify(text: str) -> str:
    if len(text) % 2 != 0:
        return ""
    out = ""
    i = 0
    while i < len(text):
        hi = _hexval(char_at(text, i))
        lo = _hexval(char_at(text, i + 1))
        if hi < 0 || lo < 0:
            return ""
        out = out + chr(hi * 16 + lo)
        i += 2
    return out

fn to_hex(n: i32, width: i32) -> str:
    hex = "0123456789abcdef"
    out = ""
    if n == 0:
        out = "0"
    else:
        v = n
        while v > 0:
            out = char_at(hex, v % 16) + out
            v = v / 16
    while len(out) < width:
        out = "0" + out
    return out

fn from_hex(text: str) -> i32:
    t = trim(text)
    if starts_with(t, "0x") || starts_with(t, "0X"):
        t = substr(t, 2, len(t) - 2)
    if len(t) == 0:
        return -1
    v = 0
    for i in 0..len(t):
        d = _hexval(char_at(t, i))
        if d < 0:
            return -1
        v = v * 16 + d
    return v

fn crc_hqx(s: str, init: i32) -> i32:
    crc = init & 65535
    for i in 0..len(s):
        crc = crc ^ (ord(char_at(s, i)) << 8)
        for k in 0..8:
            if (crc & 32768) != 0:
                crc = ((crc << 1) ^ 4129) & 65535
            else:
                crc = (crc << 1) & 65535
    return crc

fn hex_to_int64(text: str) -> i64:
    t = trim(text)
    if starts_with(t, "0x") || starts_with(t, "0X"):
        t = substr(t, 2, len(t) - 2)
    if len(t) == 0:
        return -1
    v = i64(0)
    for i in 0..len(t):
        d = _hexval(char_at(t, i))
        if d < 0:
            return -1
        v = v * i64(16) + i64(d)
    return v

fn crc32_value(s: str) -> i64:
    crc = i64(4294967295)
    for i in 0..len(s):
        crc = crc ^ i64(ord(char_at(s, i)))
        for k in 0..8:
            if (crc & i64(1)) != 0:
                crc = (crc >> 1) ^ i64(3988292384)
            else:
                crc = crc >> 1
    return (crc ^ i64(4294967295)) & i64(4294967295)

fn _hex_pair(v: i32) -> str:
    digits = "0123456789abcdef"
    return char_at(digits, (v >> 4) & 15) + char_at(digits, v & 15)

fn xor_hex(a: str, b: str) -> str:
    if len(a) % 2 != 0 || len(b) % 2 != 0:
        return ""
    n = len(a)
    if len(b) < n:
        n = len(b)
    out = ""
    i = 0
    while i < n:
        x = _hexval(char_at(a, i)) * 16 + _hexval(char_at(a, i + 1))
        y = _hexval(char_at(b, i)) * 16 + _hexval(char_at(b, i + 1))
        if x < 0 || y < 0:
            return ""
        out = out + _hex_pair(x ^ y)
        i += 2
    return out

fn ascii_sum(s: str) -> i64:
    total = i64(0)
    for i in 0..len(s):
        total += i64(ord(char_at(s, i)))
    return total

fn is_hex_text(s: str) -> bool:
    if len(s) == 0 || len(s) % 2 != 0:
        return false
    for i in 0..len(s):
        if _hexval(char_at(s, i)) < 0:
            return false
    return true

fn byte_at(s: str, idx: i32) -> i32:
    if idx < 0 || idx >= len(s):
        return -1
    return ord(char_at(s, idx))

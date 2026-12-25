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

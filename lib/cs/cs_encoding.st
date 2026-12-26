// cs_encoding - byte and text encodings
// Ported subset of .NET System.Text.Encoding helpers (ASCII bytes, hex, base64).

fn ascii_sum(s: str) -> i32:
    total = 0
    i = 0
    while i < len(s):
        total += ord(char_at(s, i))
        i += 1
    return total

fn hex_digit(v: i32) -> str:
    return char_at("0123456789abcdef", v & 15)

fn hex_encode(s: str) -> str:
    out = ""
    i = 0
    while i < len(s):
        b = ord(char_at(s, i))
        out = out + hex_digit(b >> 4) + hex_digit(b & 15)
        i += 1
    return out

fn hex_value(ch: str) -> i32:
    if len(ch) == 0:
        return -1
    c = ord(ch)
    if c >= 48 && c <= 57:
        return c - 48
    if c >= 65 && c <= 70:
        return c - 55
    if c >= 97 && c <= 102:
        return c - 87
    return -1

fn hex_decode(hex: str) -> str:
    out = ""
    i = 0
    while i + 1 < len(hex):
        hi = hex_value(char_at(hex, i))
        lo = hex_value(char_at(hex, i + 1))
        if hi < 0 || lo < 0:
            return ""
        out = out + chr(hi * 16 + lo)
        i += 2
    return out

fn base64_value(ch: str) -> i32:
    if len(ch) == 0:
        return -1
    c = ord(ch)
    if c >= 65 && c <= 90:
        return c - 65
    if c >= 97 && c <= 122:
        return c - 97 + 26
    if c >= 48 && c <= 57:
        return c - 48 + 52
    if c == 43:
        return 62
    if c == 47:
        return 63
    return -1

fn base64_char(v: i32) -> str:
    return char_at("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", v & 63)

fn base64_encode(s: str) -> str:
    out = ""
    n = len(s)
    i = 0
    while i < n:
        b0 = ord(char_at(s, i))
        b1 = 0
        b2 = 0
        have1 = i + 1 < n
        have2 = i + 2 < n
        if have1:
            b1 = ord(char_at(s, i + 1))
        if have2:
            b2 = ord(char_at(s, i + 2))
        triple = (b0 << 16) | (b1 << 8) | b2
        out = out + base64_char((triple >> 18) & 63)
        out = out + base64_char((triple >> 12) & 63)
        if have1:
            out = out + base64_char((triple >> 6) & 63)
        else:
            out = out + "="
        if have2:
            out = out + base64_char(triple & 63)
        else:
            out = out + "="
        i += 3
    return out

fn base64_decode(text: str) -> str:
    out = ""
    i = 0
    n = len(text)
    while i + 3 < n:
        c2 = char_at(text, i + 2)
        c3 = char_at(text, i + 3)
        v0 = base64_value(char_at(text, i))
        v1 = base64_value(char_at(text, i + 1))
        v2 = base64_value(c2)
        v3 = base64_value(c3)
        if v0 < 0 || v1 < 0:
            return ""
        triple = (v0 << 18) | (v1 << 12)
        if v2 >= 0:
            triple = triple | (v2 << 6)
        if v3 >= 0:
            triple = triple | v3
        out = out + chr((triple >> 16) & 255)
        if c2 != "=":
            out = out + chr((triple >> 8) & 255)
        if c3 != "=":
            out = out + chr(triple & 255)
        i += 4
    return out

fn is_valid_hex(hex: str) -> bool:
    t = trim(hex)
    if len(t) % 2 != 0:
        return false
    for i in 0..len(t):
        if hex_value(char_at(t, i)) < 0:
            return false
    return true

fn hex_upper(hex: str) -> str:
    return upper(trim(hex))

fn base64_url_encode(s: str) -> str:
    e = replace(replace(base64_encode(s), "+", "-"), "/", "_")
    n = len(e)
    while n > 0 && char_at(e, n - 1) == "=":
        n -= 1
    return substr(e, 0, n)

fn base64_url_decode(text: str) -> str:
    a = replace(replace(trim(text), "-", "+"), "_", "/")
    rem = len(a) % 4
    if rem == 1:
        return ""
    if rem == 2:
        a = a + "=="
    elif rem == 3:
        a = a + "="
    return base64_decode(a)

fn ascii_codes(s: str) -> str:
    out = ""
    for i in 0..len(s):
        if i > 0:
            out += ","
        out += str(ord(char_at(s, i)))
    return out

fn xor_bytes_hex(a: str, key: str) -> str:
    if len(key) == 0:
        return ""
    out = ""
    klen = len(key)
    for i in 0..len(a):
        b = ord(char_at(a, i))
        k = ord(char_at(key, i % klen))
        v = (b ^ k) & 255
        out += hex_digit(v >> 4) + hex_digit(v & 15)
    return out

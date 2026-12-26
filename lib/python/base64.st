// base64 - encode and decode text with the Base64 alphabet.
// Ported subset of Python's base64 module (byte-oriented).

fn _b64char(n: i32) -> str:
    alpha = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    return char_at(alpha, n)

fn _b64val(c: str) -> i32:
    o = ord(c)
    if o >= 65 && o <= 90:
        return o - 65
    if o >= 97 && o <= 122:
        return o - 71
    if o >= 48 && o <= 57:
        return o + 4
    if c == "+":
        return 62
    if c == "/":
        return 63
    if c == "=":
        return -2
    return -1

fn encode(s: str) -> str:
    out = ""
    i = 0
    n = len(s)
    while i + 2 < n:
        b0 = ord(char_at(s, i))
        b1 = ord(char_at(s, i + 1))
        b2 = ord(char_at(s, i + 2))
        out = out + _b64char(b0 >> 2)
        out = out + _b64char(((b0 & 3) << 4) | (b1 >> 4))
        out = out + _b64char(((b1 & 15) << 2) | (b2 >> 6))
        out = out + _b64char(b2 & 63)
        i += 3
    if i < n:
        b0 = ord(char_at(s, i))
        out = out + _b64char(b0 >> 2)
        if i + 1 < n:
            b1 = ord(char_at(s, i + 1))
            out = out + _b64char(((b0 & 3) << 4) | (b1 >> 4))
            out = out + _b64char((b1 & 15) << 2) + "="
        else:
            out = out + _b64char((b0 & 3) << 4) + "=="
    return out

fn decode(s: str) -> str:
    if len(s) % 4 != 0:
        return ""
    out = ""
    i = 0
    n = len(s)
    while i < n:
        v0 = _b64val(char_at(s, i))
        v1 = _b64val(char_at(s, i + 1))
        v2 = _b64val(char_at(s, i + 2))
        v3 = _b64val(char_at(s, i + 3))
        if v0 < 0 || v1 < 0:
            return ""
        b0 = (v0 << 2) | (v1 >> 4)
        out = out + chr(b0)
        if v2 >= 0:
            b1 = ((v1 & 15) << 4) | (v2 >> 2)
            out = out + chr(b1)
            if v3 >= 0:
                b2 = ((v2 & 3) << 6) | v3
                out = out + chr(b2)
        elif v3 != -2:
            return ""
        i += 4
    return out

fn _swap_chars(s: str, from1: str, to1: str, from2: str, to2: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if c == from1:
            out = out + to1
        elif c == from2:
            out = out + to2
        else:
            out = out + c
    return out

fn urlsafe_encode(s: str) -> str:
    return _swap_chars(encode(s), "+", "-", "/", "_")

fn urlsafe_decode(s: str) -> str:
    return decode(_swap_chars(s, "-", "+", "_", "/"))

fn is_valid(s: str) -> bool:
    if len(s) % 4 != 0:
        return false
    n = len(s)
    for i in 0..n:
        c = char_at(s, i)
        if c == "=":
            if i < n - 2:
                return false
        elif _b64val(c) < 0:
            return false
    return true

fn encoded_length(n: i32) -> i32:
    if n < 0:
        return 0
    return ((n + 2) / 3) * 4

fn pad_base64(s: str) -> str:
    r = len(s) % 4
    if r == 0 || r == 1:
        return s
    return s + repeat("=", 4 - r)

fn strip_padding(s: str) -> str:
    t = s
    while len(t) > 0 && ends_with(t, "="):
        t = substr(t, 0, len(t) - 1)
    return t

fn encode_lines(s: str, width: i32) -> str:
    enc = encode(s)
    if width < 1 || len(enc) <= width:
        return enc
    out = ""
    pos = 0
    while pos < len(enc):
        if out != "":
            out = out + "\n"
        out = out + substr(enc, pos, width)
        pos += width
    return out

fn decode_or(s: str, fallback: str) -> str:
    if !is_valid(s):
        return fallback
    return decode(s)

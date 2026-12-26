// shortuuid - short alphabet encoding and UUID text formatting
// Ported subset of Python's shortuuid library.

fn alphabet() -> str:
    return "23456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz"

fn encode(n: i64) -> str:
    alpha = alphabet()
    base = len(alpha)
    if n < 0:
        return ""
    if n == 0:
        return char_at(alpha, 0)
    out = ""
    b = i64(base)
    v = n
    while v > 0:
        r = i32(v % b)
        out = char_at(alpha, r) + out
        v = v / b
    return out

fn decode(s: str) -> i64:
    alpha = alphabet()
    base = len(alpha)
    if s == "":
        return -1
    value = i64(0)
    b = i64(base)
    for i in 0..len(s):
        pos = index_of(alpha, char_at(s, i))
        if pos < 0:
            return -1
        value = value * b + i64(pos)
    return value

fn is_valid(s: str) -> bool:
    if s == "":
        return false
    alpha = alphabet()
    for i in 0..len(s):
        if index_of(alpha, char_at(s, i)) < 0:
            return false
    return true

fn is_hex_char(c: str) -> bool:
    o = ord(c)
    if o >= 48 && o <= 57:
        return true
    if o >= 65 && o <= 70:
        return true
    if o >= 97 && o <= 102:
        return true
    return false

fn uuid_like(hexes: str) -> str:
    if len(hexes) != 32:
        return ""
    for i in 0..32:
        if !is_hex_char(char_at(hexes, i)):
            return ""
    a = substr(hexes, 0, 8)
    b = substr(hexes, 8, 4)
    c = substr(hexes, 12, 4)
    d = substr(hexes, 16, 4)
    e = substr(hexes, 20, 12)
    return a + "-" + b + "-" + c + "-" + d + "-" + e

fn compact(text: str) -> str:
    out = ""
    for i in 0..len(text):
        c = char_at(text, i)
        if c != "-":
            out += c
    return out

fn seeded_token(seed: i64, length: i32) -> str:
    if length <= 0:
        return ""
    alpha = alphabet()
    base = i64(len(alpha))
    mod = i64(2147483647)
    state = seed % mod
    if state < 0:
        state = -state
    if state == 0:
        state = i64(1)
    out = ""
    for i in 0..length:
        state = (state * i64(48271)) % mod
        r = i32(state % base)
        out += char_at(alpha, r)
    return out

fn is_uuid_like(s: str) -> bool:
    return uuid_like(s) != ""

fn uuid_lower(s: str) -> str:
    u = uuid_like(compact(s))
    if u == "":
        return ""
    return lower(u)

fn uuid_upper(s: str) -> str:
    u = uuid_lower(s)
    if u == "":
        return ""
    return upper(u)

fn encode_padded(n: i64, length: i32) -> str:
    if n < 0 || length <= 0:
        return ""
    e = encode(n)
    if len(e) >= length:
        return e
    return repeat(char_at(alphabet(), 0), length - len(e)) + e

fn decode_or(s: str, fallback: i64) -> i64:
    v = decode(s)
    if v < 0:
        return fallback
    return v

// seeded_uuid gives a repeatable UUID-shaped token for a seed (not random
// enough for real IDs; use uuid-style library functions for real tokens).
fn seeded_uuid(seed: i64) -> str:
    hex = "0123456789abcdef"
    state = seed % i64(2147483647)
    if state < 0:
        state = -state
    if state == 0:
        state = i64(1)
    out = ""
    for i in 0..32:
        state = (state * i64(48271)) % i64(2147483647)
        out += char_at(hex, i32(state % i64(16)))
    return uuid_like(out)

// base62 - base62 encoding for whole numbers
// Ported subset of Python's base62 library.

fn alphabet() -> str:
    return "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"

fn encode_with(n: i64, alphabet: str) -> str:
    base = len(alphabet)
    if base < 2 || n < 0:
        return ""
    if n == 0:
        return char_at(alphabet, 0)
    out = ""
    b = i64(base)
    v = n
    while v > 0:
        r = i32(v % b)
        out = char_at(alphabet, r) + out
        v = v / b
    return out

fn decode_with(s: str, alphabet: str) -> i64:
    base = len(alphabet)
    if base < 2 || s == "":
        return -1
    value = i64(0)
    b = i64(base)
    for i in 0..len(s):
        pos = index_of(alphabet, char_at(s, i))
        if pos < 0:
            return -1
        value = value * b + i64(pos)
    return value

fn encode(n: i64) -> str:
    return encode_with(n, alphabet())

fn decode(s: str) -> i64:
    return decode_with(s, alphabet())

fn encode_fixed(n: i64, width: i32) -> str:
    out = encode(n)
    if out == "" || width <= len(out):
        return out
    while len(out) < width:
        out = "0" + out
    return out

fn is_valid(s: str) -> bool:
    if s == "":
        return false
    alpha = alphabet()
    for i in 0..len(s):
        if index_of(alpha, char_at(s, i)) < 0:
            return false
    return true

fn char_value(c: str) -> i32:
    if len(c) != 1:
        return -1
    return index_of(alphabet(), c)

fn digit_count(n: i64) -> i32:
    if n < 0:
        return 0
    if n == 0:
        return 1
    count = 0
    v = n
    while v > 0:
        count += 1
        v = v / i64(62)
    return count

fn alphabet_reversed() -> str:
    alpha = alphabet()
    out = ""
    for i in 0..len(alpha):
        out = char_at(alpha, i) + out
    return out

fn is_canonical(s: str) -> bool:
    if !is_valid(s):
        return false
    if len(s) > 1 && char_at(s, 0) == "0":
        return false
    return true

fn encode_i32(n: i32) -> str:
    if n < 0:
        return ""
    return encode(i64(n))

fn decode_i32(s: str) -> i32:
    v = decode(s)
    if v < 0 || v > 2147483647:
        return -1
    return i32(v)

fn encode_with_pad(n: i64, width: i32, pad: str) -> str:
    out = encode(n)
    if out == "" || width <= len(out):
        return out
    fill = "0"
    if len(pad) == 1 && index_of(alphabet(), pad) >= 0:
        fill = pad
    while len(out) < width:
        out = fill + out
    return out

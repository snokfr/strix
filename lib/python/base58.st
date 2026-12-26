// base58 - Bitcoin-style base58 encoding for whole numbers
// Ported subset of Python's base58 library.

fn alphabet() -> str:
    return "123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz"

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
        v = v / i64(58)
    return count

fn alphabet_size() -> i32:
    return len(alphabet())

fn leading_zeros(s: str) -> i32:
    zero = char_at(alphabet(), 0)
    n = 0
    while n < len(s) && char_at(s, n) == zero:
        n += 1
    return n

fn encode_fixed(n: i64, width: i32) -> str:
    if n < 0:
        return ""
    text = encode(n)
    if width <= 0 || len(text) >= width:
        return text
    return pad_start(text, width, char_at(alphabet(), 0))

fn decode_or(s: str, fallback: i64) -> i64:
    if !is_valid(s):
        return fallback
    return decode(s)

fn canonical(s: str) -> str:
    if !is_valid(s):
        return ""
    return encode(decode(s))

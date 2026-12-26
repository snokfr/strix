// ulid - Crockford base32 time and counter encoding helpers
// Ported subset of Python's python-ulid library.

fn alphabet() -> str:
    return "0123456789ABCDEFGHJKMNPQRSTVWXYZ"

fn char_value(c: str) -> i32:
    if len(c) != 1:
        return -1
    o = ord(c)
    if o >= 97 && o <= 122:
        o -= 32
    if o >= 48 && o <= 57:
        return o - 48
    return index_of(alphabet(), chr(o))

fn encode_fixed(n: i64, width: i32) -> str:
    if n < 0 || width <= 0:
        return ""
    alpha = alphabet()
    out = ""
    v = n
    for i in 0..width:
        d = i32(v % i64(32))
        out = char_at(alpha, d) + out
        v = v / i64(32)
    return out

fn encode_time(ms: i64) -> str:
    if ms < 0:
        return ""
    return encode_fixed(ms, 10)

fn encode_counter(n: i64) -> str:
    if n < 0:
        return ""
    return encode_fixed(n, 16)

fn decode_counter(s: str) -> i64:
    if s == "":
        return -1
    value = i64(0)
    max_v = i64(9223372036854775807)
    for i in 0..len(s):
        d = i64(char_value(char_at(s, i)))
        if d < 0:
            return -1
        if value > (max_v - d) / i64(32):
            return -1
        value = value * i64(32) + d
    return value

fn is_valid(s: str) -> bool:
    if len(s) != 26:
        return false
    for i in 0..26:
        if char_value(char_at(s, i)) < 0:
            return false
    return true

fn increment(s: str) -> str:
    if s == "":
        return ""
    alpha = alphabet()
    carry = 1
    out = ""
    for i in 0..len(s):
        idx = len(s) - 1 - i
        v = char_value(char_at(s, idx))
        if v < 0:
            return ""
        v += carry
        if v >= 32:
            v -= 32
            carry = 1
        else:
            carry = 0
        out = char_at(alpha, v) + out
    if carry != 0:
        return ""
    return out

fn decode_fixed(s: str) -> i64:
    if len(s) == 0:
        return -1
    value = i64(0)
    max_v = i64(9223372036854775807)
    for i in 0..len(s):
        d = i64(char_value(char_at(s, i)))
        if d < 0:
            return -1
        if value > (max_v - d) / i64(32):
            return -1
        value = value * i64(32) + d
    return value

fn decode_time(s: str) -> i64:
    if len(s) != 26 || !is_valid(s):
        return -1
    return decode_fixed(substr(s, 0, 10))

fn time_part(s: str) -> str:
    if len(s) != 26 || !is_valid(s):
        return ""
    return substr(s, 0, 10)

fn counter_part(s: str) -> str:
    if len(s) != 26 || !is_valid(s):
        return ""
    return substr(s, 10, 16)

fn compare_ulid(a: str, b: str) -> i32:
    if !is_valid(a) || !is_valid(b):
        return 0
    for i in 0..26:
        va = char_value(char_at(a, i))
        vb = char_value(char_at(b, i))
        if va < vb:
            return -1
        if va > vb:
            return 1
    return 0

fn suffix_from_seed(seed: i64) -> str:
    alpha = alphabet()
    state = seed
    if state < 0:
        state = -state
    if state == 0:
        state = 1
    state = state % 2147483647 + 1
    out = ""
    for i in 0..16:
        state = (state * 1103515245 + 12345) % 2147483648
        out = out + char_at(alpha, i32(state % 32))
    return out

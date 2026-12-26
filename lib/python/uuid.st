// uuid - deterministic UUID text values for examples and tests.
// Ported subset of Python's uuid module.

fn _next(state: i64) -> i64:
    return (state * 1103515245 + 12345) % 2147483648

fn _hex_seq(seed: i64) -> str:
    hex = "0123456789abcdef"
    state = seed
    if state < 0:
        state = -state
    state = state % 2147483647 + 1
    out = ""
    for i in 0..32:
        state = _next(state)
        out = out + char_at(hex, i32(state % 16))
    return out

fn _fnv(s: str) -> i64:
    h = 2166136261
    for i in 0..len(s):
        h = h ^ i64(ord(char_at(s, i)))
        h = (h * 16777619) & 4294967295
    return h

fn _hexval(c: str) -> bool:
    o = ord(c)
    return (o >= 48 && o <= 57) || (o >= 97 && o <= 102) || (o >= 65 && o <= 70)

fn uuid_from_int(seed: i64) -> str:
    raw = _hex_seq(seed)
    return substr(raw, 0, 8) + "-" + substr(raw, 8, 4) + "-4" + substr(raw, 13, 3) + "-8" + substr(raw, 17, 3) + "-" + substr(raw, 20, 12)

fn uuid_from_str(s: str) -> str:
    return uuid_from_int(_fnv(s))

fn uuid4(seed: i64) -> str:
    return uuid_from_int(seed * 7919 + 104729)

fn nil_uuid() -> str:
    return "00000000-0000-0000-0000-000000000000"

fn is_valid(s: str) -> bool:
    if len(s) != 36:
        return false
    for i in 0..36:
        c = char_at(s, i)
        if i == 8 || i == 13 || i == 18 || i == 23:
            if c != "-":
                return false
        elif !_hexval(c):
            return false
    return true

fn is_nil(s: str) -> bool:
    return lower(trim(s)) == nil_uuid()

fn normalize(s: str) -> str:
    t = lower(trim(s))
    if is_valid(t):
        return t
    if len(t) != 32:
        return ""
    for i in 0..32:
        if !_hexval(char_at(t, i)):
            return ""
    return substr(t, 0, 8) + "-" + substr(t, 8, 4) + "-" + substr(t, 12, 4) + "-" + substr(t, 16, 4) + "-" + substr(t, 20, 12)

fn to_hex(s: str) -> str:
    if !is_valid(s):
        return ""
    out = ""
    for i in 0..36:
        c = char_at(s, i)
        if c != "-":
            out = out + lower(c)
    return out

fn from_hex(s: str) -> str:
    t = lower(trim(s))
    if len(t) != 32:
        return ""
    for i in 0..32:
        if !_hexval(char_at(t, i)):
            return ""
    return substr(t, 0, 8) + "-" + substr(t, 8, 4) + "-" + substr(t, 12, 4) + "-" + substr(t, 16, 4) + "-" + substr(t, 20, 12)

fn urn(s: str) -> str:
    if !is_valid(s):
        return ""
    return "urn:uuid:" + lower(s)

fn variant_of(s: str) -> str:
    if !is_valid(s):
        return ""
    c = lower(char_at(s, 19))
    if contains("89ab", c):
        return "rfc4122"
    if contains("cdef", c):
        return "microsoft"
    if contains("01234567", c):
        return "ncs"
    return "future"

fn version_of(s: str) -> i32:
    if !is_valid(s):
        return 0
    return parse_int(char_at(s, 14))

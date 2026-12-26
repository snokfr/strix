// cs_guid - GUID text helpers
// Ported subset of .NET Guid formatting and checks.

fn hex_nibble(v: i32) -> str:
    return char_at("0123456789abcdef", ((v % 16) + 16) % 16)

fn next_value(seed: i32) -> i32:
    v: i64 = i64(seed) * 1664525 + 1013904223
    return i32(v & 2147483647)

fn short_guid(seed: i32) -> str:
    s = seed
    out = ""
    for i in 0..8:
        s = next_value(s)
        out = out + hex_nibble(s >> 8)
    return out

fn guid_from(seed: i32) -> str:
    s = seed
    out = ""
    for i in 0..32:
        if i == 8 || i == 12 || i == 16 || i == 20:
            out = out + "-"
        s = next_value(s)
        out = out + hex_nibble(s >> 8)
    return out

fn is_hex_char(ch: str) -> bool:
    if len(ch) == 0:
        return false
    c = ord(ch)
    return (c >= 48 && c <= 57) || (c >= 65 && c <= 70) || (c >= 97 && c <= 102)

fn is_guid_shape(s: str) -> bool:
    if len(s) != 36:
        return false
    i = 0
    while i < 36:
        c = char_at(s, i)
        if i == 8 || i == 13 || i == 18 || i == 23:
            if c != "-":
                return false
        elif !is_hex_char(c):
            return false
        i += 1
    return true

fn empty_guid() -> str:
    return "00000000-0000-0000-0000-000000000000"

fn is_empty_guid(s: str) -> bool:
    t = lower(trim(s))
    if t == empty_guid():
        return true
    if len(t) == 32:
        for i in 0..32:
            if char_at(t, i) != "0":
                return false
        return true
    return false

fn normalize_guid(s: str) -> str:
    t = lower(trim(s))
    if is_guid_shape(t):
        return t
    if len(t) == 32:
        for i in 0..32:
            if !is_hex_char(char_at(t, i)):
                return ""
        return substr(t, 0, 8) + "-" + substr(t, 8, 4) + "-" + substr(t, 12, 4) + "-" + substr(t, 16, 4) + "-" + substr(t, 20, 12)
    return ""

fn _compact_guid(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if c != "-":
            out = out + c
    return out

fn guid_bytes(s: str) -> str:
    g = normalize_guid(s)
    if g == "":
        return ""
    h = _compact_guid(g)
    out = ""
    for i in 0..16:
        a = index_of("0123456789abcdef", char_at(h, i * 2))
        b = index_of("0123456789abcdef", char_at(h, i * 2 + 1))
        if out != "":
            out = out + ","
        out = out + str(a * 16 + b)
    return out

fn guid_version(s: str) -> i32:
    g = normalize_guid(s)
    if g == "":
        return 0
    v = index_of("0123456789abcdef", char_at(g, 14))
    if v >= 1 && v <= 5:
        return v
    return 0

fn guid_variant(s: str) -> str:
    g = normalize_guid(s)
    if g == "":
        return ""
    v = index_of("0123456789abcdef", char_at(g, 19))
    if v >= 8 && v <= 11:
        return "RFC4122"
    if v >= 12 && v <= 13:
        return "Microsoft"
    if v >= 14:
        return "future"
    return "NCS"

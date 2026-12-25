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

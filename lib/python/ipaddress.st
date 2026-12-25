// ipaddress - IPv4 address text helpers
// Ported subset of Python's ipaddress module.

// ipv4_value gives the 32-bit value of "a.b.c.d", or -1 when it is not valid.
fn ipv4_value(s: str) -> i64:
    if len(s) < 7 || len(s) > 15:
        return -1
    part = 0
    digits = 0
    val = 0
    acc: i64 = 0
    for i in 0..len(s):
        c = char_at(s, i)
        if c == ".":
            if digits == 0:
                return -1
            acc = acc * 256 + i64(val)
            part += 1
            if part > 3:
                return -1
            digits = 0
            val = 0
        else:
            o = ord(c)
            if o < 48 || o > 57:
                return -1
            if digits == 0 && c == "0" && i + 1 < len(s) && char_at(s, i + 1) != ".":
                return -1
            digits += 1
            if digits > 3:
                return -1
            val = val * 10 + (o - 48)
            if val > 255:
                return -1
    if digits == 0 || part != 3:
        return -1
    return acc * 256 + i64(val)

fn is_ipv4(s: str) -> bool:
    return ipv4_value(s) >= 0

// ipv4_to_int gives the value of a valid address, or -1.
fn ipv4_to_int(s: str) -> i64:
    return ipv4_value(s)

// int_to_ipv4 turns a value from 0 to 4294967295 into "a.b.c.d".
fn int_to_ipv4(n: i64) -> str:
    if n < 0 || n > 4294967295:
        return ""
    a = i32(n / 16777216)
    b = i32((n / 65536) % 256)
    c = i32((n / 256) % 256)
    d = i32(n % 256)
    return "{a}.{b}.{c}.{d}"

// is_private is true for 10.x.x.x, 172.16-31.x.x, and 192.168.x.x.
fn is_private(s: str) -> bool:
    v = ipv4_value(s)
    if v < 0:
        return false
    a = i32(v / 16777216)
    b = i32((v / 65536) % 256)
    if a == 10:
        return true
    if a == 172 && b >= 16 && b <= 31:
        return true
    if a == 192 && b == 168:
        return true
    return false

fn is_loopback(s: str) -> bool:
    v = ipv4_value(s)
    if v < 0:
        return false
    return i32(v / 16777216) == 127

// same_subnet tells whether two IPv4 addresses share the first prefix bits.
fn same_subnet(a: str, b: str, prefix: i32) -> bool:
    if prefix < 0 || prefix > 32:
        return false
    va = ipv4_value(a)
    vb = ipv4_value(b)
    if va < 0 || vb < 0:
        return false
    if prefix == 0:
        return true
    shift = i64(32 - prefix)
    mask = 4294967295 - ((i64(1) << shift) - 1)
    return (va & mask) == (vb & mask)

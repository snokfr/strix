// hmac - keyed message tags (non-cryptographic teaching subset).
// Ported subset of Python's hmac module: keyed FNV-style mixing.

fn _mix(h: i64, v: i64) -> i64:
    x = (h ^ v) & 4294967295
    x = (x * 16777619) & 4294967295
    return (x ^ (x >> 13)) & 4294967295

fn _seed(s: str) -> i64:
    h = 2166136261
    for i in 0..len(s):
        h = _mix(h, i64(ord(char_at(s, i))) + 1)
    return h

fn _hex8(v: i64) -> str:
    hex = "0123456789abcdef"
    out = ""
    x = v & 4294967295
    for i in 0..8:
        out = char_at(hex, i32(x & 15)) + out
        x = x >> 4
    return out

fn sign(key: str, msg: str) -> i64:
    h = _seed(key + "|" + msg)
    for i in 0..len(msg):
        h = _mix(h, i64(ord(char_at(msg, i))) + 17)
    return h

fn verify(key: str, msg: str, tag: i64) -> bool:
    return sign(key, msg) == tag

fn digest_hex(key: str, msg: str) -> str:
    return _hex8(sign(key, msg))

fn derive_key(password: str, salt: str, rounds: i32) -> i64:
    h = _seed(password + ":" + salt)
    for i in 0..rounds:
        h = _mix(h, i64(i) + 1)
    return h

fn xor_tag(a: i64, b: i64) -> i64:
    return (a ^ b) & 4294967295

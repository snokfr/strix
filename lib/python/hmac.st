// hmac - HMAC-SHA256 tags plus legacy keyed mixers.
// Ported subset of Python's hmac module: HMAC-SHA256 (RFC 2104) in
// hmac_sha256_hex and verify_sha256. The old FNV-style helpers are kept for
// compatibility and are not cryptographic.

use hashlib

fn _hex_pair(b: i32) -> str:
    digits = "0123456789abcdef"
    return char_at(digits, (b >> 4) & 15) + char_at(digits, b & 15)

fn _hex_text(s: str) -> str:
    out = ""
    for i in 0..len(s):
        out = out + _hex_pair(ord(char_at(s, i)))
    return out

fn _hex_byte(hex: str, idx: i32) -> i32:
    digits = "0123456789abcdef"
    a = index_of(digits, lower(char_at(hex, idx * 2)))
    b = index_of(digits, lower(char_at(hex, idx * 2 + 1)))
    return a * 16 + b

fn _key_hex(key: str) -> str:
    if len(key) > 64:
        return hashlib.sha256_hex(key)
    return _hex_text(key)

fn _pad_key(key_hex: str) -> str:
    out = key_hex
    n = len(key_hex) / 2
    for i in n..64:
        out = out + "00"
    return out

fn _xor_pad(key_hex: str, pad: i32) -> str:
    out = ""
    for i in 0..64:
        b = pad
        if i < len(key_hex) / 2:
            b = _hex_byte(key_hex, i) ^ pad
        out = out + _hex_pair(b)
    return out

// hmac_sha256_hex returns the 64-hex-character HMAC-SHA256 tag for a key and
// message (RFC 2104, 64-byte block).
fn hmac_sha256_hex(key: str, msg: str) -> str:
    kh = _pad_key(_key_hex(key))
    inner = hashlib._sha256_hex_of_hex(_xor_pad(kh, 54) + _hex_text(msg))
    return hashlib._sha256_hex_of_hex(_xor_pad(kh, 92) + inner)

fn _compact_hex(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if c != " " && c != "\t" && c != "\n" && c != "\r":
            out = out + c
    return lower(out)

// verify_sha256 compares a tag with hmac_sha256_hex in constant time for the
// matched length. Case and spaces in the hex tag are ignored.
fn verify_sha256(key: str, msg: str, tag_hex: str) -> bool:
    want = hmac_sha256_hex(key, msg)
    got = _compact_hex(tag_hex)
    if len(got) != len(want):
        return false
    diff = 0
    for i in 0..len(got):
        diff = diff | (ord(char_at(got, i)) ^ ord(char_at(want, i)))
    return diff == 0

// ---- Legacy keyed mixers (kept for old programs; not cryptographic) ----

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

fn constant_time_equal(a: str, b: str) -> bool:
    if len(a) != len(b):
        return false
    diff = 0
    for i in 0..len(a):
        diff = diff | (ord(char_at(a, i)) ^ ord(char_at(b, i)))
    return diff == 0

fn normalize_tag(tag_hex: str) -> str:
    return _compact_hex(tag_hex)

fn is_valid_tag(tag_hex: str) -> bool:
    t = _compact_hex(tag_hex)
    if len(t) != 64:
        return false
    for i in 0..64:
        c = char_at(t, i)
        if !((c >= "0" && c <= "9") || (c >= "a" && c <= "f")):
            return false
    return true

fn compare_tags(a: str, b: str) -> bool:
    x = _compact_hex(a)
    y = _compact_hex(b)
    return constant_time_equal(x, y)

fn hmac_sha256_prefix(key: str, msg: str, chars: i32) -> str:
    if chars <= 0:
        return ""
    if chars > 64:
        chars = 64
    tag = hmac_sha256_hex(key, msg)
    return substr(tag, 0, chars)

fn xor_hex(a: str, b: str) -> str:
    x = _compact_hex(a)
    y = _compact_hex(b)
    if len(x) == 0 || len(x) != len(y) || len(x) % 2 != 0:
        return ""
    digits = "0123456789abcdef"
    for i in 0..len(x):
        if index_of(digits, char_at(x, i)) < 0 || index_of(digits, char_at(y, i)) < 0:
            return ""
    out = ""
    for i in 0..len(x) / 2:
        out = out + _hex_pair(_hex_byte(x, i) ^ _hex_byte(y, i))
    return out

fn derive_key_hex(password: str, salt: str, rounds: i32) -> str:
    return _hex8(derive_key(password, salt, rounds))

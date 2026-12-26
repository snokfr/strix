// cs_crypto - real digests plus simple text ciphers
// Ported subset of .NET System.Security.Cryptography helpers: SHA-256, SHA-1,
// MD5, and HMAC-SHA256 through hashlib and hmac. djb2_hash, fnv1a_hash,
// xor_text, and caesar_text stay as educational helpers for old programs.

use hashlib
use hmac

fn djb2_hash(s: str) -> i64:
    h: i64 = 5381
    i = 0
    while i < len(s):
        h = ((h << 5) + h + i64(ord(char_at(s, i)))) & 4294967295
        i += 1
    return h

fn fnv1a_hash(s: str) -> i64:
    h: i64 = 2166136261
    i = 0
    while i < len(s):
        h = (h ^ i64(ord(char_at(s, i)))) & 4294967295
        h = (h * 16777619) & 4294967295
        i += 1
    return h

fn xor_text(text: str, key: i32) -> str:
    out = ""
    k = key & 255
    i = 0
    while i < len(text):
        c = ord(char_at(text, i)) ^ k
        out = out + chr(c)
        i += 1
    return out

fn caesar_text(text: str, shift: i32) -> str:
    sh = ((shift % 26) + 26) % 26
    out = ""
    i = 0
    while i < len(text):
        c = ord(char_at(text, i))
        if c >= 65 && c <= 90:
            c = 65 + (c - 65 + sh) % 26
        elif c >= 97 && c <= 122:
            c = 97 + (c - 97 + sh) % 26
        out = out + chr(c)
        i += 1
    return out

fn sha256_hex(s: str) -> str:
    return hashlib.sha256_hex(s)

fn sha1_hex(s: str) -> str:
    return hashlib.sha1_hex(s)

fn md5_hex(s: str) -> str:
    return hashlib.md5_hex(s)

fn hmac_sha256_hex(key: str, msg: str) -> str:
    return hmac.hmac_sha256_hex(key, msg)

// hmac_verify_sha256 checks an HMAC-SHA256 hex tag through the hmac library.
fn hmac_verify_sha256(key: str, msg: str, tag: str) -> bool:
    return hmac.verify_sha256(key, msg, tag)

// digest_hex_by_name picks SHA-256, SHA-1, MD5, CRC-32, or Adler-32 by name.
fn digest_hex_by_name(name: str, text: str) -> str:
    n = lower(trim(name))
    if n == "sha256" || n == "sha-256":
        return hashlib.sha256_hex(text)
    if n == "sha1" || n == "sha-1":
        return hashlib.sha1_hex(text)
    if n == "md5":
        return hashlib.md5_hex(text)
    if n == "crc32" || n == "crc-32":
        return hashlib.crc32_hex(text)
    if n == "adler32" || n == "adler-32":
        return hashlib.adler32_hex(text)
    return ""

// digest_length gives the hex character length for a digest name, or 0.
fn digest_length(name: str) -> i32:
    n = lower(trim(name))
    if n == "sha256" || n == "sha-256":
        return 64
    if n == "sha1" || n == "sha-1":
        return 40
    if n == "md5":
        return 32
    if n == "crc32" || n == "crc-32" || n == "adler32" || n == "adler-32":
        return 8
    return 0

// is_hex_text is true when text is non-empty and only hex digits.
fn is_hex_text(s: str) -> bool:
    if s == "":
        return false
    for i in 0..len(s):
        c = char_at(s, i)
        ok = (c >= "0" && c <= "9") || (c >= "a" && c <= "f") || (c >= "A" && c <= "F")
        if !ok:
            return false
    return true

// constant_time_equal compares equal-length text without an early exit.
fn constant_time_equal(a: str, b: str) -> bool:
    if len(a) != len(b):
        return false
    diff = 0
    for i in 0..len(a):
        diff = diff | (ord(char_at(a, i)) ^ ord(char_at(b, i)))
    return diff == 0

// crc32_hex_text wraps hashlib CRC-32 hex text.
fn crc32_hex_text(s: str) -> str:
    return hashlib.crc32_hex(s)

// adler32_hex_text wraps hashlib Adler-32 hex text.
fn adler32_hex_text(s: str) -> str:
    return hashlib.adler32_hex(s)

// sha256_short gives the first `chars` characters of a SHA-256 hex digest.
fn sha256_short(text: str, chars: i32) -> str:
    if chars <= 0:
        return ""
    full = hashlib.sha256_hex(text)
    if chars >= len(full):
        return full
    return substr(full, 0, chars)

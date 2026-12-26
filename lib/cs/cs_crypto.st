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

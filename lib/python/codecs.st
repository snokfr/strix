// codecs - classic text ciphers and byte helpers.
// Ported subset of Python's codecs module (rot13, caesar, rot47, vigenere-style xor).

fn caesar(s: str, shift: i32) -> str:
    k = shift % 26
    if k < 0:
        k += 26
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        o = ord(c)
        if o >= 65 && o <= 90:
            out = out + chr(65 + (o - 65 + k) % 26)
        elif o >= 97 && o <= 122:
            out = out + chr(97 + (o - 97 + k) % 26)
        else:
            out = out + c
    return out

fn rot13(s: str) -> str:
    return caesar(s, 13)

fn rot47(s: str) -> str:
    out = ""
    for i in 0..len(s):
        o = ord(char_at(s, i))
        if o >= 33 && o <= 126:
            out = out + chr(33 + (o - 33 + 47) % 94)
        else:
            out = out + char_at(s, i)
    return out

fn xor_cipher(s: str, key: str) -> str:
    if len(key) == 0:
        return s
    klen = len(key)
    out = ""
    for i in 0..len(s):
        v = ord(char_at(s, i)) ^ ord(char_at(key, i % klen))
        if v == 0:
            v = 255
        out = out + chr(v)
    return out

fn utf8_len(s: str) -> i32:
    n = 0
    for i in 0..len(s):
        b = ord(char_at(s, i))
        if (b & 192) != 128:
            n += 1
    return n

fn is_ascii(s: str) -> bool:
    for i in 0..len(s):
        if ord(char_at(s, i)) >= 128:
            return false
    return true

// atbash_text mirrors letters (A<->Z, a<->z) and leaves other characters.
fn atbash_text(s: str) -> str:
    out = ""
    for i in 0..len(s):
        o = ord(char_at(s, i))
        if o >= 65 && o <= 90:
            out += chr(155 - o)
        elif o >= 97 && o <= 122:
            out += chr(219 - o)
        else:
            out += char_at(s, i)
    return out

// rot5 rotates digits 0-9 by five and leaves other characters.
fn rot5(s: str) -> str:
    out = ""
    for i in 0..len(s):
        o = ord(char_at(s, i))
        if o >= 48 && o <= 57:
            out += chr(48 + (o - 48 + 5) % 10)
        else:
            out += char_at(s, i)
    return out

// swap_case flips ASCII letter case.
fn swap_case(s: str) -> str:
    out = ""
    for i in 0..len(s):
        o = ord(char_at(s, i))
        if o >= 65 && o <= 90:
            out += chr(o + 32)
        elif o >= 97 && o <= 122:
            out += chr(o - 32)
        else:
            out += char_at(s, i)
    return out

// only_digits keeps decimal digits and drops everything else.
fn only_digits(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if c >= "0" && c <= "9":
            out += c
    return out

// letters_only keeps ASCII letters and drops everything else.
fn letters_only(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if (c >= "a" && c <= "z") || (c >= "A" && c <= "Z"):
            out += c
    return out

// is_palindrome_letters compares letters and digits after ignoring case and
// punctuation. Empty text is a palindrome.
fn is_palindrome_letters(s: str) -> bool:
    clean = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if (c >= "a" && c <= "z") || (c >= "A" && c <= "Z") || (c >= "0" && c <= "9"):
            clean += lower(c)
    n = len(clean)
    for i in 0..n / 2:
        if char_at(clean, i) != char_at(clean, n - 1 - i):
            return false
    return true

fn _hex_digit_upper(n: i32) -> str:
    digits = "0123456789abcdef"
    return char_at(digits, n / 16) + char_at(digits, n % 16)

// hex_encode_text turns each byte into two lowercase hex digits.
fn hex_encode_text(s: str) -> str:
    out = ""
    for i in 0..len(s):
        out += _hex_digit_upper(ord(char_at(s, i)))
    return out

fn _hex_value_of(c: str) -> i32:
    o = ord(c)
    if o >= 48 && o <= 57:
        return o - 48
    if o >= 65 && o <= 70:
        return o - 55
    if o >= 97 && o <= 102:
        return o - 87
    return -1

// hex_decode_text decodes pairs of hex digits. Invalid text gives ""; a zero
// byte is dropped because Strix text cannot hold NUL.
fn hex_decode_text(hex: str) -> str:
    if len(hex) % 2 != 0:
        return ""
    out = ""
    i = 0
    while i < len(hex):
        hi = _hex_value_of(char_at(hex, i))
        lo = _hex_value_of(char_at(hex, i + 1))
        if hi < 0 || lo < 0:
            return ""
        v = hi * 16 + lo
        if v > 0:
            out += chr(v)
        i += 2
    return out

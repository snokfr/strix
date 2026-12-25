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

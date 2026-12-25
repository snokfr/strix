// hashids - alphabet-based number encoding and decoding helpers
// Ported subset of Python's hashids library.

fn encode_one(n: i64, alphabet: str) -> str:
    base = len(alphabet)
    if base < 2 || n < 0:
        return ""
    if n == 0:
        return char_at(alphabet, 0)
    out = ""
    b = i64(base)
    v = n
    while v > 0:
        r = i32(v % b)
        out = char_at(alphabet, r) + out
        v = v / b
    return out

fn decode_one(code: str, alphabet: str) -> i64:
    base = len(alphabet)
    if base < 2 || code == "":
        return -1
    value = i64(0)
    b = i64(base)
    for i in 0..len(code):
        pos = index_of(alphabet, char_at(code, i))
        if pos < 0:
            return -1
        value = value * b + i64(pos)
    return value

fn alphabet_ok(alphabet: str) -> bool:
    base = len(alphabet)
    if base < 16:
        return false
    for i in 0..base:
        c = char_at(alphabet, i)
        if c == " " || c == "," || c == "=" || c == ".":
            return false
        for j in 0..i:
            if char_at(alphabet, j) == c:
                return false
    return true

fn encode_pair(a: i64, b: i64, alphabet: str) -> str:
    first = encode_one(a, alphabet)
    second = encode_one(b, alphabet)
    if first == "" || second == "":
        return ""
    return first + "." + second

fn pair_part(code: str, alphabet: str, which: i32) -> i64:
    at = index_of(code, ".")
    if at < 0:
        return -1
    if which == 0:
        return decode_one(substr(code, 0, at), alphabet)
    return decode_one(substr(code, at + 1, len(code) - at - 1), alphabet)

fn checksum_char(code: str, alphabet: str) -> str:
    base = len(alphabet)
    if base < 2:
        return ""
    total = 0
    for i in 0..len(code):
        total = (total + ord(char_at(code, i))) % base
    return char_at(alphabet, total)

fn verify_code(code: str, alphabet: str) -> bool:
    base = len(alphabet)
    if base < 2 || code == "":
        return false
    for i in 0..len(code):
        if index_of(alphabet, char_at(code, i)) < 0:
            return false
    return true

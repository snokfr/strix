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

// encode_three joins three encoded numbers with dots.
fn encode_three(a: i64, b: i64, c: i64, alphabet: str) -> str:
    ca = encode_one(a, alphabet)
    cb = encode_one(b, alphabet)
    cc = encode_one(c, alphabet)
    if ca == "" || cb == "" || cc == "":
        return ""
    return ca + "." + cb + "." + cc

// decode_three returns part `which` (0, 1, or 2) of a three-part code, or -1.
fn decode_three(code: str, alphabet: str, which: i32) -> i64:
    if which < 0 || which > 2 || split_count(code, ".") != 3:
        return -1
    part = split_get(code, ".", which)
    if !verify_code(part, alphabet):
        return -1
    return decode_one(part, alphabet)

// is_pair_code is true for two non-empty valid parts separated by one dot.
fn is_pair_code(code: str, alphabet: str) -> bool:
    if split_count(code, ".") != 2:
        return false
    a = split_get(code, ".", 0)
    b = split_get(code, ".", 1)
    return a != "" && b != "" && verify_code(a, alphabet) && verify_code(b, alphabet)

// is_three_code is true for three non-empty valid parts separated by dots.
fn is_three_code(code: str, alphabet: str) -> bool:
    if split_count(code, ".") != 3:
        return false
    for i in 0..3:
        part = split_get(code, ".", i)
        if part == "" || !verify_code(part, alphabet):
            return false
    return true

// checksum_code appends ".<checksum char>" to a valid code.
fn checksum_code(code: str, alphabet: str) -> str:
    if !verify_code(code, alphabet):
        return ""
    return code + "." + checksum_char(code, alphabet)

fn _last_dot(code: str) -> i32:
    last = -1
    for i in 0..len(code):
        if char_at(code, i) == ".":
            last = i
    return last

// verify_checksum_code checks the trailing dot and checksum character.
fn verify_checksum_code(code: str, alphabet: str) -> bool:
    at = _last_dot(code)
    if at <= 0 || at >= len(code) - 1:
        return false
    prefix = substr(code, 0, at)
    suffix = substr(code, at + 1, len(code) - at - 1)
    if len(suffix) != 1 || !verify_code(prefix, alphabet):
        return false
    return suffix == checksum_char(prefix, alphabet)

// alphabet_rotate rotates the alphabet text by amount characters.
fn alphabet_rotate(alphabet: str, amount: i32) -> str:
    n = len(alphabet)
    if n == 0:
        return ""
    k = amount % n
    if k < 0:
        k += n
    if k == 0:
        return alphabet
    return substr(alphabet, k, n - k) + substr(alphabet, 0, k)

// alphabet_reverse reverses the order of characters in an alphabet.
fn alphabet_reverse(alphabet: str) -> str:
    out = ""
    for i in 0..len(alphabet):
        out = char_at(alphabet, i) + out
    return out

// chardet - guess the encoding of a byte string.
// Ported subset of the chardet package (ASCII, UTF-8, Latin-1 checks).

fn is_ascii(s: str) -> bool:
    for i in 0..len(s):
        if ord(char_at(s, i)) >= 128:
            return false
    return true

fn utf8_valid(s: str) -> bool:
    i = 0
    n = len(s)
    while i < n:
        b = ord(char_at(s, i))
        if b < 128:
            i += 1
        elif b >= 194 && b <= 223:
            if i + 1 >= n:
                return false
            if (ord(char_at(s, i + 1)) & 192) != 128:
                return false
            i += 2
        elif b >= 224 && b <= 239:
            if i + 2 >= n:
                return false
            if (ord(char_at(s, i + 1)) & 192) != 128 || (ord(char_at(s, i + 2)) & 192) != 128:
                return false
            i += 3
        elif b >= 240 && b <= 244:
            if i + 3 >= n:
                return false
            if (ord(char_at(s, i + 1)) & 192) != 128 || (ord(char_at(s, i + 2)) & 192) != 128 || (ord(char_at(s, i + 3)) & 192) != 128:
                return false
            i += 4
        else:
            return false
    return true

fn detect(s: str) -> str:
    if len(s) == 0:
        return "empty"
    if is_ascii(s):
        return "ascii"
    if utf8_valid(s):
        return "utf-8"
    return "latin-1"

fn count_non_ascii(s: str) -> i32:
    n = 0
    for i in 0..len(s):
        if ord(char_at(s, i)) >= 128:
            n += 1
    return n

fn looks_binary(s: str) -> bool:
    for i in 0..len(s):
        b = ord(char_at(s, i))
        if b < 9 || (b > 13 && b < 32) || b == 127:
            return true
    return false

fn to_ascii_safe(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        b = ord(c)
        if b >= 128 || (b < 32 && c != "\t" && c != "\n" && c != "\r"):
            out = out + "?"
        else:
            out = out + c
    return out

fn detect_label(s: str) -> str:
    d = detect(s)
    if d == "empty":
        return "empty"
    if d == "ascii":
        return "ASCII"
    if d == "utf-8":
        return "UTF-8"
    return "ISO-8859-1"

fn detect_confidence(s: str) -> f64:
    if len(s) == 0:
        return 0.5
    if looks_binary(s):
        return 0.0
    if is_ascii(s):
        return 1.0
    if utf8_valid(s):
        return 1.0
    return 0.5

fn utf8_sequence_length(b: i32) -> i32:
    if b < 0 || b > 255:
        return -1
    if b < 128:
        return 1
    if b >= 194 && b <= 223:
        return 2
    if b >= 224 && b <= 239:
        return 3
    if b >= 240 && b <= 244:
        return 4
    return -1

fn count_utf8_chars(s: str) -> i32:
    n = 0
    for i in 0..len(s):
        b = ord(char_at(s, i))
        if b < 128 || b >= 194:
            n += 1
    return n

fn remove_non_ascii(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if ord(c) < 128:
            out = out + c
    return out

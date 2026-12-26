// soundex - Soundex phonetic codes for English names
// Ported subset of Python's soundex library.

fn soundex_digit(c: str) -> str:
    u = lower(c)
    if u == "b" || u == "f" || u == "p" || u == "v":
        return "1"
    if u == "c" || u == "g" || u == "j" || u == "k" || u == "q" || u == "s" || u == "x" || u == "z":
        return "2"
    if u == "d" || u == "t":
        return "3"
    if u == "l":
        return "4"
    if u == "m" || u == "n":
        return "5"
    if u == "r":
        return "6"
    return "0"

fn is_hw(u: str) -> bool:
    return u == "H" || u == "W"

fn soundex_code(name: str) -> str:
    out = ""
    prev = ""
    started = false
    for i in 0..len(name):
        u = upper(char_at(name, i))
        if u < "A" || u > "Z":
            continue
        if !started:
            out = u
            started = true
            d = soundex_digit(u)
            if d != "0":
                prev = d
            continue
        d = soundex_digit(u)
        if d == "0":
            if !is_hw(u):
                prev = ""
            continue
        if d != prev && len(out) < 4:
            out = out + d
        prev = d
    if !started:
        return ""
    while len(out) < 4:
        out = out + "0"
    return substr(out, 0, 4)

fn soundex_short(name: str) -> str:
    code = soundex_code(name)
    end = len(code)
    while end > 1 && char_at(code, end - 1) == "0":
        end -= 1
    return substr(code, 0, end)

fn same_soundex(a: str, b: str) -> bool:
    ca = soundex_code(a)
    cb = soundex_code(b)
    return len(ca) > 0 && ca == cb

fn is_soundex_code(code: str) -> bool:
    if len(code) != 4:
        return false
    first = upper(char_at(code, 0))
    if first < "A" || first > "Z":
        return false
    for i in 1..4:
        c = char_at(code, i)
        if c < "0" || c > "9":
            return false
    return true

fn soundex_prefix(name: str, width: i32) -> str:
    if width <= 0:
        return ""
    if width > 4:
        width = 4
    code = soundex_code(name)
    if code == "":
        return ""
    return substr(code, 0, width)

fn soundex_digits(name: str) -> str:
    code = soundex_code(name)
    if code == "":
        return ""
    return substr(code, 1, len(code) - 1)

fn soundex_similarity(a: str, b: str) -> i32:
    ca = soundex_code(a)
    cb = soundex_code(b)
    if ca == "" || cb == "":
        return 0
    n = 0
    for i in 0..4:
        if char_at(ca, i) == char_at(cb, i):
            n += 1
    return n

fn same_soundex_short(a: str, b: str) -> bool:
    ca = soundex_short(a)
    cb = soundex_short(b)
    return len(ca) > 0 && ca == cb

fn soundex_letter(name: str) -> str:
    code = soundex_code(name)
    if code == "":
        return ""
    return substr(code, 0, 1)

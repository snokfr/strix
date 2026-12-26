// string - constants and text helpers from Python's string module.
// Ported subset of Python's string module.

fn ascii_lowercase() -> str:
    return "abcdefghijklmnopqrstuvwxyz"

fn ascii_uppercase() -> str:
    return "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

fn digits() -> str:
    return "0123456789"

fn hexdigits() -> str:
    return "0123456789abcdefABCDEF"

fn punctuation() -> str:
    return "!\"#$%&'()*+,-./:;<=>?@[\\]^_`\{|\}~"

fn capwords(s: str) -> str:
    t = trim(s)
    if len(t) == 0:
        return ""
    out = ""
    start = true
    for i in 0..len(t):
        c = char_at(t, i)
        if c == " ":
            out = out + " "
            start = true
        elif start:
            out = out + upper(c)
            start = false
        else:
            out = out + lower(c)
    return out

fn ascii_letters() -> str:
    return ascii_lowercase() + ascii_uppercase()

fn octdigits() -> str:
    return "01234567"

fn printable() -> str:
    return ascii_letters() + digits() + punctuation() + " "

fn is_ascii(s: str) -> bool:
    for i in 0..len(s):
        if ord(char_at(s, i)) > 127:
            return false
    return true

fn swap_case(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        o = ord(c)
        if o >= 65 && o <= 90:
            out = out + lower(c)
        elif o >= 97 && o <= 122:
            out = out + upper(c)
        else:
            out = out + c
    return out

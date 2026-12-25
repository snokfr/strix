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

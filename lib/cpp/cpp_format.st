// cpp_format - padding and number text formatting
// Ported subset of C++ <format>.

fn pad_left(s: str, width: i32, pad: str) -> str:
    if width <= len(s):
        return s
    p = " "
    if len(pad) > 0:
        p = char_at(pad, 0)
    return repeat(p, width - len(s)) + s

fn pad_right(s: str, width: i32, pad: str) -> str:
    if width <= len(s):
        return s
    p = " "
    if len(pad) > 0:
        p = char_at(pad, 0)
    return s + repeat(p, width - len(s))

fn format_int_width(n: i32, width: i32) -> str:
    return pad_left(str(n), width, " ")

fn thousands_sep(n: i64) -> str:
    neg = false
    v = n
    if v < 0:
        neg = true
        v = -v
    digits = str(v)
    out = ""
    count = 0
    for k in 0..len(digits):
        i = len(digits) - 1 - k
        out = char_at(digits, i) + out
        count += 1
        if count % 3 == 0 && i > 0:
            out = "," + out
    if neg:
        out = "-" + out
    return out

fn binary_text(n: i32) -> str:
    if n == 0:
        return "0"
    v = n
    neg = false
    if v < 0:
        neg = true
        v = -v
    out = ""
    while v > 0:
        out = str(v % 2) + out
        v = v / 2
    if neg:
        out = "-" + out
    return out

fn hex_text(n: i32) -> str:
    if n == 0:
        return "0x0"
    digits = "0123456789ABCDEF"
    v = n
    neg = false
    if v < 0:
        neg = true
        v = -v
    out = ""
    while v > 0:
        out = char_at(digits, v % 16) + out
        v = v / 16
    if neg:
        out = "-" + out
    return "0x" + out

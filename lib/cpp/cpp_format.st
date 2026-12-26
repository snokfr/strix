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

fn octal_text(n: i32) -> str:
    if n == 0:
        return "0"
    v = n
    neg = false
    if v < 0:
        neg = true
        v = -v
    out = ""
    while v > 0:
        out = str(v % 8) + out
        v = v / 8
    if neg:
        return "-" + out
    return out

fn _cf_zero_pad(s: str, width: i32) -> str:
    out = s
    while len(out) < width:
        out = "0" + out
    return out

fn format_float_fixed(x: f64, places: i32) -> str:
    if places < 0:
        places = 0
    if places > 9:
        places = 9
    neg = x < 0.0
    v = x
    if neg:
        v = -v
    mult = i64(pow(10.0, f64(places)))
    scaled = i64(floor(v * f64(mult) + 0.5))
    whole = scaled / mult
    frac = scaled % mult
    sign = ""
    if neg:
        sign = "-"
    if places == 0:
        return sign + str(whole)
    return sign + str(whole) + "." + _cf_zero_pad(str(frac), places)

fn center_text(s: str, width: i32, pad: str) -> str:
    if width <= len(s):
        return s
    p = " "
    if len(pad) > 0:
        p = char_at(pad, 0)
    total = width - len(s)
    left = total / 2
    return repeat(p, left) + s + repeat(p, total - left)

fn digit_count(n: i64) -> i32:
    if n == 0:
        return 1
    v = n
    if v < 0:
        v = -v
    count = 0
    while v > 0:
        count += 1
        v = v / 10
    return count

fn format_bool(b: bool) -> str:
    if b:
        return "true"
    return "false"

fn format_hex_width(n: i32, width: i32) -> str:
    digits = "0123456789ABCDEF"
    v = n
    prefix = "0x"
    if v < 0:
        prefix = "-0x"
        v = -v
    out = ""
    if v == 0:
        out = "0"
    while v > 0:
        out = char_at(digits, v % 16) + out
        v = v / 16
    return prefix + _cf_zero_pad(out, width)

fn is_palindrome_number(n: i64) -> bool:
    if n < 0:
        return false
    orig = n
    rev = i64(0)
    while n > 0:
        rev = rev * 10 + n % 10
        n = n / 10
    return rev == orig

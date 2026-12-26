// cpp_iomanip - decimal text, percent text and simple bar text
// Ported subset of C++ <iomanip>.

fn fixed2(x: f64) -> str:
    neg = x < 0.0
    ax = abs(x)
    scaled = i64(ax * 100.0 + 0.5)
    whole = scaled / 100
    frac = scaled % 100
    fs = str(frac)
    if frac < 10:
        fs = "0" + fs
    out = str(whole) + "." + fs
    if neg:
        out = "-" + out
    return out

fn percent(x: f64) -> str:
    return fixed2(x * 100.0) + "%"

fn fixed_digits(x: f64, digits: i32) -> str:
    d = digits
    if d < 0:
        d = 0
    if d > 9:
        d = 9
    neg = x < 0.0
    ax = abs(x)
    factor = 1.0
    for i in 0..d:
        factor = factor * 10.0
    scaled = i64(ax * factor + 0.5)
    unit = i64(factor)
    whole = scaled / unit
    frac = scaled % unit
    fs = str(frac)
    while len(fs) < d:
        fs = "0" + fs
    out = str(whole)
    if d > 0:
        out = out + "." + fs
    if neg:
        out = "-" + out
    return out

fn bar_text(value: i32, max_value: i32, width: i32) -> str:
    if width <= 0 || max_value <= 0:
        return ""
    v = value
    if v < 0:
        v = 0
    if v > max_value:
        v = max_value
    filled = i32((i64(v) * i64(width)) / i64(max_value))
    return repeat("#", filled) + repeat("-", width - filled)

fn sign_text(x: f64) -> str:
    if x > 0.0:
        return "+"
    if x < 0.0:
        return "-"
    return "0"

fn _base_digits(v: i64, base: i32) -> str:
    digits = "0123456789ABCDEF"
    if v == 0:
        return "0"
    out = ""
    n = v
    while n > 0:
        out = char_at(digits, i32(n % i64(base))) + out
        n = n / i64(base)
    return out

fn pad_zeros(n: i32, width: i32) -> str:
    neg = n < 0
    v = i64(n)
    if v < 0:
        v = -v
    s = str(v)
    if neg:
        s = "-" + s
    while len(s) < width:
        if neg:
            s = "-" + "0" + substr(s, 1, len(s) - 1)
        else:
            s = "0" + s
    return s

fn pad_spaces_left(s: str, width: i32) -> str:
    if len(s) >= width:
        return s
    return repeat(" ", width - len(s)) + s

fn pad_spaces_right(s: str, width: i32) -> str:
    if len(s) >= width:
        return s
    return s + repeat(" ", width - len(s))

fn center_in_width(s: str, width: i32) -> str:
    extra = width - len(s)
    if extra <= 0:
        return s
    left = extra / 2
    return repeat(" ", left) + s + repeat(" ", extra - left)

fn hex_text(n: i32) -> str:
    v = i64(n)
    if v < 0:
        return "-" + _base_digits(-v, 16)
    return _base_digits(v, 16)

fn oct_text(n: i32) -> str:
    v = i64(n)
    if v < 0:
        return "-" + _base_digits(-v, 8)
    return _base_digits(v, 8)

fn binary_text(n: i32) -> str:
    v = i64(n)
    if v < 0:
        return "-" + _base_digits(-v, 2)
    return _base_digits(v, 2)

fn thousands_text(n: i64) -> str:
    if n == 0:
        return "0"
    neg = n < 0
    v = n
    if v < 0:
        v = -v
    out = ""
    while v >= i64(1000):
        part = i32(v % i64(1000))
        ps = str(part)
        while len(ps) < 3:
            ps = "0" + ps
        if len(out) > 0:
            out = ps + "," + out
        else:
            out = ps
        v = v / i64(1000)
    top = str(v)
    if len(out) > 0:
        out = top + "," + out
    else:
        out = top
    if neg:
        return "-" + out
    return out

fn trim_zeros(x: f64) -> str:
    out = fixed_digits(x, 6)
    while ends_with(out, "0"):
        out = substr(out, 0, len(out) - 1)
    if ends_with(out, "."):
        out = substr(out, 0, len(out) - 1)
    if out == "-0":
        return "0"
    return out

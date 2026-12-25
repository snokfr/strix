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

// babel - locale-style number grouping and compact number text
// Ported subset of Python's babel library.

fn group_with(n: i64, sep: str, first_group: i32, rest_group: i32) -> str:
    neg = false
    if n < 0:
        neg = true
        n = -n
    digits = str(n)
    out = ""
    seen = 0
    limit = first_group
    i = len(digits) - 1
    while i >= 0:
        if seen > 0 && seen == limit:
            out = sep + out
            if limit == first_group && first_group != rest_group:
                limit = rest_group
            seen = 0
        out = char_at(digits, i) + out
        seen += 1
        i -= 1
    if neg:
        return "-" + out
    return out

fn group_int(n: i64) -> str:
    return group_with(n, ",", 3, 3)

fn group_indian(n: i64) -> str:
    return group_with(n, ",", 3, 2)

fn format_currency(amount: i64, sym: str) -> str:
    if amount < 0:
        return "-" + sym + group_int(-amount)
    return sym + group_int(amount)

fn parse_grouped(s: str) -> i64:
    neg = false
    total = i64(0)
    for i in 0..len(s):
        c = char_at(s, i)
        if c == "-":
            neg = true
        elif c >= "0" && c <= "9":
            total = total * i64(10) + i64(ord(c) - 48)
    if neg:
        return -total
    return total

fn compact_number(n: i64) -> str:
    neg = false
    v = n
    if v < 0:
        neg = true
        v = -v
    unit = i64(1)
    suffix = ""
    if v >= i64(1000000000):
        unit = i64(1000000000)
        suffix = "B"
    elif v >= i64(1000000):
        unit = i64(1000000)
        suffix = "M"
    elif v >= i64(1000):
        unit = i64(1000)
        suffix = "K"
    whole = v / unit
    frac = (v % unit) * i64(10) / unit
    out = ""
    if neg:
        out = "-"
    if unit == 1 || frac == 0:
        out = out + str(whole)
    else:
        out = out + str(whole) + "." + str(frac)
    return out + suffix

fn group_swiss(n: i64) -> str:
    return group_with(n, "'", 3, 3)

fn percent_text(part: i64, whole: i64) -> str:
    if whole == 0:
        return "0%"
    return str(part * i64(100) / whole) + "%"

fn _pow10(places: i32) -> i64:
    v = i64(1)
    for i in 0..places:
        v = v * i64(10)
    return v

// format_decimal formats a decimal with 0 to 6 fixed fraction digits.
fn format_decimal(value: f64, places: i32) -> str:
    p = places
    if p < 0:
        p = 0
    if p > 6:
        p = 6
    neg = value < 0.0
    factor = _pow10(p)
    scaled = i64(round(abs(value) * f64(factor)))
    whole = scaled / factor
    frac = scaled % factor
    sign = ""
    if neg:
        sign = "-"
    if p == 0:
        return sign + str(whole)
    return sign + str(whole) + "." + pad_start(str(frac), p, "0")

fn parse_compact(s: str) -> i64:
    t = upper(trim(s))
    if len(t) == 0:
        return 0
    last = char_at(t, len(t) - 1)
    factor = i64(1)
    num = t
    if last == "K":
        factor = i64(1000)
        num = substr(t, 0, len(t) - 1)
    elif last == "M":
        factor = i64(1000000)
        num = substr(t, 0, len(t) - 1)
    elif last == "B":
        factor = i64(1000000000)
        num = substr(t, 0, len(t) - 1)
    return i64(parse_float(trim(num)) * f64(factor))

fn ordinal_suffix(n: i32) -> str:
    a = abs(n) % 100
    if a >= 11 && a <= 13:
        return str(n) + "th"
    last = abs(n) % 10
    if last == 1:
        return str(n) + "st"
    if last == 2:
        return str(n) + "nd"
    if last == 3:
        return str(n) + "rd"
    return str(n) + "th"

fn format_currency_text(amount: f64, sym: str) -> str:
    if amount < 0.0:
        return "-" + sym + format_decimal(abs(amount), 2)
    return sym + format_decimal(amount, 2)

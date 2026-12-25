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

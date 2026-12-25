// humanize - make numbers and text friendly for people.
// Ported subset of the humanize package.

fn intcomma(n: i32) -> str:
    neg = false
    v = n
    if v < 0:
        neg = true
        v = -v
    digits = str(v)
    out = ""
    count = 0
    for i in 0..len(digits):
        c = char_at(digits, len(digits) - 1 - i)
        if count > 0 && count % 3 == 0:
            out = "," + out
        out = c + out
        count += 1
    if neg:
        out = "-" + out
    return out

fn intword(n: i32) -> str:
    if n < 0:
        return "minus " + intword(-n)
    if n < 1000:
        return str(n)
    unit = ""
    x10 = 0
    if n >= 1000000000:
        unit = "billion"
        x10 = n / 100000000
    elif n >= 1000000:
        unit = "million"
        x10 = n / 100000
    else:
        unit = "thousand"
        x10 = n / 100
    whole = x10 / 10
    frac = x10 % 10
    if frac == 0:
        return "{whole} {unit}"
    return "{whole}.{frac} {unit}"

fn naturalsize(n: i32) -> str:
    if n < 0:
        return "minus " + naturalsize(-n)
    if n < 1024:
        return "{n} B"
    x = i64(0)
    unit = ""
    if n < 1048576:
        x = i64(n) * 10 / 1024
        unit = "KB"
    elif n < 1073741824:
        x = i64(n) * 10 / 1048576
        unit = "MB"
    else:
        x = i64(n) * 10 / 1073741824
        unit = "GB"
    whole = i32(x / 10)
    frac = i32(x % 10)
    if frac == 0:
        return "{whole} {unit}"
    return "{whole}.{frac} {unit}"

fn ordinal(n: i32) -> str:
    m = n % 100
    if m < 0:
        m = -m
    if m >= 11 && m <= 13:
        return str(n) + "th"
    last = m % 10
    if last == 1:
        return str(n) + "st"
    if last == 2:
        return str(n) + "nd"
    if last == 3:
        return str(n) + "rd"
    return str(n) + "th"

fn truncate_words(s: str, count: i32) -> str:
    if count <= 0:
        return "..."
    n = 0
    in_word = false
    for i in 0..len(s):
        c = char_at(s, i)
        if c == " " || c == "\t" || c == "\n":
            in_word = false
        elif !in_word:
            if n == count:
                return trim(substr(s, 0, i)) + "..."
            n += 1
            in_word = true
    return s

fn oxford_comma(a: str, b: str, c: str) -> str:
    return a + ", " + b + ", and " + c

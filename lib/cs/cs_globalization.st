// cs_globalization - number and word formatting
// Ported subset of .NET System.Globalization formatting helpers.

fn group_digits(n: i32) -> str:
    v: i64 = i64(n)
    neg = v < 0
    if neg:
        v = -v
    digits = str(v)
    out = ""
    i = 0
    while i < len(digits):
        if i > 0 && (len(digits) - i) % 3 == 0:
            out = out + ","
        out = out + char_at(digits, i)
        i += 1
    if neg:
        out = "-" + out
    return out

fn pad_number(n: i32, width: i32) -> str:
    v: i64 = i64(n)
    neg = v < 0
    if neg:
        v = -v
    digits = str(v)
    while len(digits) < width:
        digits = "0" + digits
    if neg:
        return "-" + digits
    return digits

fn format_cents(cents: i64) -> str:
    neg = cents < 0
    v = cents
    if neg:
        v = -v
    whole = v / 100
    frac = i32(v % 100)
    fs = str(frac)
    if frac < 10:
        fs = "0" + fs
    out = "$" + str(whole) + "." + fs
    if neg:
        out = "-" + out
    return out

fn ordinal(n: i32) -> str:
    v = n
    if v < 0:
        v = -v
    last_two = v % 100
    suffix = "th"
    if last_two < 11 || last_two > 13:
        last = v % 10
        if last == 1:
            suffix = "st"
        elif last == 2:
            suffix = "nd"
        elif last == 3:
            suffix = "rd"
    return str(n) + suffix

fn plural_word(n: i32, word: str) -> str:
    if n == 1:
        return word
    if ends_with(word, "s") || ends_with(word, "x") || ends_with(word, "z") || ends_with(word, "ch") || ends_with(word, "sh"):
        return word + "es"
    if ends_with(word, "y") && len(word) > 1:
        prev = char_at(word, len(word) - 2)
        vowel = prev == "a" || prev == "e" || prev == "i" || prev == "o" || prev == "u"
        if !vowel:
            return substr(word, 0, len(word) - 1) + "ies"
    return word + "s"

fn group_digits_i64(n: i64) -> str:
    v = n
    neg = v < 0
    if neg:
        v = -v
    digits = str(v)
    out = ""
    i = 0
    while i < len(digits):
        if i > 0 && (len(digits) - i) % 3 == 0:
            out = out + ","
        out = out + char_at(digits, i)
        i += 1
    if neg:
        out = "-" + out
    return out

fn format_fixed(value: f64, decimals: i32) -> str:
    d = decimals
    if d < 0:
        d = 0
    if d > 6:
        d = 6
    factor = i64(1)
    for i in 0..d:
        factor = factor * 10
    scaled = i64(round(value * f64(factor)))
    neg = scaled < 0
    if neg:
        scaled = -scaled
    whole = scaled / factor
    frac = scaled % factor
    out = str(whole)
    if d > 0:
        fs = str(frac)
        while len(fs) < d:
            fs = "0" + fs
        out = out + "." + fs
    if neg:
        out = "-" + out
    return out

fn format_percent(fraction: f64, decimals: i32) -> str:
    return format_fixed(fraction * 100.0, decimals) + "%"

fn trim_decimal(s: str) -> str:
    t = trim(s)
    if index_of(t, ".") < 0:
        return t
    while ends_with(t, "0"):
        t = substr(t, 0, len(t) - 1)
    if ends_with(t, "."):
        t = substr(t, 0, len(t) - 1)
    return t

fn format_bytes(n: i64) -> str:
    val = f64(n)
    sign = ""
    if val < 0.0:
        sign = "-"
        val = -val
    idx = 0
    while val >= 1000.0 && idx < 4:
        val = val / 1000.0
        idx += 1
    label = "B"
    if idx == 1:
        label = "KB"
    elif idx == 2:
        label = "MB"
    elif idx == 3:
        label = "GB"
    elif idx == 4:
        label = "TB"
    if idx == 0:
        return sign + str(i64(val)) + " " + label
    return sign + trim_decimal(format_fixed(val, 2)) + " " + label

fn format_currency(cents: i64, symbol: str) -> str:
    neg = cents < 0
    v = cents
    if neg:
        v = -v
    whole = v / 100
    frac = i32(v % 100)
    fs = str(frac)
    if frac < 10:
        fs = "0" + fs
    out = symbol + str(whole) + "." + fs
    if neg:
        out = "-" + out
    return out

fn format_list_words(items: str) -> str:
    clean = ""
    n0 = split_count(items, ",")
    for i in 0..n0:
        part = trim(split_get(items, ",", i))
        if part != "":
            if clean != "":
                clean = clean + ","
            clean = clean + part
    if clean == "":
        return ""
    n = split_count(clean, ",")
    if n == 1:
        return clean
    if n == 2:
        return split_get(clean, ",", 0) + " and " + split_get(clean, ",", 1)
    out = ""
    for i in 0..n:
        piece = split_get(clean, ",", i)
        if i == n - 1:
            out = out + ", and " + piece
        elif i > 0:
            out = out + ", " + piece
        else:
            out = out + piece
    return out

fn pluralize_count(n: i32, singular: str, plural: str) -> str:
    if n == 1:
        return str(n) + " " + singular
    return str(n) + " " + plural

fn titlecase_text(s: str) -> str:
    out = ""
    cap = true
    for i in 0..len(s):
        c = char_at(s, i)
        if c == " " || c == "\t" || c == "\n":
            cap = true
            out = out + c
        elif cap:
            out = out + upper(c)
            cap = false
        else:
            out = out + c
    return out

fn initials(name: str) -> str:
    out = ""
    cap = true
    for i in 0..len(name):
        c = char_at(name, i)
        sep = c == " " || c == "\t" || c == "-" || c == "_"
        if sep:
            cap = true
        elif cap:
            out = out + upper(c)
            cap = false
    return out

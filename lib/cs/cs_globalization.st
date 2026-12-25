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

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

fn intcomma64(n: i64) -> str:
    neg = n < 0
    v = n
    if neg:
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

fn intword64(n: i64) -> str:
    if n < 0:
        return "minus " + intword64(-n)
    if n < i64(1000):
        return str(n)
    unit = i64(1000)
    name = "thousand"
    if n >= i64(1000000000000):
        unit = i64(1000000000000)
        name = "trillion"
    elif n >= i64(1000000000):
        unit = i64(1000000000)
        name = "billion"
    elif n >= i64(1000000):
        unit = i64(1000000)
        name = "million"
    x10 = n / (unit / i64(10))
    whole = x10 / i64(10)
    frac = x10 % i64(10)
    if frac == 0:
        return str(whole) + " " + name
    return str(whole) + "." + str(frac) + " " + name

fn apnumber(n: i32) -> str:
    if n >= 1 && n <= 9:
        return split_get("one two three four five six seven eight nine", " ", n - 1)
    return str(n)

fn ordinal_suffix(n: i32) -> str:
    m = n % 100
    if m < 0:
        m = -m
    if m >= 11 && m <= 13:
        return "th"
    last = m % 10
    if last == 1:
        return "st"
    if last == 2:
        return "nd"
    if last == 3:
        return "rd"
    return "th"

fn truncate_chars(s: str, count: i32) -> str:
    if count <= 0:
        return ""
    if len(s) <= count:
        return s
    return substr(s, 0, count) + "..."

fn _h_nonempty_count(list_csv: str) -> i32:
    n = split_count(list_csv, ",")
    count = 0
    for i in 0..n:
        if trim(split_get(list_csv, ",", i)) != "":
            count += 1
    return count

fn join_and(list_csv: str) -> str:
    if trim(list_csv) == "":
        return ""
    total = _h_nonempty_count(list_csv)
    if total == 0:
        return ""
    n = split_count(list_csv, ",")
    out = ""
    seen = 0
    for i in 0..n:
        piece = trim(split_get(list_csv, ",", i))
        if piece == "":
            continue
        seen += 1
        if seen == 1:
            out = piece
        elif seen == total:
            out = out + " and " + piece
        else:
            out = out + ", " + piece
    return out

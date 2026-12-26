// cerberus - validation rules that return readable errors
// Ported subset of Python's cerberus library.

fn only_digits(s: str, start: i32) -> bool:
    if start >= len(s):
        return false
    for i in start..len(s):
        c = char_at(s, i)
        if c < "0" || c > "9":
            return false
    return true

fn is_integer_text(s: str) -> bool:
    t = trim(s)
    if len(t) == 0:
        return false
    if char_at(t, 0) == "+" || char_at(t, 0) == "-":
        return only_digits(t, 1)
    return only_digits(t, 0)

fn is_number_text(s: str) -> bool:
    t = trim(s)
    if len(t) == 0:
        return false
    i = 0
    if char_at(t, 0) == "+" || char_at(t, 0) == "-":
        i = 1
    digits = 0
    dots = 0
    for j in i..len(t):
        c = char_at(t, j)
        if c >= "0" && c <= "9":
            digits += 1
        elif c == "." && dots == 0:
            dots = 1
        else:
            return false
    return digits > 0

fn is_boolean_text(s: str) -> bool:
    t = lower(trim(s))
    return t == "true" || t == "false" || t == "1" || t == "0" || t == "yes" || t == "no"

fn min_length_ok(s: str, n: i32) -> bool:
    return len(s) >= n

fn max_length_ok(s: str, n: i32) -> bool:
    return len(s) <= n

fn validate_kind(kind: str, value: str) -> str:
    k = lower(trim(kind))
    if k == "string":
        if len(value) > 0:
            return "ok"
        return "must be a non-empty string"
    if k == "integer":
        if is_integer_text(value):
            return "ok"
        return "must be an integer"
    if k == "number":
        if is_number_text(value):
            return "ok"
        return "must be a number"
    if k == "boolean":
        if is_boolean_text(value):
            return "ok"
        return "must be true or false"
    return "unknown rule `" + k + "`"

fn error_report(errors: str) -> str:
    n = 0
    first = ""
    start = 0
    for i in 0..len(errors) + 1:
        if i == len(errors) || char_at(errors, i) == "|":
            item = trim(substr(errors, start, i - start))
            if len(item) > 0:
                n += 1
                if len(first) == 0:
                    first = item
            start = i + 1
    if n == 0:
        return "no errors"
    if n == 1:
        return "1 error: " + first
    return str(n) + " errors: " + first

fn _hex_val(c: str) -> i32:
    if c >= "0" && c <= "9":
        return ord(c) - 48
    u = lower(c)
    if u >= "a" && u <= "f":
        return ord(u) - 87
    return -1

fn is_empty_text(s: str) -> bool:
    return len(trim(s)) == 0

fn is_email_text(s: str) -> bool:
    t = trim(s)
    if len(t) == 0 || t != s:
        return false
    ats = 0
    at = -1
    for i in 0..len(t):
        c = char_at(t, i)
        if c == " " || c == "\t" || c == "\n" || c == "\r":
            return false
        if c == "@":
            ats += 1
            at = i
    if ats != 1 || at <= 0 || at >= len(t) - 1:
        return false
    domain = substr(t, at + 1, len(t) - at - 1)
    dot = index_of(domain, ".")
    if dot <= 0 || dot >= len(domain) - 1:
        return false
    if contains(domain, ".."):
        return false
    return true

fn is_url_text(s: str) -> bool:
    t = lower(trim(s))
    rest = ""
    if starts_with(t, "http://"):
        rest = substr(t, 7, len(t) - 7)
    elif starts_with(t, "https://"):
        rest = substr(t, 8, len(t) - 8)
    else:
        return false
    if rest == "" || contains(rest, " "):
        return false
    return contains(rest, ".")

fn is_hex_text(s: str) -> bool:
    t = trim(s)
    if starts_with(t, "0x") || starts_with(t, "0X"):
        t = substr(t, 2, len(t) - 2)
    if len(t) == 0:
        return false
    for i in 0..len(t):
        if _hex_val(char_at(t, i)) < 0:
            return false
    return true

fn is_uuid_text(s: str) -> bool:
    t = trim(s)
    if len(t) != 36:
        return false
    for i in 0..36:
        c = char_at(t, i)
        if i == 8 || i == 13 || i == 18 || i == 23:
            if c != "-":
                return false
        elif _hex_val(c) < 0:
            return false
    return true

fn is_in_range_text(s: str, lo: f64, hi: f64) -> bool:
    if !is_number_text(s):
        return false
    v = parse_float(trim(s))
    return v >= lo && v <= hi

fn is_slug_text(s: str) -> bool:
    if len(s) == 0 || char_at(s, 0) == "-" || char_at(s, len(s) - 1) == "-":
        return false
    if contains(s, "--"):
        return false
    has_alnum = false
    for i in 0..len(s):
        c = char_at(s, i)
        if (c >= "a" && c <= "z") || (c >= "0" && c <= "9"):
            has_alnum = true
        elif c != "-":
            return false
    return has_alnum

fn validate_choice(value: str, choices: str) -> str:
    n = split_count(choices, ",")
    for i in 0..n:
        if trim(split_get(choices, ",", i)) == trim(value):
            return "ok"
    return "must be one of: " + trim(choices)

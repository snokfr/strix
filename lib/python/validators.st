// validators - checks for common text formats
// Ported subset of Python's validators package.

fn is_digit_char(c: str) -> bool:
    o = ord(c)
    return o >= 48 && o <= 57

fn is_alpha_char(c: str) -> bool:
    o = ord(c)
    if o >= 65 && o <= 90:
        return true
    if o >= 97 && o <= 122:
        return true
    return false

fn is_hex_char(c: str) -> bool:
    o = ord(c)
    if o >= 48 && o <= 57:
        return true
    if o >= 65 && o <= 70:
        return true
    if o >= 97 && o <= 102:
        return true
    return false

fn is_email(s: str) -> bool:
    if s == "" || contains(s, " "):
        return false
    at = index_of(s, "@")
    if at <= 0 || at >= len(s) - 3:
        return false
    domain = substr(s, at + 1, len(s) - at - 1)
    if index_of(domain, "@") >= 0:
        return false
    if index_of(domain, ".") < 0 || starts_with(domain, ".") || ends_with(domain, "."):
        return false
    if contains(domain, ".."):
        return false
    return true

fn is_url(s: str) -> bool:
    if contains(s, " "):
        return false
    rest = ""
    if starts_with(s, "http://"):
        rest = substr(s, 7, len(s) - 7)
    elif starts_with(s, "https://"):
        rest = substr(s, 8, len(s) - 8)
    else:
        return false
    if rest == "" || starts_with(rest, "/"):
        return false
    host = rest
    slash = index_of(rest, "/")
    if slash >= 0:
        host = substr(rest, 0, slash)
    return contains(host, ".")

fn is_int_text(s: str) -> bool:
    if s == "":
        return false
    i = 0
    if char_at(s, 0) == "-" || char_at(s, 0) == "+":
        i = 1
    if i >= len(s):
        return false
    for j in i..len(s):
        if !is_digit_char(char_at(s, j)):
            return false
    return true

fn is_float_text(s: str) -> bool:
    if s == "":
        return false
    i = 0
    if char_at(s, 0) == "-" || char_at(s, 0) == "+":
        i = 1
    if i >= len(s):
        return false
    dots = 0
    digits = 0
    for j in i..len(s):
        c = char_at(s, j)
        if c == ".":
            dots += 1
            if dots > 1:
                return false
        elif is_digit_char(c):
            digits += 1
        else:
            return false
    return digits > 0

fn is_hex_text(s: str) -> bool:
    if s == "":
        return false
    i = 0
    if len(s) > 2 && char_at(s, 0) == "0":
        if char_at(s, 1) == "x" || char_at(s, 1) == "X":
            i = 2
    if i >= len(s):
        return false
    for j in i..len(s):
        if !is_hex_char(char_at(s, j)):
            return false
    return true

fn is_alpha(s: str) -> bool:
    if s == "":
        return false
    for i in 0..len(s):
        if !is_alpha_char(char_at(s, i)):
            return false
    return true

fn _is_digits_only(s: str) -> bool:
    if s == "":
        return false
    for i in 0..len(s):
        if !is_digit_char(char_at(s, i)):
            return false
    return true

fn is_ipv4(s: str) -> bool:
    if s == "" || split_count(s, ".") != 4:
        return false
    for i in 0..4:
        p = split_get(s, ".", i)
        if p == "" || len(p) > 3 || !_is_digits_only(p):
            return false
        if len(p) > 1 && char_at(p, 0) == "0":
            return false
        v = parse_int(p)
        if v < 0 || v > 255:
            return false
    return true

fn is_uuid(s: str) -> bool:
    t = lower(trim(s))
    if len(t) != 36:
        return false
    for i in 0..36:
        c = char_at(t, i)
        if i == 8 || i == 13 || i == 18 || i == 23:
            if c != "-":
                return false
        elif !is_hex_char(c):
            return false
    return true

fn is_slug(s: str) -> bool:
    if s == "":
        return false
    if char_at(s, 0) == "-" || ends_with(s, "-"):
        return false
    for i in 0..len(s):
        c = char_at(s, i)
        ok = (c >= "a" && c <= "z") || is_digit_char(c) || c == "-"
        if !ok:
            return false
    return true

fn is_port_text(s: str) -> bool:
    t = trim(s)
    if !is_int_text(t):
        return false
    v = parse_int(t)
    return v >= 0 && v <= 65535

fn is_phone(s: str) -> bool:
    if s == "":
        return false
    digits = 0
    for i in 0..len(s):
        c = char_at(s, i)
        if is_digit_char(c):
            digits += 1
        elif c != "+" && c != "-" && c != " " && c != "(" && c != ")" && c != ".":
            return false
    return digits >= 7 && digits <= 15

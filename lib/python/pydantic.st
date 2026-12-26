// pydantic - small field validation helpers that give a reason text
// Ported subset of Python's pydantic package.

fn field_ok(reason: str) -> str:
    return reason

fn check_required(s: str) -> str:
    if s == "":
        return "field required"
    return ""

fn check_length(s: str, min_len: i32, max_len: i32) -> str:
    if len(s) < min_len:
        return "text is too short"
    if len(s) > max_len:
        return "text is too long"
    return ""

fn check_range(value: i32, low: i32, high: i32) -> str:
    if value < low || value > high:
        return "value out of range"
    return ""

fn check_email(s: str) -> str:
    if s == "" || contains(s, " "):
        return "invalid email"
    at = index_of(s, "@")
    if at <= 0 || at >= len(s) - 3:
        return "invalid email"
    domain = substr(s, at + 1, len(s) - at - 1)
    if index_of(domain, "@") >= 0:
        return "invalid email"
    if index_of(domain, ".") < 0 || starts_with(domain, ".") || ends_with(domain, "."):
        return "invalid email"
    return ""

fn check_url(s: str) -> str:
    if contains(s, " "):
        return "invalid url"
    rest = ""
    if starts_with(s, "http://"):
        rest = substr(s, 7, len(s) - 7)
    elif starts_with(s, "https://"):
        rest = substr(s, 8, len(s) - 8)
    else:
        return "invalid url"
    if rest == "" || starts_with(rest, "/"):
        return "invalid url"
    host = rest
    slash = index_of(rest, "/")
    if slash >= 0:
        host = substr(rest, 0, slash)
    if index_of(host, ".") < 0:
        return "invalid url"
    return ""

// check_ipv4 gives "" for a valid dotted IPv4 address, else "invalid ipv4".
fn check_ipv4(s: str) -> str:
    if len(s) < 7 || len(s) > 15:
        return "invalid ipv4"
    parts = 1
    digits = 0
    val = 0
    for i in 0..len(s):
        c = char_at(s, i)
        if c == ".":
            if digits == 0 || parts >= 4:
                return "invalid ipv4"
            parts += 1
            digits = 0
            val = 0
        else:
            o = ord(c)
            if o < 48 || o > 57:
                return "invalid ipv4"
            if digits == 0 && c == "0" && i + 1 < len(s) && char_at(s, i + 1) != ".":
                return "invalid ipv4"
            digits += 1
            if digits > 3:
                return "invalid ipv4"
            val = val * 10 + (o - 48)
            if val > 255:
                return "invalid ipv4"
    if digits == 0 || parts != 4:
        return "invalid ipv4"
    return ""

fn check_positive(value: i32) -> str:
    if value <= 0:
        return "must be positive"
    return ""

fn check_nonnegative(value: i32) -> str:
    if value < 0:
        return "must not be negative"
    return ""

fn check_alpha(s: str) -> str:
    if len(s) == 0:
        return "invalid text"
    for i in 0..len(s):
        o = ord(char_at(s, i))
        if !((o >= 65 && o <= 90) || (o >= 97 && o <= 122)):
            return "invalid text"
    return ""

fn check_alnum(s: str) -> str:
    if len(s) == 0:
        return "invalid text"
    for i in 0..len(s):
        o = ord(char_at(s, i))
        if !((o >= 65 && o <= 90) || (o >= 97 && o <= 122) || (o >= 48 && o <= 57)):
            return "invalid text"
    return ""

fn _pydantic_leap(y: i32) -> bool:
    return (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

fn _pydantic_month_days(y: i32, m: i32) -> i32:
    if m == 2:
        if _pydantic_leap(y):
            return 29
        return 28
    if m == 4 || m == 6 || m == 9 || m == 11:
        return 30
    return 31

fn check_date(s: str) -> str:
    if len(s) != 10 || char_at(s, 4) != "-" || char_at(s, 7) != "-":
        return "invalid date"
    for i in 0..10:
        if i == 4 || i == 7:
            continue
        c = char_at(s, i)
        if c < "0" || c > "9":
            return "invalid date"
    y = parse_int(substr(s, 0, 4))
    m = parse_int(substr(s, 5, 2))
    d = parse_int(substr(s, 8, 2))
    if y < 1 || m < 1 || m > 12 || d < 1 || d > _pydantic_month_days(y, m):
        return "invalid date"
    return ""

fn _pydantic_hex_char(c: str) -> bool:
    o = ord(c)
    if o >= 48 && o <= 57:
        return true
    if o >= 65 && o <= 70:
        return true
    if o >= 97 && o <= 102:
        return true
    return false

fn check_uuid(s: str) -> str:
    if len(s) != 36:
        return "invalid uuid"
    if char_at(s, 8) != "-" || char_at(s, 13) != "-" || char_at(s, 18) != "-" || char_at(s, 23) != "-":
        return "invalid uuid"
    for i in 0..36:
        if i == 8 || i == 13 || i == 18 || i == 23:
            continue
        if !_pydantic_hex_char(char_at(s, i)):
            return "invalid uuid"
    return ""

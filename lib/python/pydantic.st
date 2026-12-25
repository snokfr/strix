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

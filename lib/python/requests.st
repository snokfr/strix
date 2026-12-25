// requests - offline request text helpers (URLs, headers, status codes)
// Ported subset of Python's requests package.

fn hex_digit(n: i32) -> str:
    digits = "0123456789ABCDEF"
    if n < 0 || n > 15:
        return ""
    return char_at(digits, n)

fn is_safe(c: str) -> bool:
    o = ord(c)
    if o >= 48 && o <= 57:
        return true
    if o >= 65 && o <= 90:
        return true
    if o >= 97 && o <= 122:
        return true
    return c == "-" || c == "_" || c == "." || c == "~" || c == "&" || c == "="

// encode_query prepares query text: spaces become "+", unsafe bytes become %XX,
// and the separators "&" and "=" stay as they are.
fn encode_query(qs: str) -> str:
    out = ""
    for i in 0..len(qs):
        c = char_at(qs, i)
        if c == " ":
            out = out + "+"
        elif is_safe(c):
            out = out + c
        else:
            o = ord(c)
            out = out + "%" + hex_digit(o / 16) + hex_digit(o % 16)
    return out

// header_value reads one header from text lines like "Key: value".
fn header_value(headers: str, name: str) -> str:
    lines = "\n" + headers + "\n"
    needle = "\n" + name + ":"
    i = index_of(lines, needle)
    if i < 0:
        return ""
    start = i + len(needle)
    rest = substr(lines, start, len(lines) - start)
    end = index_of(rest, "\n")
    if end < 0:
        return trim(rest)
    return trim(substr(rest, 0, end))

fn status_class(code: i32) -> str:
    if code >= 100 && code <= 199:
        return "informational"
    if code >= 200 && code <= 299:
        return "success"
    if code >= 300 && code <= 399:
        return "redirect"
    if code >= 400 && code <= 499:
        return "client error"
    if code >= 500 && code <= 599:
        return "server error"
    return "unknown"

fn is_success(code: i32) -> bool:
    return code >= 200 && code <= 299

// join_query adds "?query" or "&query" to a URL.
fn join_query(base: str, query: str) -> str:
    if query == "":
        return base
    if contains(base, "?"):
        return base + "&" + query
    return base + "?" + query

fn has_json_content_type(value: str) -> bool:
    return contains(lower(value), "application/json")

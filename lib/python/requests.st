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

fn _hex_val(c: str) -> i32:
    if c >= "0" && c <= "9":
        return ord(c) - 48
    u = lower(c)
    if u >= "a" && u <= "f":
        return ord(u) - 87
    return -1

fn decode_query(qs: str) -> str:
    out = ""
    i = 0
    while i < len(qs):
        c = char_at(qs, i)
        if c == "+":
            out = out + " "
            i += 1
        elif c == "%" && i + 2 < len(qs):
            h1 = _hex_val(char_at(qs, i + 1))
            h2 = _hex_val(char_at(qs, i + 2))
            if h1 >= 0 && h2 >= 0:
                out = out + chr(h1 * 16 + h2)
                i += 3
            else:
                out = out + c
                i += 1
        else:
            out = out + c
            i += 1
    return out

fn _query_text(query: str) -> str:
    q = trim(query)
    marker = index_of(q, "?")
    if marker >= 0:
        q = substr(q, marker + 1, len(q) - marker - 1)
    hashpos = index_of(q, "#")
    if hashpos >= 0:
        q = substr(q, 0, hashpos)
    return q

fn query_param(query: str, key: str) -> str:
    q = _query_text(query)
    rest = q
    while rest != "":
        amp = index_of(rest, "&")
        entry = rest
        if amp >= 0:
            entry = substr(rest, 0, amp)
            rest = substr(rest, amp + 1, len(rest) - amp - 1)
        else:
            rest = ""
        eq = index_of(entry, "=")
        name = entry
        val = ""
        if eq >= 0:
            name = substr(entry, 0, eq)
            val = substr(entry, eq + 1, len(entry) - eq - 1)
        if decode_query(name) == key:
            return decode_query(val)
    return ""

fn has_query_param(query: str, key: str) -> bool:
    q = _query_text(query)
    rest = q
    while rest != "":
        amp = index_of(rest, "&")
        entry = rest
        if amp >= 0:
            entry = substr(rest, 0, amp)
            rest = substr(rest, amp + 1, len(rest) - amp - 1)
        else:
            rest = ""
        eq = index_of(entry, "=")
        name = entry
        if eq >= 0:
            name = substr(entry, 0, eq)
        if decode_query(name) == key:
            return true
    return false

fn status_text(code: i32) -> str:
    if code == 200:
        return "OK"
    if code == 201:
        return "Created"
    if code == 204:
        return "No Content"
    if code == 301:
        return "Moved Permanently"
    if code == 302:
        return "Found"
    if code == 304:
        return "Not Modified"
    if code == 400:
        return "Bad Request"
    if code == 401:
        return "Unauthorized"
    if code == 403:
        return "Forbidden"
    if code == 404:
        return "Not Found"
    if code == 405:
        return "Method Not Allowed"
    if code == 409:
        return "Conflict"
    if code == 429:
        return "Too Many Requests"
    if code == 500:
        return "Internal Server Error"
    if code == 502:
        return "Bad Gateway"
    if code == 503:
        return "Service Unavailable"
    return "Unknown"

fn is_https_url(url: str) -> bool:
    return starts_with(lower(trim(url)), "https://")

fn url_without_query(url: str) -> str:
    t = trim(url)
    q = index_of(t, "?")
    h = index_of(t, "#")
    cut = -1
    if q >= 0:
        cut = q
    if h >= 0 && (cut < 0 || h < cut):
        cut = h
    if cut < 0:
        return t
    return substr(t, 0, cut)

fn header_count(headers: str) -> i32:
    total = 0
    start = 0
    for i in 0..=len(headers):
        if i == len(headers) || char_at(headers, i) == "\n":
            line = trim(substr(headers, start, i - start))
            if line != "":
                colon = index_of(line, ":")
                if colon > 0 && trim(substr(line, 0, colon)) != "":
                    total += 1
            start = i + 1
    return total

fn normalize_url(url: str) -> str:
    t = trim(url)
    scheme = index_of(t, "://")
    if scheme < 0:
        return t
    start = scheme + 3
    slash = index_of(substr(t, start, len(t) - start), "/")
    end = len(t)
    if slash >= 0:
        end = start + slash
    return lower(substr(t, 0, end)) + substr(t, end, len(t) - end)

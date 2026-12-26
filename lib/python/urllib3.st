// urllib3 - URL splitting and HTTP status text helpers (offline)
// Ported subset of Python's urllib3 package.

fn scheme_of(url: str) -> str:
    i = index_of(url, "://")
    if i <= 0:
        return ""
    return substr(url, 0, i)

fn host_of(url: str) -> str:
    start = 0
    i = index_of(url, "://")
    if i >= 0:
        start = i + 3
    rest = substr(url, start, len(url) - start)
    slash = index_of(rest, "/")
    if slash >= 0:
        rest = substr(rest, 0, slash)
    colon = index_of(rest, ":")
    if colon >= 0:
        rest = substr(rest, 0, colon)
    return rest

fn port_of(url: str, default_port: i32) -> i32:
    start = 0
    i = index_of(url, "://")
    if i >= 0:
        start = i + 3
    rest = substr(url, start, len(url) - start)
    slash = index_of(rest, "/")
    if slash >= 0:
        rest = substr(rest, 0, slash)
    colon = index_of(rest, ":")
    if colon < 0:
        return default_port
    text = substr(rest, colon + 1, len(rest) - colon - 1)
    if text == "" || !is_digits(text):
        return default_port
    return parse_int(text)

fn is_digits(s: str) -> bool:
    if s == "":
        return false
    for i in 0..len(s):
        o = ord(char_at(s, i))
        if o < 48 || o > 57:
            return false
    return true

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

fn is_success(code: i32) -> bool:
    return code >= 200 && code <= 299

fn is_redirect(code: i32) -> bool:
    return code >= 300 && code <= 399

fn _after_authority(url: str) -> str:
    rest = url
    i = index_of(rest, "://")
    if i >= 0:
        rest = substr(rest, i + 3, len(rest) - i - 3)
    slash = index_of(rest, "/")
    if slash >= 0:
        return substr(rest, slash, len(rest) - slash)
    q = index_of(rest, "?")
    h = index_of(rest, "#")
    pos = -1
    if q >= 0:
        pos = q
    if h >= 0 && (pos < 0 || h < pos):
        pos = h
    if pos < 0:
        return ""
    return substr(rest, pos, len(rest) - pos)

// path_of gives the URL path without query or fragment; "" when none.
fn path_of(url: str) -> str:
    tail = _after_authority(url)
    if tail == "" || char_at(tail, 0) != "/":
        return ""
    end = len(tail)
    q = index_of(tail, "?")
    if q >= 0 && q < end:
        end = q
    h = index_of(tail, "#")
    if h >= 0 && h < end:
        end = h
    return substr(tail, 0, end)

// query_of gives the text after the first '?' before any '#'.
fn query_of(url: str) -> str:
    i = index_of(url, "?")
    if i < 0:
        return ""
    rest = substr(url, i + 1, len(url) - i - 1)
    h = index_of(rest, "#")
    if h >= 0:
        rest = substr(rest, 0, h)
    return rest

// fragment_of gives the text after the first '#'.
fn fragment_of(url: str) -> str:
    i = index_of(url, "#")
    if i < 0:
        return ""
    return substr(url, i + 1, len(url) - i - 1)

// query_param reads one query value by key without decoding escapes.
fn query_param(url: str, key: str) -> str:
    q = query_of(url)
    if q == "":
        return ""
    count = split_count(q, "&")
    for i in 0..count:
        part = split_get(q, "&", i)
        eq = index_of(part, "=")
        name = part
        if eq >= 0:
            name = substr(part, 0, eq)
        if name == key:
            if eq < 0:
                return ""
            return substr(part, eq + 1, len(part) - eq - 1)
    return ""

// is_https is true when the URL scheme is https, ignoring case.
fn is_https(url: str) -> bool:
    return lower(scheme_of(url)) == "https"

// status_class gives "2xx" style classes, or "" outside 100..599.
fn status_class(code: i32) -> str:
    if code < 100 || code > 599:
        return ""
    return str(code / 100) + "xx"

// default_port_for gives the common port for http or https, else -1.
fn default_port_for(url: str) -> i32:
    s = lower(scheme_of(url))
    if s == "http":
        return 80
    if s == "https":
        return 443
    return -1

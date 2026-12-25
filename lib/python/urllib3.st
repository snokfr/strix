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

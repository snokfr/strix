// urllib - URL quoting and query string text helpers
// Ported subset of Python's urllib package.

fn hex_digit(n: i32) -> str:
    digits = "0123456789ABCDEF"
    if n < 0 || n > 15:
        return ""
    return char_at(digits, n)

fn hex_val(c: str) -> i32:
    o = ord(c)
    if o >= 48 && o <= 57:
        return o - 48
    if o >= 65 && o <= 70:
        return o - 55
    if o >= 97 && o <= 102:
        return o - 87
    return -1

fn is_unreserved(c: str) -> bool:
    o = ord(c)
    if o >= 48 && o <= 57:
        return true
    if o >= 65 && o <= 90:
        return true
    if o >= 97 && o <= 122:
        return true
    return c == "-" || c == "_" || c == "." || c == "~"

// quote percent-encodes every character except letters, digits, and -_.~
fn quote(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if is_unreserved(c):
            out = out + c
        else:
            o = ord(c)
            out = out + "%" + hex_digit(o / 16) + hex_digit(o % 16)
    return out

// unquote turns %XX escapes back into characters. Bad escapes stay as they are.
fn unquote(s: str) -> str:
    out = ""
    i = 0
    n = len(s)
    while i < n:
        c = char_at(s, i)
        if c == "%" && i + 2 < n:
            h1 = hex_val(char_at(s, i + 1))
            h2 = hex_val(char_at(s, i + 2))
            if h1 >= 0 && h2 >= 0:
                out = out + chr(h1 * 16 + h2)
                i += 3
                continue
        out = out + c
        i += 1
    return out

// quote_plus is quote with spaces written as "+".
fn quote_plus(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if c == " ":
            out = out + "+"
        elif is_unreserved(c):
            out = out + c
        else:
            o = ord(c)
            out = out + "%" + hex_digit(o / 16) + hex_digit(o % 16)
    return out

// query_value finds key in "a=1&b=2" text and gives its decoded value.
fn query_value(qs: str, key: str) -> str:
    wrapped = "&" + qs + "&"
    needle = "&" + key + "="
    i = index_of(wrapped, needle)
    if i < 0:
        return ""
    start = i + len(needle)
    rest = substr(wrapped, start, len(wrapped) - start)
    end = index_of(rest, "&")
    if end < 0:
        return unquote(rest)
    return unquote(substr(rest, 0, end))

// join_url joins a base URL and a path with one "/" between them.
fn join_url(base: str, path: str) -> str:
    if path == "":
        return base
    if starts_with(path, "http://") || starts_with(path, "https://"):
        return path
    if base == "":
        return path
    if ends_with(base, "/") && starts_with(path, "/"):
        return base + substr(path, 1, len(path) - 1)
    if ends_with(base, "/") || starts_with(path, "/"):
        return base + path
    return base + "/" + path

fn quote_path(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if is_unreserved(c) || c == "/":
            out = out + c
        else:
            o = ord(c)
            out = out + "%" + hex_digit(o / 16) + hex_digit(o % 16)
    return out

fn unquote_plus(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if c == "+":
            out = out + " "
        else:
            out = out + c
    return unquote(out)

fn query_keys(qs: str) -> str:
    out = ""
    start = 0
    for i in 0..=len(qs):
        if i == len(qs) || char_at(qs, i) == "&":
            seg = substr(qs, start, i - start)
            start = i + 1
            if trim(seg) == "":
                continue
            eq = index_of(seg, "=")
            key = seg
            if eq >= 0:
                key = substr(seg, 0, eq)
            if key != "":
                if out != "":
                    out += ","
                out += key
    return out

fn query_has(qs: str, key: str) -> bool:
    wrapped = "&" + qs + "&"
    needle = "&" + key + "="
    return index_of(wrapped, needle) >= 0

fn query_count(qs: str) -> i32:
    count = 0
    start = 0
    for i in 0..=len(qs):
        if i == len(qs) || char_at(qs, i) == "&":
            seg = substr(qs, start, i - start)
            start = i + 1
            if trim(seg) != "":
                count += 1
    return count

fn strip_query(url: str) -> str:
    for i in 0..len(url):
        c = char_at(url, i)
        if c == "?" || c == "#":
            return substr(url, 0, i)
    return url

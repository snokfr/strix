// uritools - Split URI strings into scheme, host, port, path, and query
// Ported subset of Python's uritools library.

fn scheme(uri: str) -> str:
    colon = index_of(uri, ":")
    if colon <= 0:
        return ""
    s = substr(uri, 0, colon)
    o = ord(char_at(s, 0))
    if !((o >= 65 && o <= 90) || (o >= 97 && o <= 122)):
        return ""
    for i in 1..len(s):
        o = ord(char_at(s, i))
        ok = (o >= 65 && o <= 90) || (o >= 97 && o <= 122) || (o >= 48 && o <= 57) || o == 43 || o == 45 || o == 46
        if !ok:
            return ""
    return lower(s)

fn after_scheme(uri: str) -> str:
    s = scheme(uri)
    if s == "":
        return uri
    rest = substr(uri, len(s) + 1, len(uri) - len(s) - 1)
    if starts_with(rest, "//"):
        return substr(rest, 2, len(rest) - 2)
    return rest

fn authority(uri: str) -> str:
    rest = after_scheme(uri)
    end = len(rest)
    for i in 0..len(rest):
        c = char_at(rest, i)
        if c == "/" || c == "?" || c == "#":
            end = i
            break
    return substr(rest, 0, end)

fn host(uri: str) -> str:
    auth = authority(uri)
    at = len(auth) - 1 - index_of(reverse(auth), "@")
    if at >= 0 && at < len(auth):
        auth = substr(auth, at + 1, len(auth) - at - 1)
    if starts_with(auth, "["):
        end = index_of(auth, "]")
        if end < 0:
            return ""
        return lower(substr(auth, 1, end - 1))
    colon = index_of(auth, ":")
    if colon >= 0:
        auth = substr(auth, 0, colon)
    return lower(auth)

fn port(uri: str) -> i32:
    auth = authority(uri)
    at = len(auth) - 1 - index_of(reverse(auth), "@")
    if at >= 0 && at < len(auth):
        auth = substr(auth, at + 1, len(auth) - at - 1)
    if starts_with(auth, "["):
        end = index_of(auth, "]")
        if end < 0 || end + 1 >= len(auth) || char_at(auth, end + 1) != ":":
            return 0
        return parse_int(substr(auth, end + 2, len(auth) - end - 2))
    colon = index_of(auth, ":")
    if colon < 0:
        return 0
    return parse_int(substr(auth, colon + 1, len(auth) - colon - 1))

fn without_query(uri: str) -> str:
    end = len(uri)
    for i in 0..len(uri):
        c = char_at(uri, i)
        if c == "?" || c == "#":
            end = i
            break
    return substr(uri, 0, end)

fn path(uri: str) -> str:
    s = without_query(uri)
    sc = scheme(uri)
    if sc != "":
        prefix = len(sc) + 3
        if len(s) > prefix && starts_with(substr(s, len(sc) + 1, 2), "//"):
            rest = substr(s, prefix, len(s) - prefix)
            slash = index_of(rest, "/")
            if slash < 0:
                return ""
            return substr(rest, slash, len(rest) - slash)
    slash = index_of(s, "/")
    if slash < 0:
        return ""
    return substr(s, slash, len(s) - slash)

fn query(uri: str) -> str:
    q = index_of(uri, "?")
    if q < 0:
        return ""
    rest = substr(uri, q + 1, len(uri) - q - 1)
    hash = index_of(rest, "#")
    if hash >= 0:
        rest = substr(rest, 0, hash)
    return rest

fn query_param(uri: str, key: str) -> str:
    q = query(uri)
    if q == "":
        return ""
    start = 0
    for i in 0..=len(q):
        at_end = i == len(q)
        if at_end || char_at(q, i) == "&":
            pair = substr(q, start, i - start)
            eq = index_of(pair, "=")
            k = pair
            v = ""
            if eq >= 0:
                k = substr(pair, 0, eq)
                v = substr(pair, eq + 1, len(pair) - eq - 1)
            if k == key:
                return v
            start = i + 1
    return ""

fn is_absolute(uri: str) -> bool:
    return scheme(uri) != ""

fn path_segments(uri: str) -> i32:
    p = path(uri)
    if p == "" || p == "/":
        return 0
    count = 0
    start = 0
    for i in 0..=len(p):
        at_end = i == len(p)
        if at_end || char_at(p, i) == "/":
            if i > start:
                count += 1
            start = i + 1
    return count

fn is_https(uri: str) -> bool:
    return scheme(uri) == "https"

fn default_port(uri: str) -> i32:
    p = port(uri)
    if p > 0:
        return p
    s = scheme(uri)
    if s == "http":
        return 80
    if s == "https":
        return 443
    if s == "ftp":
        return 21
    if s == "ssh":
        return 22
    return 0

fn fragment(uri: str) -> str:
    at = index_of(uri, "#")
    if at < 0:
        return ""
    return substr(uri, at + 1, len(uri) - at - 1)

fn without_fragment(uri: str) -> str:
    at = index_of(uri, "#")
    if at < 0:
        return uri
    return substr(uri, 0, at)

fn host_without_www(uri: str) -> str:
    h = host(uri)
    if starts_with(h, "www."):
        return substr(h, 4, len(h) - 4)
    return h

fn is_localhost(uri: str) -> bool:
    h = host(uri)
    return h == "localhost" || h == "127.0.0.1" || h == "::1"

fn add_query_param(uri: str, key: str, value: str) -> str:
    if key == "":
        return uri
    frag = ""
    base = uri
    at = index_of(base, "#")
    if at >= 0:
        frag = substr(base, at, len(base) - at)
        base = substr(base, 0, at)
    sep = "?"
    if contains(base, "?"):
        sep = "&"
    return base + sep + key + "=" + value + frag

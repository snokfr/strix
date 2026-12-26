// yarl - Build and change URL strings from parts
// Ported subset of Python's yarl library.

fn build_url(scheme: str, hostname: str, path: str) -> str:
    sc = lower(trim(scheme))
    h = lower(trim(hostname))
    if sc == "" || h == "":
        return ""
    p = path
    if p != "" && !starts_with(p, "/"):
        p = "/" + p
    return sc + "://" + h + p

fn is_https(url: str) -> bool:
    return starts_with(lower(trim(url)), "https://")

fn strip_query(url: str) -> str:
    t = trim(url)
    end = len(t)
    for i in 0..len(t):
        c = char_at(t, i)
        if c == "?" || c == "#":
            end = i
            break
    return substr(t, 0, end)

fn join_url(base: str, part: str) -> str:
    b = strip_query(base)
    if ends_with(b, "/"):
        b = substr(b, 0, len(b) - 1)
    p = trim(part)
    while starts_with(p, "/"):
        p = substr(p, 1, len(p) - 1)
    if p == "":
        return b
    return b + "/" + p

fn encode_component(s: str) -> str:
    hexs = "0123456789ABCDEF"
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        o = ord(c)
        keep = (o >= 65 && o <= 90) || (o >= 97 && o <= 122) || (o >= 48 && o <= 57)
        if keep || c == "-" || c == "_" || c == "." || c == "~":
            out += c
        else:
            out += "%" + char_at(hexs, o / 16) + char_at(hexs, o % 16)
    return out

fn add_query(url: str, key: str, value: str) -> str:
    base = trim(url)
    frag = ""
    h = index_of(base, "#")
    if h >= 0:
        frag = substr(base, h, len(base) - h)
        base = substr(base, 0, h)
    sep = "?"
    if contains(base, "?"):
        sep = "&"
    return base + sep + encode_component(key) + "=" + encode_component(value) + frag

fn parse_host(url: str) -> str:
    t = trim(url)
    start = index_of(t, "://")
    if start >= 0:
        t = substr(t, start + 3, len(t) - start - 3)
    if starts_with(t, "//"):
        t = substr(t, 2, len(t) - 2)
    end = len(t)
    for i in 0..len(t):
        c = char_at(t, i)
        if c == "/" || c == "?" || c == "#" || c == ":":
            end = i
            break
    h = substr(t, 0, end)
    at = len(h) - 1 - index_of(reverse(h), "@")
    if at >= 0 && at < len(h):
        h = substr(h, at + 1, len(h) - at - 1)
    return lower(h)

fn parse_scheme(url: str) -> str:
    t = trim(url)
    at = index_of(t, "://")
    if at <= 0:
        return ""
    s = lower(substr(t, 0, at))
    for i in 0..len(s):
        c = char_at(s, i)
        o = ord(c)
        if i == 0:
            if o < 97 || o > 122:
                return ""
        elif !((o >= 97 && o <= 122) || (o >= 48 && o <= 57) || c == "+" || c == "-" || c == "."):
            return ""
    return s

fn parse_port(url: str) -> i32:
    t = trim(url)
    after = index_of(t, "://")
    if after >= 0:
        t = substr(t, after + 3, len(t) - after - 3)
    elif starts_with(t, "//"):
        t = substr(t, 2, len(t) - 2)
    end = len(t)
    for i in 0..len(t):
        c = char_at(t, i)
        if c == "/" || c == "?" || c == "#":
            end = i
            break
    auth = substr(t, 0, end)
    at = len(auth) - 1 - index_of(reverse(auth), "@")
    if at >= 0 && at < len(auth):
        auth = substr(auth, at + 1, len(auth) - at - 1)
    if starts_with(auth, "["):
        close = index_of(auth, "]")
        if close < 0 || close + 1 >= len(auth) || char_at(auth, close + 1) != ":":
            return 0
        return parse_int(substr(auth, close + 2, len(auth) - close - 2))
    colon = index_of(auth, ":")
    if colon < 0:
        return 0
    return parse_int(substr(auth, colon + 1, len(auth) - colon - 1))

fn parse_path(url: str) -> str:
    t = trim(url)
    base = t
    after = index_of(t, "://")
    if after >= 0:
        base = substr(t, after + 3, len(t) - after - 3)
    elif starts_with(t, "//"):
        base = substr(t, 2, len(t) - 2)
    slash = index_of(base, "/")
    if slash < 0:
        return ""
    raw = substr(base, slash, len(base) - slash)
    end = len(raw)
    for i in 0..len(raw):
        c = char_at(raw, i)
        if c == "?" || c == "#":
            end = i
            break
    return substr(raw, 0, end)

fn parse_query(url: str) -> str:
    t = trim(url)
    q = index_of(t, "?")
    if q < 0:
        return ""
    rest = substr(t, q + 1, len(t) - q - 1)
    h = index_of(rest, "#")
    if h >= 0:
        rest = substr(rest, 0, h)
    return rest

fn get_query(url: str, key: str) -> str:
    q = parse_query(url)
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

fn is_http(url: str) -> bool:
    return starts_with(lower(trim(url)), "http://")

fn build_url_with_port(scheme: str, hostname: str, port: i32, path: str) -> str:
    sc = lower(trim(scheme))
    h = lower(trim(hostname))
    if sc == "" || h == "":
        return ""
    p = path
    if p != "" && !starts_with(p, "/"):
        p = "/" + p
    if port <= 0:
        return sc + "://" + h + p
    return sc + "://" + h + ":" + str(port) + p

fn strip_fragment(url: str) -> str:
    t = trim(url)
    h = index_of(t, "#")
    if h < 0:
        return t
    return substr(t, 0, h)

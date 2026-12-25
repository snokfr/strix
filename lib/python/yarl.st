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

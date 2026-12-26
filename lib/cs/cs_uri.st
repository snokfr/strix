// cs_uri - URI text helpers
// Ported subset of .NET Uri parsing (text only, no network access).

fn last_slash(s: str) -> i32:
    pos = -1
    i = 0
    while i < len(s):
        c = char_at(s, i)
        if c == "/" || c == "\\":
            pos = i
        i += 1
    return pos

fn scheme_of(s: str) -> str:
    sep = index_of(s, "://")
    if sep <= 0:
        return ""
    return lower(substr(s, 0, sep))

fn is_absolute_uri(s: str) -> bool:
    sep = index_of(s, "://")
    if sep <= 0:
        return false
    first = char_at(s, 0)
    return (first >= "a" && first <= "z") || (first >= "A" && first <= "Z")

fn is_https(s: str) -> bool:
    return scheme_of(s) == "https"

fn file_name_of(s: str) -> str:
    p = last_slash(s)
    if p < 0:
        return s
    return substr(s, p + 1, len(s) - p - 1)

fn extension_of(s: str) -> str:
    p = last_slash(s)
    dot = -1
    i = p + 1
    while i < len(s):
        if char_at(s, i) == ".":
            dot = i
        i += 1
    if dot < 0:
        return ""
    return substr(s, dot, len(s) - dot)

fn host_of(s: str) -> str:
    sep = index_of(s, "://")
    start = 0
    if sep >= 0:
        start = sep + 3
    rest = substr(s, start, len(s) - start)
    end = len(rest)
    slash = index_of(rest, "/")
    if slash >= 0:
        end = slash
    return substr(rest, 0, end)

fn query_of(s: str) -> str:
    q = index_of(s, "?")
    if q < 0:
        return ""
    rest = substr(s, q + 1, len(s) - q - 1)
    h = index_of(rest, "#")
    if h >= 0:
        rest = substr(rest, 0, h)
    return rest

fn fragment_of(s: str) -> str:
    h = index_of(s, "#")
    if h < 0:
        return ""
    return substr(s, h + 1, len(s) - h - 1)

fn path_of(s: str) -> str:
    start = 0
    sep = index_of(s, "://")
    if sep >= 0:
        rest_start = sep + 3
        slash = index_of(substr(s, rest_start, len(s) - rest_start), "/")
        if slash < 0:
            return ""
        start = rest_start + slash
    elif len(s) == 0 || char_at(s, 0) != "/":
        return ""
    end = len(s)
    for i in start..len(s):
        c = char_at(s, i)
        if c == "?" || c == "#":
            end = i
            break
    return substr(s, start, end - start)

fn query_param(s: str, key: str) -> str:
    q = query_of(s)
    if q == "" || key == "":
        return ""
    start = 0
    for i in 0..len(q) + 1:
        if i == len(q) || char_at(q, i) == "&":
            part = substr(q, start, i - start)
            eq = index_of(part, "=")
            if eq > 0 && substr(part, 0, eq) == key:
                return substr(part, eq + 1, len(part) - eq - 1)
            start = i + 1
    return ""

fn strip_query(s: str) -> str:
    for i in 0..len(s):
        c = char_at(s, i)
        if c == "?" || c == "#":
            return substr(s, 0, i)
    return s

fn same_host(a: str, b: str) -> bool:
    if !is_absolute_uri(a) || !is_absolute_uri(b):
        return false
    ha = lower(host_of(a))
    hb = lower(host_of(b))
    return ha != "" && ha == hb

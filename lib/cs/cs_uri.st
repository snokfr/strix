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

// pathvalidate - Check and clean file names and relative paths
// Ported subset of Python's pathvalidate package.

fn bad_name_char(c: str) -> bool:
    o = ord(c)
    if o < 32:
        return true
    if c == "<" || c == ">" || c == ":" || c == "\"" || c == "/" || c == "\\" || c == "|" || c == "?" || c == "*":
        return true
    return false

fn is_valid_filename(name: str) -> bool:
    if name == "" || name == "." || name == "..":
        return false
    if len(name) > 255:
        return false
    for i in 0..len(name):
        if bad_name_char(char_at(name, i)):
            return false
    if ends_with(name, " ") || ends_with(name, "."):
        return false
    return true

fn sanitize_filename(name: str) -> str:
    out = ""
    for i in 0..len(name):
        c = char_at(name, i)
        if bad_name_char(c):
            out += "_"
        else:
            out += c
    while ends_with(out, " ") || ends_with(out, "."):
        out = substr(out, 0, len(out) - 1)
    if out == "" || out == "." || out == "..":
        return "_"
    return out

fn is_valid_extension(ext: str) -> bool:
    e = ext
    if starts_with(e, "."):
        e = substr(e, 1, len(e) - 1)
    if len(e) == 0 || len(e) > 16:
        return false
    for i in 0..len(e):
        o = ord(char_at(e, i))
        ok = (o >= 65 && o <= 90) || (o >= 97 && o <= 122) || (o >= 48 && o <= 57)
        if !ok:
            return false
    return true

fn ensure_extension(name: str, ext: str) -> str:
    e = trim(ext)
    while starts_with(e, "."):
        e = substr(e, 1, len(e) - 1)
    if e == "" || !is_valid_extension(e):
        return name
    if ends_with(lower(name), "." + lower(e)):
        return name
    return name + "." + e

fn strip_extension(name: str) -> str:
    dot = len(name) - 1 - index_of(reverse(name), ".")
    slash = len(name) - 1 - index_of(reverse(name), "/")
    if dot <= 0 || dot < slash:
        return name
    return substr(name, 0, dot)

fn is_safe_relative_path(path: str) -> bool:
    if path == "" || starts_with(path, "/") || starts_with(path, "\\"):
        return false
    if len(path) >= 2 && char_at(path, 1) == ":":
        return false
    // No ".." path segment.
    start = 0
    for i in 0..=len(path):
        at_end = i == len(path)
        sep = path != "" && (at_end || char_at(path, i) == "/" || char_at(path, i) == "\\")
        if sep:
            seg = substr(path, start, i - start)
            if seg == "..":
                return false
            start = i + 1
    return true

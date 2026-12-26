// cs_path - file path text helpers
// Ported subset of .NET System.IO.Path (handles `/` and `\` separators).

fn last_separator(path: str) -> i32:
    pos = -1
    i = 0
    while i < len(path):
        c = char_at(path, i)
        if c == "/" || c == "\\":
            pos = i
        i += 1
    return pos

fn file_name(path: str) -> str:
    p = last_separator(path)
    if p < 0:
        return path
    return substr(path, p + 1, len(path) - p - 1)

fn dir_name(path: str) -> str:
    p = last_separator(path)
    if p < 0:
        return ""
    if p == 0:
        return "/"
    return substr(path, 0, p)

fn extension(path: str) -> str:
    p = last_separator(path)
    dot = -1
    i = p + 1
    while i < len(path):
        if char_at(path, i) == ".":
            dot = i
        i += 1
    if dot < 0:
        return ""
    return substr(path, dot, len(path) - dot)

fn file_stem(path: str) -> str:
    name = file_name(path)
    ext = extension(path)
    if len(ext) == 0:
        return name
    return substr(name, 0, len(name) - len(ext))

fn join2(a: str, b: str) -> str:
    if len(a) == 0:
        return b
    if ends_with(a, "/") || ends_with(a, "\\"):
        return a + b
    return a + "/" + b

fn is_absolute_path(path: str) -> bool:
    if path == "":
        return false
    c = char_at(path, 0)
    if c == "/" || c == "\\":
        return true
    if len(path) >= 2 && char_at(path, 1) == ":":
        d = char_at(path, 0)
        return (d >= "A" && d <= "Z") || (d >= "a" && d <= "z")
    return false

fn has_extension(path: str) -> bool:
    return extension(path) != ""

fn replace_extension(path: str, new_ext: str) -> str:
    ext = new_ext
    if ext != "" && char_at(ext, 0) != ".":
        ext = "." + ext
    stem = file_stem(path)
    if stem == "":
        return path
    folder = dir_name(path)
    return join2(folder, stem + ext)

fn strip_trailing_separator(path: str) -> str:
    end = len(path)
    while end > 0 && (char_at(path, end - 1) == "/" || char_at(path, end - 1) == "\\"):
        end -= 1
    if end == 0:
        if len(path) > 0:
            return substr(path, 0, 1)
        return path
    return substr(path, 0, end)

fn extension_lower(path: str) -> str:
    return lower(extension(path))

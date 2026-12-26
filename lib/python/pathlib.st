// pathlib - path text helpers (file name, folder, extension, join)
// Ported subset of Python's pathlib module: names, folders, extensions,
// suffix changes, slash style, and hidden-name checks.

fn is_sep(c: str) -> bool:
    return c == "/" || c == "\\"

// basename gives the last part of a path.
fn basename(path: str) -> str:
    end = len(path)
    while end > 0 && is_sep(char_at(path, end - 1)):
        end -= 1
    if end == 0:
        return ""
    start = end
    while start > 0 && !is_sep(char_at(path, start - 1)):
        start -= 1
    return substr(path, start, end - start)

// dirname gives the folder part of a path.
fn dirname(path: str) -> str:
    end = len(path)
    while end > 0 && is_sep(char_at(path, end - 1)):
        end -= 1
    while end > 0 && !is_sep(char_at(path, end - 1)):
        end -= 1
    while end > 0 && is_sep(char_at(path, end - 1)):
        end -= 1
    if end == 0:
        if len(path) > 0 && is_sep(char_at(path, 0)):
            return "/"
        return ""
    return substr(path, 0, end)

fn dot_index(base: str) -> i32:
    i = len(base) - 1
    while i > 0:
        if char_at(base, i) == ".":
            return i
        i -= 1
    return -1

// extension gives the suffix with its dot, like ".txt". It gives "" if none.
fn extension(path: str) -> str:
    base = basename(path)
    i = dot_index(base)
    if i <= 0:
        return ""
    return substr(base, i, len(base) - i)

fn stem(path: str) -> str:
    base = basename(path)
    i = dot_index(base)
    if i <= 0:
        return base
    return substr(base, 0, i)

// join joins two path parts with "/".
fn join(a: str, b: str) -> str:
    if a == "":
        return b
    if b == "":
        return a
    if is_absolute(b):
        return b
    if is_sep(char_at(a, len(a) - 1)):
        return a + b
    return a + "/" + b

fn is_absolute(path: str) -> bool:
    if path == "":
        return false
    if is_sep(char_at(path, 0)):
        return true
    if len(path) >= 2 && char_at(path, 1) == ":":
        return true
    return false

// with_suffix replaces the extension with suffix ("txt" gets a leading dot;
// an empty suffix removes the extension).
fn with_suffix(path: str, suffix: str) -> str:
    base = basename(path)
    if base == "":
        return path
    folder = dirname(path)
    ext = suffix
    if ext != "" && char_at(ext, 0) != ".":
        ext = "." + ext
    return join(folder, stem(base) + ext)

// as_posix turns backslashes into forward slashes.
fn as_posix(path: str) -> str:
    return replace(path, "\\", "/")

// is_hidden reports whether the last path part starts with a dot.
fn is_hidden(path: str) -> bool:
    base = basename(path)
    return len(base) > 0 && char_at(base, 0) == "." && base != "." && base != ".."

// part_count counts the non-empty path segments.
fn part_count(path: str) -> i32:
    total = 0
    in_part = false
    for i in 0..len(path):
        if is_sep(char_at(path, i)):
            in_part = false
        else:
            if !in_part:
                total += 1
            in_part = true
    return total

// change_folder keeps the file name and puts it in folder.
fn change_folder(path: str, folder: str) -> str:
    base = basename(path)
    if base == "":
        return folder
    return join(folder, base)

fn has_extension(path: str) -> bool:
    return extension(path) != ""

fn is_root(path: str) -> bool:
    if path == "" || !is_absolute(path):
        return false
    if basename(path) == "":
        return true
    if len(path) == 2 && char_at(path, 1) == ":":
        return true
    return len(path) == 3 && char_at(path, 1) == ":" && is_sep(char_at(path, 2))

fn add_suffix_if_missing(path: str, suffix: str) -> str:
    if has_extension(path) || suffix == "":
        return path
    return with_suffix(path, suffix)

fn sanitize_name(name: str) -> str:
    out = ""
    for i in 0..len(name):
        c = char_at(name, i)
        if is_sep(c):
            out = out + "_"
        else:
            out = out + c
    if out == "":
        return "_"
    return out

fn is_under(folder: str, path: str) -> bool:
    f = as_posix(folder)
    p = as_posix(path)
    if f == "":
        return p != ""
    if !ends_with(f, "/"):
        f = f + "/"
    if p == f:
        return false
    return starts_with(p, f)

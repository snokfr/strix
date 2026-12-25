// pathlib - path text helpers (file name, folder, extension, join)
// Ported subset of Python's pathlib module.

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

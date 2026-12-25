// posixpath - POSIX-style path text helpers
// Ported subset of Python's posixpath module.

fn is_absolute(path: str) -> bool:
    return len(path) > 0 && char_at(path, 0) == "/"

// normalize collapses repeated "/" and removes a trailing "/".
fn normalize(path: str) -> str:
    if path == "":
        return "."
    out = ""
    prev_slash = false
    for i in 0..len(path):
        c = char_at(path, i)
        if c == "/":
            if !prev_slash:
                out = out + c
            prev_slash = true
        else:
            out = out + c
            prev_slash = false
    if len(out) > 1 && ends_with(out, "/"):
        out = substr(out, 0, len(out) - 1)
    return out

// split_ext gives "base|ext" where ext includes the dot.
fn split_ext(path: str) -> str:
    base = path
    start = 0
    for i in 0..len(path):
        if char_at(path, i) == "/":
            start = i + 1
    base = substr(path, start, len(path) - start)
    dot = -1
    for i in 0..len(base):
        if char_at(base, i) == "." && i > 0:
            dot = i
    if dot < 0:
        return path + "|"
    cut = start + dot
    return substr(path, 0, cut) + "|" + substr(path, cut, len(path) - cut)

// common_prefix gives the shared starting text of two paths.
fn common_prefix(a: str, b: str) -> str:
    n = len(a)
    if len(b) < n:
        n = len(b)
    i = 0
    while i < n && char_at(a, i) == char_at(b, i):
        i += 1
    return substr(a, 0, i)

// parts_count counts the non-empty parts of a path.
fn parts_count(path: str) -> i32:
    count = 0
    in_part = false
    for i in 0..len(path):
        if char_at(path, i) == "/":
            in_part = false
        else:
            if !in_part:
                count += 1
            in_part = true
    return count

// strip_trailing removes trailing "/" characters, keeping a single "/".
fn strip_trailing(path: str) -> str:
    n = len(path)
    while n > 1 && char_at(path, n - 1) == "/":
        n -= 1
    return substr(path, 0, n)

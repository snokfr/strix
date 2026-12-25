// fnmatch - file name matching with "*" and "?"
// Ported subset of Python's fnmatch module.

fn match_at(name: str, ni: i32, pattern: str, pi: i32) -> bool:
    if pi >= len(pattern):
        return ni >= len(name)
    pc = char_at(pattern, pi)
    if pc == "*":
        while pi < len(pattern) && char_at(pattern, pi) == "*":
            pi += 1
        if pi >= len(pattern):
            return true
        j = ni
        while j <= len(name):
            if match_at(name, j, pattern, pi):
                return true
            j += 1
        return false
    if ni >= len(name):
        return false
    if pc == "?" || pc == char_at(name, ni):
        return match_at(name, ni + 1, pattern, pi + 1)
    return false

// match checks whether name fits pattern ("*" is any text, "?" is one char).
fn match(name: str, pattern: str) -> bool:
    return match_at(name, 0, pattern, 0)

fn match_casefold(name: str, pattern: str) -> bool:
    return match(lower(name), lower(pattern))

// filter_match picks matching names from comma-separated text.
fn filter_match(names: str, pattern: str) -> str:
    s = names + ","
    out = ""
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == ",":
            part = trim(substr(s, start, i - start))
            if part != "" && match(part, pattern):
                if out != "":
                    out = out + ","
                out = out + part
            start = i + 1
    return out

fn has_wildcard(pattern: str) -> bool:
    return contains(pattern, "*") || contains(pattern, "?")

// match_ext checks a file name against an extension, with or without its dot.
fn match_ext(filename: str, ext: str) -> bool:
    e = ext
    if starts_with(e, "."):
        e = substr(e, 1, len(e) - 1)
    if e == "":
        return false
    i = len(filename) - 1
    while i > 0:
        if char_at(filename, i) == ".":
            return lower(substr(filename, i + 1, len(filename) - i - 1)) == lower(e)
        i -= 1
    return false

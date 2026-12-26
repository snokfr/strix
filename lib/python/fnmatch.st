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

fn match_any(name: str, patterns: str) -> bool:
    n = split_count(patterns, ",")
    for i in 0..n:
        p = trim(split_get(patterns, ",", i))
        if p != "" && match(name, p):
            return true
    return false

fn count_match(names: str, pattern: str) -> i32:
    total = 0
    s = names + ","
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == ",":
            part = trim(substr(s, start, i - start))
            if part != "" && match(part, pattern):
                total += 1
            start = i + 1
    return total

fn filter_no_match(names: str, pattern: str) -> str:
    s = names + ","
    out = ""
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == ",":
            part = trim(substr(s, start, i - start))
            if part != "" && !match(part, pattern):
                if out != "":
                    out = out + ","
                out = out + part
            start = i + 1
    return out

fn filter_match_ci(names: str, pattern: str) -> str:
    s = names + ","
    out = ""
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == ",":
            part = trim(substr(s, start, i - start))
            if part != "" && match_casefold(part, pattern):
                if out != "":
                    out = out + ","
                out = out + part
            start = i + 1
    return out

fn pattern_prefix(pattern: str) -> str:
    star = index_of(pattern, "*")
    q = index_of(pattern, "?")
    cut = -1
    if star >= 0:
        cut = star
    if q >= 0 && (cut < 0 || q < cut):
        cut = q
    if cut < 0:
        return pattern
    return substr(pattern, 0, cut)

fn pattern_extension(pattern: str) -> str:
    i = len(pattern) - 1
    while i >= 0:
        c = char_at(pattern, i)
        if c == ".":
            suffix = substr(pattern, i + 1, len(pattern) - i - 1)
            if suffix == "" || contains(suffix, "*") || contains(suffix, "?") || contains(suffix, "/"):
                return ""
            return suffix
        if c == "*" || c == "?" || c == "/":
            return ""
        i -= 1
    return ""

fn filter_ext(names: str, ext: str) -> str:
    s = names + ","
    out = ""
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == ",":
            part = trim(substr(s, start, i - start))
            if part != "" && match_ext(part, ext):
                if out != "":
                    out = out + ","
                out = out + part
            start = i + 1
    return out

fn has_match(names: str, pattern: str) -> bool:
    return count_match(names, pattern) > 0

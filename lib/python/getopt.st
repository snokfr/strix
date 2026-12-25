// getopt - tiny command-line string helpers (Python getopt-inspired subset)
// Ported subset of Python's getopt module.

fn is_space(c: str) -> bool:
    return c == " " || c == "\t" || c == "\n"

fn normalize_args(args: str) -> str:
    out = ""
    for i in 0..len(args):
        c = char_at(args, i)
        if is_space(c):
            if len(out) > 0 && !ends_with(out, " "):
                out = out + " "
        else:
            out = out + c
    return trim(out)

fn find_flag(args: str, flag: str) -> bool:
    norm = normalize_args(args)
    padded = " " + norm + " "
    return contains(padded, " " + flag + " ")

fn has_option(args: str, name: str) -> bool:
    norm = normalize_args(args)
    padded = " " + norm + " "
    if contains(padded, " " + name + " "):
        return true
    if starts_with(norm, name + "="):
        return true
    return contains(padded, " " + name + "=")

fn option_arg(args: str, name: str) -> str:
    norm = normalize_args(args)
    n = len(norm)
    pos = 0
    prefix = name + "="
    while pos < n:
        while pos < n && char_at(norm, pos) == " ":
            pos += 1
        start = pos
        while pos < n && char_at(norm, pos) != " ":
            pos += 1
        tok = substr(norm, start, pos - start)
        if tok == name:
            while pos < n && char_at(norm, pos) == " ":
                pos += 1
            vstart = pos
            while pos < n && char_at(norm, pos) != " ":
                pos += 1
            return substr(norm, vstart, pos - vstart)
        if starts_with(tok, prefix):
            return substr(tok, len(prefix), len(tok) - len(prefix))
    return ""

fn positional_count(args: str) -> i32:
    norm = normalize_args(args)
    n = len(norm)
    pos = 0
    count = 0
    while pos < n:
        while pos < n && char_at(norm, pos) == " ":
            pos += 1
        start = pos
        while pos < n && char_at(norm, pos) != " ":
            pos += 1
        tok = substr(norm, start, pos - start)
        if len(tok) > 0 && !starts_with(tok, "-"):
            count += 1
    return count

fn first_positional(args: str) -> str:
    norm = normalize_args(args)
    n = len(norm)
    pos = 0
    while pos < n:
        while pos < n && char_at(norm, pos) == " ":
            pos += 1
        start = pos
        while pos < n && char_at(norm, pos) != " ":
            pos += 1
        tok = substr(norm, start, pos - start)
        if len(tok) > 0 && !starts_with(tok, "-"):
            return tok
    return ""

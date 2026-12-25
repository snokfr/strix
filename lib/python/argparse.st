// argparse - tiny argument-string helpers (subset of Python's argparse)
// Ported subset of Python's argparse module.

fn norm_args(args: str) -> str:
    out = ""
    for i in 0..len(args):
        c = char_at(args, i)
        if c == " " || c == "\t" || c == "\n":
            if len(out) > 0 && !ends_with(out, " "):
                out = out + " "
        else:
            out = out + c
    return trim(out)

fn usage_line(prog: str) -> str:
    return "usage: {prog} [options]"

fn flag_present(args: str, flag: str) -> bool:
    norm = norm_args(args)
    n = len(norm)
    pos = 0
    prefix = flag + "="
    while pos < n:
        while pos < n && char_at(norm, pos) == " ":
            pos += 1
        start = pos
        while pos < n && char_at(norm, pos) != " ":
            pos += 1
        tok = substr(norm, start, pos - start)
        if tok == flag || starts_with(tok, prefix):
            return true
    return false

fn value_of(args: str, key: str) -> str:
    norm = norm_args(args)
    n = len(norm)
    pos = 0
    prefix = key + "="
    while pos < n:
        while pos < n && char_at(norm, pos) == " ":
            pos += 1
        start = pos
        while pos < n && char_at(norm, pos) != " ":
            pos += 1
        tok = substr(norm, start, pos - start)
        if tok == key:
            while pos < n && char_at(norm, pos) == " ":
                pos += 1
            vstart = pos
            while pos < n && char_at(norm, pos) != " ":
                pos += 1
            return substr(norm, vstart, pos - vstart)
        if starts_with(tok, prefix):
            return substr(tok, len(prefix), len(tok) - len(prefix))
    return ""

fn int_value(args: str, key: str, fallback: i32) -> i32:
    v = value_of(args, key)
    if len(v) == 0:
        return fallback
    return parse_int(v)

fn positional_count(args: str) -> i32:
    norm = norm_args(args)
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

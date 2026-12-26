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

fn _has_digit(s: str) -> bool:
    for i in 0..len(s):
        o = ord(char_at(s, i))
        if o >= 48 && o <= 57:
            return true
    return false

fn flag_count(args: str, flag: str) -> i32:
    if flag == "":
        return 0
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
        if tok == flag || starts_with(tok, flag + "="):
            count += 1
    return count

fn bool_flag(args: str, flag: str) -> bool:
    norm = norm_args(args)
    n = len(norm)
    pos = 0
    while pos < n:
        while pos < n && char_at(norm, pos) == " ":
            pos += 1
        start = pos
        while pos < n && char_at(norm, pos) != " ":
            pos += 1
        tok = substr(norm, start, pos - start)
        if tok == flag:
            return true
        if starts_with(tok, flag + "="):
            v = lower(trim(substr(tok, len(flag) + 1, len(tok) - len(flag) - 1)))
            if v == "false" || v == "0" || v == "no" || v == "off":
                return false
            return true
    return false

fn float_value(args: str, key: str, fallback: f64) -> f64:
    v = trim(value_of(args, key))
    if !_has_digit(v):
        return fallback
    return parse_float(v)

fn option_names(args: str) -> str:
    norm = norm_args(args)
    n = len(norm)
    pos = 0
    out = ""
    while pos < n:
        while pos < n && char_at(norm, pos) == " ":
            pos += 1
        start = pos
        while pos < n && char_at(norm, pos) != " ":
            pos += 1
        tok = substr(norm, start, pos - start)
        if starts_with(tok, "-") && len(tok) > 1:
            eq = index_of(tok, "=")
            name = tok
            if eq >= 0:
                name = substr(tok, 0, eq)
            if len(out) > 0:
                out = out + ","
            out = out + name
    return out

fn remove_flag(args: str, flag: str) -> str:
    if flag == "":
        return norm_args(args)
    norm = norm_args(args)
    n = len(norm)
    pos = 0
    out = ""
    while pos < n:
        while pos < n && char_at(norm, pos) == " ":
            pos += 1
        start = pos
        while pos < n && char_at(norm, pos) != " ":
            pos += 1
        tok = substr(norm, start, pos - start)
        if tok == "":
            break
        if tok == flag || starts_with(tok, flag + "="):
            continue
        if len(out) > 0:
            out = out + " "
        out = out + tok
    return out

fn replace_value(args: str, key: str, value: str) -> str:
    norm = norm_args(args)
    n = len(norm)
    pos = 0
    out = ""
    found = false
    skip_next = false
    while pos < n:
        while pos < n && char_at(norm, pos) == " ":
            pos += 1
        start = pos
        while pos < n && char_at(norm, pos) != " ":
            pos += 1
        tok = substr(norm, start, pos - start)
        if len(tok) == 0:
            break
        if skip_next:
            skip_next = false
            continue
        if tok == key:
            if !found:
                if len(out) > 0:
                    out = out + " "
                out = out + key + "=" + value
                found = true
            skip_next = true
            continue
        if starts_with(tok, key + "="):
            if !found:
                if len(out) > 0:
                    out = out + " "
                out = out + key + "=" + value
                found = true
            continue
        if len(out) > 0:
            out = out + " "
        out = out + tok
    if !found:
        if len(out) > 0:
            out = out + " "
        out = out + key + "=" + value
    return out

fn missing_flags(args: str, required: str) -> str:
    out = ""
    n = split_count(required, ",")
    for i in 0..n:
        f = trim(split_get(required, ",", i))
        if len(f) > 0 && !flag_present(args, f):
            if len(out) > 0:
                out = out + ","
            out = out + f
    return out

fn positional_at(args: str, index: i32) -> str:
    if index < 0:
        return ""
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
            if count == index:
                return tok
            count += 1
    return ""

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

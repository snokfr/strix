// optparse - Read command-line flags and option values from argument text
// Ported subset of Python's optparse module.

fn normalize_flag(flag: str) -> str:
    f = trim(flag)
    if f == "":
        return ""
    if starts_with(f, "--"):
        return lower(f)
    if starts_with(f, "-"):
        return lower(f)
    if len(f) == 1:
        return "-" + lower(f)
    return "--" + lower(f)

fn token_end(s: str, start: i32) -> i32:
    i = start
    while i < len(s) && char_at(s, i) != " " && char_at(s, i) != "\t":
        i += 1
    return i

fn skip_spaces(s: str, start: i32) -> i32:
    i = start
    while i < len(s) && (char_at(s, i) == " " || char_at(s, i) == "\t"):
        i += 1
    return i

fn take_token(s: str, start: i32) -> str:
    end = token_end(s, start)
    return substr(s, start, end - start)

fn has_flag(args: str, flag: str) -> bool:
    want = normalize_flag(flag)
    if want == "":
        return false
    i = skip_spaces(args, 0)
    while i < len(args):
        tok = take_token(args, i)
        if tok == want || starts_with(tok, want + "="):
            return true
        i = skip_spaces(args, i + len(tok))
    return false

fn option_value(args: str, flag: str) -> str:
    want = normalize_flag(flag)
    if want == "":
        return ""
    i = skip_spaces(args, 0)
    while i < len(args):
        tok = take_token(args, i)
        i = skip_spaces(args, i + len(tok))
        if tok == want:
            if i >= len(args):
                return ""
            return take_token(args, i)
        if starts_with(tok, want + "="):
            return substr(tok, len(want) + 1, len(tok) - len(want) - 1)
    return ""

fn count_flags(args: str) -> i32:
    n = 0
    i = skip_spaces(args, 0)
    while i < len(args):
        tok = take_token(args, i)
        if starts_with(tok, "-") && tok != "-" && tok != "--" && len(tok) > 1:
            n += 1
        i = skip_spaces(args, i + len(tok))
    return n

fn list_flags(args: str) -> str:
    out = ""
    i = skip_spaces(args, 0)
    while i < len(args):
        tok = take_token(args, i)
        if starts_with(tok, "-") && tok != "-" && tok != "--" && len(tok) > 1:
            name = tok
            eq = index_of(tok, "=")
            if eq >= 0:
                name = substr(tok, 0, eq)
            if out != "":
                out += ","
            out += name
        i = skip_spaces(args, i + len(tok))
    return out

fn format_help(flag: str, text: str) -> str:
    f = normalize_flag(flag)
    if f == "":
        return ""
    return "  " + f + ": " + trim(text)

fn flag_count(args: str, flag: str) -> i32:
    want = normalize_flag(flag)
    if want == "":
        return 0
    total = 0
    i = skip_spaces(args, 0)
    while i < len(args):
        tok = take_token(args, i)
        if tok == want || starts_with(tok, want + "="):
            total += 1
        i = skip_spaces(args, i + len(tok))
    return total

fn positional_args(args: str) -> str:
    out = ""
    i = skip_spaces(args, 0)
    while i < len(args):
        tok = take_token(args, i)
        is_opt = starts_with(tok, "-") && tok != "-" && tok != "--"
        if !is_opt:
            if out != "":
                out = out + " "
            out = out + tok
        i = skip_spaces(args, i + len(tok))
    return out

fn has_any_flag(args: str, flags: str) -> bool:
    n = split_count(flags, ",")
    for i in 0..n:
        part = trim(split_get(flags, ",", i))
        if part != "" && has_flag(args, part):
            return true
    return false

fn _is_int_text(s: str) -> bool:
    t = trim(s)
    if len(t) == 0:
        return false
    start = 0
    if char_at(t, 0) == "+" || char_at(t, 0) == "-":
        start = 1
    if start >= len(t):
        return false
    for i in start..len(t):
        c = char_at(t, i)
        if c < "0" || c > "9":
            return false
    return true

fn _is_num_text(s: str) -> bool:
    t = trim(s)
    if len(t) == 0:
        return false
    start = 0
    if char_at(t, 0) == "+" || char_at(t, 0) == "-":
        start = 1
    digits = 0
    dots = 0
    for i in start..len(t):
        c = char_at(t, i)
        if c >= "0" && c <= "9":
            digits += 1
        elif c == "." && dots == 0:
            dots = 1
        else:
            return false
    return digits > 0

fn option_int(args: str, flag: str, fallback: i32) -> i32:
    raw = option_value(args, flag)
    if !_is_int_text(raw):
        return fallback
    return parse_int(trim(raw))

fn option_float(args: str, flag: str, fallback: f64) -> f64:
    raw = option_value(args, flag)
    if !_is_num_text(raw):
        return fallback
    return parse_float(trim(raw))

fn option_values(args: str, flag: str) -> str:
    want = normalize_flag(flag)
    if want == "":
        return ""
    out = ""
    seen = false
    i = skip_spaces(args, 0)
    while i < len(args):
        tok = take_token(args, i)
        i = skip_spaces(args, i + len(tok))
        val = ""
        has = false
        if tok == want:
            if i < len(args):
                val = take_token(args, i)
                i = skip_spaces(args, i + len(val))
                has = true
        elif starts_with(tok, want + "="):
            val = substr(tok, len(want) + 1, len(tok) - len(want) - 1)
            has = true
        if has:
            if seen:
                out = out + ","
            out = out + val
            seen = true
    return out

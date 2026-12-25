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

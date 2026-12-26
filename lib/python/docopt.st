// docopt - Read simple usage text and command-line argument text
// Ported subset of Python's docopt library.

fn first_line(s: str) -> str:
    nl = index_of(s, "\n")
    if nl < 0:
        return trim(s)
    return trim(substr(s, 0, nl))

fn usage_line(doc: str) -> str:
    // Returns the text after "Usage:" on the same line, or the next line.
    start = 0
    for i in 0..=len(doc):
        at_end = i == len(doc)
        if at_end || char_at(doc, i) == "\n":
            line = trim(substr(doc, start, i - start))
            if starts_with(lower(line), "usage:"):
                rest = trim(substr(line, 6, len(line) - 6))
                if rest != "":
                    return rest
                after = i + 1
                end = index_of(substr(doc, after, len(doc) - after), "\n")
                if end < 0:
                    return trim(substr(doc, after, len(doc) - after))
                return trim(substr(doc, after, end))
            start = i + 1
    return ""

fn command_name(doc: str) -> str:
    u = usage_line(doc)
    if u == "":
        return ""
    sp = index_of(u, " ")
    if sp < 0:
        return u
    return substr(u, 0, sp)

fn usage_tokens(doc: str) -> str:
    // Comma-separated words from the usage line. Brackets and bars are dropped.
    u = usage_line(doc)
    out = ""
    word = ""
    for i in 0..=len(u):
        c = " "
        if i < len(u):
            c = char_at(u, i)
        is_sep = c == " " || c == "\t" || c == "[" || c == "]" || c == "(" || c == ")" || c == "|" || c == "."
        if !is_sep:
            word += c
        elif len(word) > 0:
            if out != "":
                out += ","
            out += word
            word = ""
    return out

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

fn positionals(args: str) -> str:
    out = ""
    i = skip_spaces(args, 0)
    while i < len(args):
        tok = take_token(args, i)
        if !starts_with(tok, "-"):
            if out != "":
                out += ","
            out += tok
        i = skip_spaces(args, i + len(tok))
    return out

fn get_positional(args: str, index: i32) -> str:
    n = 0
    i = skip_spaces(args, 0)
    while i < len(args):
        tok = take_token(args, i)
        if !starts_with(tok, "-"):
            if n == index:
                return tok
            n += 1
        i = skip_spaces(args, i + len(tok))
    return ""

fn has_option(doc: str, flag: str) -> bool:
    return contains(doc, flag)

fn get_option(args: str, flag: str) -> str:
    // Returns the value after "-f value" or "-f=value", else "".
    i = skip_spaces(args, 0)
    while i < len(args):
        tok = take_token(args, i)
        i = skip_spaces(args, i + len(tok))
        if tok == flag:
            if i >= len(args):
                return ""
            return take_token(args, i)
        if starts_with(tok, flag + "="):
            return substr(tok, len(flag) + 1, len(tok) - len(flag) - 1)
    return ""

fn has_command(doc: str, word: str) -> bool:
    toks = usage_tokens(doc)
    if trim(toks) == "":
        return false
    for i in 0..split_count(toks, ","):
        if trim(split_get(toks, ",", i)) == word:
            return true
    return false

fn positional_count(args: str) -> i32:
    count = 0
    i = skip_spaces(args, 0)
    while i < len(args):
        tok = take_token(args, i)
        if !starts_with(tok, "-"):
            count += 1
        i = skip_spaces(args, i + len(tok))
    return count

fn has_flag(args: str, flag: str) -> bool:
    i = skip_spaces(args, 0)
    while i < len(args):
        tok = take_token(args, i)
        if tok == flag || starts_with(tok, flag + "="):
            return true
        i = skip_spaces(args, i + len(tok))
    return false

fn option_value(args: str, flag: str, fallback: str) -> str:
    v = get_option(args, flag)
    if v == "":
        return fallback
    return v

fn tokens_text(args: str) -> str:
    out = ""
    i = skip_spaces(args, 0)
    while i < len(args):
        tok = take_token(args, i)
        if out != "":
            out += ","
        out += tok
        i = skip_spaces(args, i + len(tok))
    return out

fn command_matches(doc: str, args: str) -> bool:
    cmd = command_name(doc)
    if cmd == "":
        return false
    return get_positional(args, 0) == cmd

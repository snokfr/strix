// stringcase - Convert text between snake, camel, kebab, and title case
// Ported subset of Python's stringcase library.

fn is_upper_c(c: str) -> bool:
    o = ord(c)
    return o >= 65 && o <= 90

fn is_lower_c(c: str) -> bool:
    o = ord(c)
    return o >= 97 && o <= 122

fn is_sep_c(c: str) -> bool:
    return c == " " || c == "_" || c == "-" || c == "." || c == "/"

fn to_snake(s: str) -> str:
    out = ""
    prev_lower = false
    for i in 0..len(s):
        c = char_at(s, i)
        if is_sep_c(c):
            if len(out) > 0 && !ends_with(out, "_"):
                out += "_"
            prev_lower = false
            continue
        if is_upper_c(c) && prev_lower && len(out) > 0 && !ends_with(out, "_"):
            out += "_"
        out += lower(c)
        o = ord(c)
        prev_lower = is_lower_c(c) || (o >= 48 && o <= 57)
    if ends_with(out, "_"):
        out = substr(out, 0, len(out) - 1)
    return out

fn to_camel(s: str) -> str:
    sn = to_snake(s)
    out = ""
    cap = false
    for i in 0..len(sn):
        c = char_at(sn, i)
        if c == "_":
            cap = true
            continue
        if cap && len(out) > 0:
            out += upper(c)
        else:
            out += c
        cap = false
    return out

fn to_pascal(s: str) -> str:
    cam = to_camel(s)
    if len(cam) == 0:
        return ""
    return upper(char_at(cam, 0)) + substr(cam, 1, len(cam) - 1)

fn to_kebab(s: str) -> str:
    sn = to_snake(s)
    out = ""
    for i in 0..len(sn):
        c = char_at(sn, i)
        if c == "_":
            out += "-"
        else:
            out += c
    return out

fn to_title(s: str) -> str:
    sn = to_snake(s)
    out = ""
    cap = true
    for i in 0..len(sn):
        c = char_at(sn, i)
        if c == "_":
            out += " "
            cap = true
            continue
        if cap:
            out += upper(c)
            cap = false
        else:
            out += c
    return out

fn to_train(s: str) -> str:
    return replace(to_title(s), " ", "-")

fn to_constant(s: str) -> str:
    return upper(to_snake(s))

fn to_dot(s: str) -> str:
    return replace(to_snake(s), "_", ".")

fn starts_upper(s: str) -> bool:
    if len(s) == 0:
        return false
    return is_upper_c(char_at(s, 0))

fn initials(s: str) -> str:
    t = trim(s)
    out = ""
    start = true
    for i in 0..len(t):
        c = char_at(t, i)
        if is_sep_c(c):
            start = true
        elif start:
            out = out + upper(c)
            start = false
    return out

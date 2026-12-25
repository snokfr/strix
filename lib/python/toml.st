// toml - read and write simple TOML key = value lines.
// Ported subset of Python's tomllib/toml handling.

fn strip_comment(line: str) -> str:
    out = ""
    in_str = false
    escaped = false
    for i in 0..len(line):
        c = char_at(line, i)
        if escaped:
            out = out + c
            escaped = false
        elif c == "\\" && in_str:
            out = out + c
            escaped = true
        elif c == "\"":
            in_str = !in_str
            out = out + c
        elif c == "#" && !in_str:
            return trim(out)
        else:
            out = out + c
    return trim(out)

fn _left_of_eq(t: str) -> str:
    eq = index_of(t, "=")
    if eq < 0:
        return ""
    return trim(substr(t, 0, eq))

fn _right_of_eq(t: str) -> str:
    eq = index_of(t, "=")
    if eq < 0:
        return ""
    return trim(substr(t, eq + 1, len(t) - eq - 1))

fn get_value(doc: str, key: str) -> str:
    start = 0
    for i in 0..=len(doc):
        if i == len(doc) || char_at(doc, i) == "\n":
            t = strip_comment(substr(doc, start, i - start))
            if len(t) > 0 && !starts_with(t, "[") && _left_of_eq(t) == key:
                return _right_of_eq(t)
            start = i + 1
    return ""

fn get_section_value(doc: str, section: str, key: str) -> str:
    start = 0
    current = ""
    for i in 0..=len(doc):
        if i == len(doc) || char_at(doc, i) == "\n":
            t = strip_comment(substr(doc, start, i - start))
            if len(t) > 2 && starts_with(t, "[") && ends_with(t, "]"):
                current = trim(substr(t, 1, len(t) - 2))
            elif current == section && _left_of_eq(t) == key:
                return _right_of_eq(t)
            start = i + 1
    return ""

fn parse_bool(s: str) -> bool:
    return lower(trim(s)) == "true"

fn parse_number(s: str) -> f64:
    t = trim(s)
    u = ""
    for i in 0..len(t):
        c = char_at(t, i)
        if c != "_":
            u = u + c
    return parse_float(u)

fn quote_string(s: str) -> str:
    out = "\""
    for i in 0..len(s):
        c = char_at(s, i)
        if c == "\"":
            out = out + "\\\""
        elif c == "\\":
            out = out + "\\\\"
        elif c == "\n":
            out = out + "\\n"
        else:
            out = out + c
    return out + "\""

// pyyaml - read and write simple key: value YAML lines.
// Ported subset of the PyYAML package.

fn get_value(doc: str, key: str) -> str:
    start = 0
    for i in 0..=len(doc):
        if i == len(doc) || char_at(doc, i) == "\n":
            line = trim(substr(doc, start, i - start))
            if starts_with(line, key + ":"):
                return trim(substr(line, len(key) + 1, len(line) - len(key) - 1))
            start = i + 1
    return ""

fn has_key(doc: str, key: str) -> bool:
    start = 0
    for i in 0..=len(doc):
        if i == len(doc) || char_at(doc, i) == "\n":
            line = trim(substr(doc, start, i - start))
            if starts_with(line, key + ":"):
                return true
            start = i + 1
    return false

fn scalar_to_bool(s: str) -> bool:
    t = lower(trim(s))
    return t == "true" || t == "yes" || t == "on" || t == "1"

fn quote_scalar(s: str) -> str:
    out = "'"
    for i in 0..len(s):
        c = char_at(s, i)
        if c == "'":
            out = out + "''"
        else:
            out = out + c
    return out + "'"

fn is_null(s: str) -> bool:
    t = trim(s)
    return t == "" || t == "null" || t == "Null" || t == "NULL" || t == "~"

fn to_number(s: str) -> f64:
    return parse_float(trim(s))

fn scalar_to_int(s: str, fallback: i32) -> i32:
    t = trim(s)
    if is_null(t):
        return fallback
    return parse_int(t)

fn quote_if_needed(s: str) -> str:
    if s == "":
        return quote_scalar(s)
    if trim(s) != s:
        return quote_scalar(s)
    if contains(s, ":") || contains(s, "#") || contains(s, "\n") || contains(s, chr(34)):
        return quote_scalar(s)
    if starts_with(s, "-") || starts_with(s, "?") || contains(s, ",") || contains(s, "[") || contains(s, "]"):
        return quote_scalar(s)
    if contains(s, chr(123)) || contains(s, chr(125)):
        return quote_scalar(s)
    return s

fn indent_block(text: str, spaces: i32) -> str:
    if text == "":
        return ""
    pad = ""
    if spaces > 0:
        pad = repeat(" ", spaces)
    out = pad
    for i in 0..len(text):
        c = char_at(text, i)
        out += c
        if c == "\n" && i + 1 < len(text):
            out += pad
    return out

fn line_count(doc: str) -> i32:
    if doc == "":
        return 0
    return count(doc, "\n") + 1

fn keys(doc: str) -> str:
    out = ""
    s = doc + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = trim(substr(s, start, i - start))
            start = i + 1
            if line == "" || starts_with(line, "#") || !contains(line, ":"):
                continue
            colon = index_of(line, ":")
            k = trim(substr(line, 0, colon))
            if k != "":
                if len(out) > 0:
                    out += ","
                out += k
    return out

fn values(doc: str) -> str:
    out = ""
    s = doc + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = trim(substr(s, start, i - start))
            start = i + 1
            if line == "" || starts_with(line, "#") || !contains(line, ":"):
                continue
            colon = index_of(line, ":")
            v = trim(substr(line, colon + 1, len(line) - colon - 1))
            if len(out) > 0:
                out += ","
            out += v
    return out

fn first_key(doc: str) -> str:
    s = doc + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = trim(substr(s, start, i - start))
            start = i + 1
            if line == "" || starts_with(line, "#") || !contains(line, ":"):
                continue
            colon = index_of(line, ":")
            return trim(substr(line, 0, colon))
    return ""

fn is_number(s: str) -> bool:
    t = trim(s)
    if t == "":
        return false
    i = 0
    n = len(t)
    c = char_at(t, 0)
    if c == "-" || c == "+":
        i = 1
    digits = 0
    while i < n:
        o = ord(char_at(t, i))
        if o < 48 || o > 57:
            break
        digits += 1
        i += 1
    if i < n && char_at(t, i) == ".":
        i += 1
        frac = 0
        while i < n:
            o = ord(char_at(t, i))
            if o < 48 || o > 57:
                break
            frac += 1
            i += 1
        if frac == 0 && digits == 0:
            return false
        digits += frac
    return digits > 0 && i == n

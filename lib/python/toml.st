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

// has_key is true when a top-level key = value line exists.
fn has_key(doc: str, key: str) -> bool:
    start = 0
    current = ""
    for i in 0..=len(doc):
        if i == len(doc) || char_at(doc, i) == "\n":
            t = strip_comment(substr(doc, start, i - start))
            if len(t) > 2 && starts_with(t, "[") && ends_with(t, "]"):
                current = trim(substr(t, 1, len(t) - 2))
            elif current == "" && len(t) > 0 && index_of(t, "=") >= 0 && _left_of_eq(t) == key:
                return true
            start = i + 1
    return false

// has_section is true when a [section] header exists.
fn has_section(doc: str, section: str) -> bool:
    want = trim(section)
    start = 0
    for i in 0..=len(doc):
        if i == len(doc) || char_at(doc, i) == "\n":
            t = strip_comment(substr(doc, start, i - start))
            if len(t) > 2 && starts_with(t, "[") && ends_with(t, "]"):
                if trim(substr(t, 1, len(t) - 2)) == want:
                    return true
            start = i + 1
    return false

// section_names lists unique section headers in first-seen order.
fn section_names(doc: str) -> str:
    out = ""
    seen = ""
    start = 0
    for i in 0..=len(doc):
        if i == len(doc) || char_at(doc, i) == "\n":
            t = strip_comment(substr(doc, start, i - start))
            if len(t) > 2 && starts_with(t, "[") && ends_with(t, "]"):
                name = trim(substr(t, 1, len(t) - 2))
                key = "," + name + ","
                if name != "" && index_of(seen, key) < 0:
                    if out != "":
                        out += ","
                    out += name
                    seen += key
            start = i + 1
    return out

// parse_string_value reads a TOML basic or literal string, including simple
// backslash escapes in basic strings.
fn parse_string_value(s: str) -> str:
    t = trim(s)
    dq = chr(34)
    bs = chr(92)
    sq = "'"
    if len(t) >= 2 && char_at(t, 0) == sq && char_at(t, len(t) - 1) == sq:
        return substr(t, 1, len(t) - 2)
    if len(t) >= 2 && char_at(t, 0) == dq && char_at(t, len(t) - 1) == dq:
        inner = substr(t, 1, len(t) - 2)
        out = ""
        i = 0
        while i < len(inner):
            c = char_at(inner, i)
            if c == bs && i + 1 < len(inner):
                n = char_at(inner, i + 1)
                if n == "n":
                    out += "\n"
                elif n == "t":
                    out += "\t"
                elif n == "r":
                    out += "\r"
                elif n == dq:
                    out += dq
                elif n == bs:
                    out += bs
                else:
                    out += n
                i += 2
            else:
                out += c
                i += 1
        return out
    return t

// toml_integer reads a signed integer with optional underscore separators.
fn toml_integer(s: str) -> i64:
    t = trim(s)
    clean = ""
    for i in 0..len(t):
        if char_at(t, i) != "_":
            clean += char_at(t, i)
    if clean == "":
        return 0
    i = 0
    neg = false
    if char_at(clean, 0) == "-":
        neg = true
        i = 1
    elif char_at(clean, 0) == "+":
        i = 1
    if i >= len(clean):
        return 0
    v = i64(0)
    while i < len(clean):
        c = char_at(clean, i)
        if c < "0" || c > "9":
            return 0
        v = v * 10 + i64(ord(c) - 48)
        i += 1
    if neg:
        return -v
    return v

// is_valid_key checks a bare TOML key (letters, digits, '_', '-').
fn is_valid_key(s: str) -> bool:
    if s == "":
        return false
    for i in 0..len(s):
        c = char_at(s, i)
        ok = (c >= "a" && c <= "z") || (c >= "A" && c <= "Z") || (c >= "0" && c <= "9") || c == "_" || c == "-"
        if !ok:
            return false
    return true

// set_top_value replaces a top-level key line or appends a new one.
fn set_top_value(doc: str, key: str, value: str) -> str:
    out = ""
    replaced = false
    start = 0
    n = len(doc)
    current = ""
    for i in 0..=n:
        if i == n || char_at(doc, i) == "\n":
            line = substr(doc, start, i - start)
            t = strip_comment(line)
            if len(t) > 2 && starts_with(t, "[") && ends_with(t, "]"):
                current = trim(substr(t, 1, len(t) - 2))
            if !replaced && current == "" && len(t) > 0 && !starts_with(t, "[") && index_of(t, "=") >= 0 && _left_of_eq(t) == key:
                out += key + " = " + value
                replaced = true
            else:
                out += line
            if i < n:
                out += "\n"
            start = i + 1
    if !replaced:
        if out != "" && char_at(out, len(out) - 1) != "\n":
            out += "\n"
        out += key + " = " + value
    return out

// array_items turns a simple one-line TOML array into comma-separated items,
// removing quotes from quoted items. Nested commas inside quotes are not split.
fn array_items(text: str) -> str:
    t = trim(text)
    if len(t) < 2 || char_at(t, 0) != "[" || char_at(t, len(t) - 1) != "]":
        return ""
    inner = trim(substr(t, 1, len(t) - 2))
    if inner == "":
        return ""
    out = ""
    count = split_count(inner, ",")
    for i in 0..count:
        item = trim(split_get(inner, ",", i))
        if item != "":
            if out != "":
                out += ","
            out += parse_string_value(item)
    return out

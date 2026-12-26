// tomlkit - Read values and sections from TOML-style config text
// Ported subset of Python's tomlkit library.

fn strip_comment(line: str) -> str:
    // Remove a # comment that is not inside single or double quotes.
    quote = ""
    for i in 0..len(line):
        c = char_at(line, i)
        if quote == "":
            if c == "\"" || c == "'":
                quote = c
            elif c == "#":
                return trim(substr(line, 0, i))
        elif c == quote:
            quote = ""
    return trim(line)

fn section_name(line: str) -> str:
    t = trim(line)
    if len(t) >= 3 && starts_with(t, "[") && ends_with(t, "]"):
        inner = trim(substr(t, 1, len(t) - 2))
        if starts_with(inner, "["):
            return ""
        return inner
    return ""

fn key_of(line: str) -> str:
    t = trim(line)
    eq = index_of(t, "=")
    if eq < 0:
        return ""
    return lower(trim(substr(t, 0, eq)))

fn raw_value(line: str) -> str:
    t = strip_comment(line)
    eq = index_of(t, "=")
    if eq < 0:
        return ""
    return trim(substr(t, eq + 1, len(t) - eq - 1))

fn has_key(toml: str, section: str, key: str) -> bool:
    want_sec = trim(section)
    want_key = lower(trim(key))
    current = ""
    start = 0
    for i in 0..=len(toml):
        at_end = i == len(toml)
        if at_end || char_at(toml, i) == "\n":
            line = strip_comment(substr(toml, start, i - start))
            start = i + 1
            if line == "":
                continue
            sec = section_name(line)
            if sec != "":
                current = sec
                continue
            if current == want_sec && key_of(line) == want_key:
                return true
    return false

fn get_raw(toml: str, section: str, key: str) -> str:
    want_sec = trim(section)
    want_key = lower(trim(key))
    current = ""
    start = 0
    for i in 0..=len(toml):
        at_end = i == len(toml)
        if at_end || char_at(toml, i) == "\n":
            line = strip_comment(substr(toml, start, i - start))
            start = i + 1
            if line == "":
                continue
            sec = section_name(line)
            if sec != "":
                current = sec
                continue
            if current == want_sec && key_of(line) == want_key:
                return raw_value(line)
    return ""

fn get_string(toml: str, section: str, key: str) -> str:
    if !has_key(toml, section, key):
        return ""
    v = get_raw(toml, section, key)
    if len(v) >= 2 && starts_with(v, "\"") && ends_with(v, "\""):
        return substr(v, 1, len(v) - 2)
    if len(v) >= 2 && starts_with(v, "'") && ends_with(v, "'"):
        return substr(v, 1, len(v) - 2)
    return v

fn get_int(toml: str, section: str, key: str) -> i64:
    if !has_key(toml, section, key):
        return 0
    v = get_raw(toml, section, key)
    clean = ""
    for i in 0..len(v):
        c = char_at(v, i)
        if c != "_":
            clean += c
    end = len(clean)
    for i in 0..len(clean):
        c = char_at(clean, i)
        o = ord(c)
        digit = o >= 48 && o <= 57
        sign = (c == "-" || c == "+") && i == 0
        if !digit && !sign:
            end = i
            break
    plus = substr(clean, 1, end - 1)
    // A "+5" form is not accepted by parse_int, so keep digits after the sign.
    if end > 0 && char_at(clean, 0) == "+":
        return i64(parse_int(plus))
    return i64(parse_int(substr(clean, 0, end)))

fn get_bool(toml: str, section: str, key: str) -> bool:
    if !has_key(toml, section, key):
        return false
    return get_raw(toml, section, key) == "true"

fn get_value(toml: str, section: str, key: str) -> str:
    return get_string(toml, section, key)

fn list_sections(toml: str) -> str:
    out = ""
    start = 0
    for i in 0..=len(toml):
        at_end = i == len(toml)
        if at_end || char_at(toml, i) == "\n":
            line = strip_comment(substr(toml, start, i - start))
            start = i + 1
            sec = section_name(line)
            if sec != "":
                if out != "":
                    out += ","
                out += sec
    return out

fn get_float(toml: str, section: str, key: str) -> f64:
    if !has_key(toml, section, key):
        return 0.0
    v = get_raw(toml, section, key)
    clean = ""
    for i in 0..len(v):
        c = char_at(v, i)
        if c != "_":
            clean += c
    return parse_float(trim(clean))

fn list_keys(toml: str, section: str) -> str:
    want_sec = trim(section)
    current = ""
    out = ""
    start = 0
    for i in 0..=len(toml):
        at_end = i == len(toml)
        if at_end || char_at(toml, i) == "\n":
            line = strip_comment(substr(toml, start, i - start))
            start = i + 1
            if line == "":
                continue
            sec = section_name(line)
            if sec != "":
                current = sec
                continue
            k = key_of(line)
            if current == want_sec && k != "":
                if out != "":
                    out += ","
                out += k
    return out

fn key_count(toml: str, section: str) -> i32:
    ks = list_keys(toml, section)
    if trim(ks) == "":
        return 0
    return split_count(ks, ",")

fn section_has(toml: str, section: str) -> bool:
    want = trim(section)
    if want == "":
        return true
    secs = list_sections(toml)
    if trim(secs) == "":
        return false
    for i in 0..split_count(secs, ","):
        if trim(split_get(secs, ",", i)) == want:
            return true
    return false

fn format_string(value: str) -> str:
    bs = chr(92)
    dq = chr(34)
    out = dq
    for i in 0..len(value):
        c = char_at(value, i)
        if c == bs:
            out = out + bs + bs
        elif c == dq:
            out = out + bs + dq
        elif c == "\n":
            out = out + bs + "n"
        elif c == "\t":
            out = out + bs + "t"
        elif c == "\r":
            out = out + bs + "r"
        else:
            out = out + c
    return out + dq

fn format_bool(value: bool) -> str:
    if value:
        return "true"
    return "false"

// configparser - Read INI-style config text: sections, keys, and values
// Ported subset of Python's configparser module.

fn strip_line_comment(line: str) -> str:
    t = trim(line)
    if starts_with(t, ";") || starts_with(t, "#"):
        return ""
    return t

fn section_of(line: str) -> str:
    t = trim(line)
    if len(t) >= 3 && starts_with(t, "[") && ends_with(t, "]"):
        return trim(substr(t, 1, len(t) - 2))
    return ""

fn split_key(line: str) -> str:
    t = trim(line)
    eq = index_of(t, "=")
    colon = index_of(t, ":")
    cut = eq
    if cut < 0 || (colon >= 0 && colon < cut):
        cut = colon
    if cut < 0:
        return ""
    return lower(trim(substr(t, 0, cut)))

fn split_value(line: str) -> str:
    t = trim(line)
    eq = index_of(t, "=")
    colon = index_of(t, ":")
    cut = eq
    if cut < 0 || (colon >= 0 && colon < cut):
        cut = colon
    if cut < 0:
        return ""
    v = trim(substr(t, cut + 1, len(t) - cut - 1))
    // Remove an unquoted inline comment beginning with " ;" or " #".
    semi = index_of(v, " ;")
    hash = index_of(v, " #")
    end = len(v)
    if semi >= 0 && semi < end:
        end = semi
    if hash >= 0 && hash < end:
        end = hash
    return trim(substr(v, 0, end))

fn has_section(ini: str, section: str) -> bool:
    want = lower(trim(section))
    start = 0
    for i in 0..=len(ini):
        at_end = i == len(ini)
        if at_end || char_at(ini, i) == "\n":
            line = strip_line_comment(substr(ini, start, i - start))
            if line != "" && lower(section_of(line)) == want:
                return true
            start = i + 1
    return false

fn has_option(ini: str, section: str, key: str) -> bool:
    want_sec = lower(trim(section))
    want_key = lower(trim(key))
    current = ""
    start = 0
    for i in 0..=len(ini):
        at_end = i == len(ini)
        if at_end || char_at(ini, i) == "\n":
            line = strip_line_comment(substr(ini, start, i - start))
            start = i + 1
            if line == "":
                continue
            sec = section_of(line)
            if sec != "":
                current = lower(sec)
                continue
            if current == want_sec && split_key(line) == want_key:
                return true
    return false

fn get_value(ini: str, section: str, key: str) -> str:
    want_sec = lower(trim(section))
    want_key = lower(trim(key))
    current = ""
    start = 0
    for i in 0..=len(ini):
        at_end = i == len(ini)
        if at_end || char_at(ini, i) == "\n":
            line = strip_line_comment(substr(ini, start, i - start))
            start = i + 1
            if line == "":
                continue
            sec = section_of(line)
            if sec != "":
                current = lower(sec)
                continue
            if current == want_sec && split_key(line) == want_key:
                return split_value(line)
    return ""

fn list_sections(ini: str) -> str:
    out = ""
    start = 0
    for i in 0..=len(ini):
        at_end = i == len(ini)
        if at_end || char_at(ini, i) == "\n":
            line = strip_line_comment(substr(ini, start, i - start))
            start = i + 1
            sec = section_of(line)
            if sec != "":
                if out != "":
                    out += ","
                out += sec
    return out

fn list_options(ini: str, section: str) -> str:
    want = lower(trim(section))
    current = ""
    out = ""
    start = 0
    for i in 0..=len(ini):
        at_end = i == len(ini)
        if at_end || char_at(ini, i) == "\n":
            line = strip_line_comment(substr(ini, start, i - start))
            start = i + 1
            if line == "":
                continue
            sec = section_of(line)
            if sec != "":
                current = lower(sec)
                continue
            if current == want:
                k = split_key(line)
                if k != "":
                    if out != "":
                        out += ","
                    out += k
    return out

fn count_options(ini: str, section: str) -> i32:
    opts = list_options(ini, section)
    if opts == "":
        return 0
    n = 1
    for i in 0..len(opts):
        if char_at(opts, i) == ",":
            n += 1
    return n

fn _is_int_text(s: str) -> bool:
    t = trim(s)
    if len(t) == 0:
        return false
    i = 0
    if char_at(t, 0) == "+" || char_at(t, 0) == "-":
        i = 1
    if i >= len(t):
        return false
    for j in i..len(t):
        c = char_at(t, j)
        if c < "0" || c > "9":
            return false
    return true

fn _is_float_text(s: str) -> bool:
    t = trim(s)
    if len(t) == 0:
        return false
    i = 0
    if char_at(t, 0) == "+" || char_at(t, 0) == "-":
        i = 1
    if i >= len(t):
        return false
    digits = 0
    dots = 0
    while i < len(t):
        c = char_at(t, i)
        if c >= "0" && c <= "9":
            digits += 1
            i += 1
        elif c == ".":
            dots += 1
            i += 1
        elif c == "e" || c == "E":
            i += 1
            if i < len(t) && (char_at(t, i) == "+" || char_at(t, i) == "-"):
                i += 1
            exp_digits = 0
            while i < len(t) && char_at(t, i) >= "0" && char_at(t, i) <= "9":
                exp_digits += 1
                i += 1
            return digits > 0 && dots <= 1 && exp_digits > 0 && i == len(t)
        else:
            return false
    return digits > 0 && dots <= 1

fn section_count(ini: str) -> i32:
    secs = list_sections(ini)
    if secs == "":
        return 0
    n = 1
    for i in 0..len(secs):
        if char_at(secs, i) == ",":
            n += 1
    return n

fn get_value_default(ini: str, section: str, key: str, fallback: str) -> str:
    if !has_option(ini, section, key):
        return fallback
    return get_value(ini, section, key)

fn get_int(ini: str, section: str, key: str, fallback: i32) -> i32:
    if !has_option(ini, section, key):
        return fallback
    v = get_value(ini, section, key)
    if !_is_int_text(v):
        return fallback
    return parse_int(trim(v))

fn get_float(ini: str, section: str, key: str, fallback: f64) -> f64:
    if !has_option(ini, section, key):
        return fallback
    v = get_value(ini, section, key)
    if !_is_float_text(v):
        return fallback
    return parse_float(trim(v))

fn get_bool(ini: str, section: str, key: str, fallback: bool) -> bool:
    if !has_option(ini, section, key):
        return fallback
    v = lower(trim(get_value(ini, section, key)))
    if v == "true" || v == "1" || v == "yes" || v == "on" || v == "enabled":
        return true
    if v == "false" || v == "0" || v == "no" || v == "off" || v == "disabled":
        return false
    return fallback

fn _push_line(out: str, line: str) -> str:
    if out == "":
        return line
    return out + "\n" + line

// set_value updates a key in a section or adds it when missing. The result is
// normalized to one line per entry with a newline between entries.
fn set_value(ini: str, section: str, key: str, value: str) -> str:
    want_sec = lower(trim(section))
    want_key = lower(trim(key))
    key_out = trim(key)
    current = ""
    out = ""
    found_sec = false
    inserted = false
    n = len(ini)
    start = 0
    for i in 0..=n:
        at_end = i == n
        if at_end || char_at(ini, i) == "\n":
            raw = substr(ini, start, i - start)
            start = i + 1
            line = strip_line_comment(raw)
            sec = section_of(line)
            if sec != "":
                if current == want_sec && !inserted:
                    out = _push_line(out, key_out + " = " + value)
                    inserted = true
                found_here = lower(trim(sec)) == want_sec
                if found_here:
                    found_sec = true
                    current = want_sec
                else:
                    current = lower(trim(sec))
                if raw != "":
                    out = _push_line(out, raw)
            elif line != "" && current == want_sec && split_key(line) == want_key && !inserted:
                out = _push_line(out, key_out + " = " + value)
                inserted = true
            else:
                if raw != "":
                    out = _push_line(out, raw)
    if !found_sec:
        out = _push_line(out, "[" + trim(section) + "]")
        out = _push_line(out, key_out + " = " + value)
    elif !inserted:
        out = _push_line(out, key_out + " = " + value)
    return out

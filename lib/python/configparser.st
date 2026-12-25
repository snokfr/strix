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

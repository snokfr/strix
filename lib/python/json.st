// json - quote, validate, and read simple JSON text.
// Ported subset of Python's json module.

fn escape_string(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        o = ord(c)
        if c == "\"":
            out = out + "\\\""
        elif c == "\\":
            out = out + "\\\\"
        elif c == "\n":
            out = out + "\\n"
        elif c == "\t":
            out = out + "\\t"
        elif c == "\r":
            out = out + "\\r"
        elif o < 32:
            out = out + "?"
        else:
            out = out + c
    return out

fn quote(s: str) -> str:
    return "\"" + escape_string(s) + "\""

fn _skip_ws(s: str, i: i32) -> i32:
    while i < len(s):
        c = char_at(s, i)
        if c == " " || c == "\t" || c == "\n" || c == "\r":
            i += 1
        else:
            break
    return i

fn _scan_string(s: str, i: i32) -> i32:
    i += 1
    while i < len(s):
        c = char_at(s, i)
        if c == "\\":
            i += 2
        elif c == "\"":
            return i + 1
        else:
            i += 1
    return -1

fn _scan_number(s: str, i: i32) -> i32:
    if i < len(s) && char_at(s, i) == "-":
        i += 1
    digits = 0
    while i < len(s) && char_at(s, i) >= "0" && char_at(s, i) <= "9":
        i += 1
        digits += 1
    if digits == 0:
        return -1
    if i < len(s) && char_at(s, i) == ".":
        i += 1
        digits = 0
        while i < len(s) && char_at(s, i) >= "0" && char_at(s, i) <= "9":
            i += 1
            digits += 1
        if digits == 0:
            return -1
    if i < len(s) && (char_at(s, i) == "e" || char_at(s, i) == "E"):
        i += 1
        if i < len(s) && (char_at(s, i) == "+" || char_at(s, i) == "-"):
            i += 1
        digits = 0
        while i < len(s) && char_at(s, i) >= "0" && char_at(s, i) <= "9":
            i += 1
            digits += 1
        if digits == 0:
            return -1
    return i

fn _scan_value(s: str, i: i32) -> i32:
    i = _skip_ws(s, i)
    if i >= len(s):
        return -1
    c = char_at(s, i)
    if c == "\"":
        return _scan_string(s, i)
    if c == "\{":
        i = _skip_ws(s, i + 1)
        if i < len(s) && char_at(s, i) == "\}":
            return i + 1
        while true:
            i = _skip_ws(s, i)
            if i >= len(s) || char_at(s, i) != "\"":
                return -1
            i = _scan_string(s, i)
            if i < 0:
                return -1
            i = _skip_ws(s, i)
            if i >= len(s) || char_at(s, i) != ":":
                return -1
            i = _scan_value(s, i + 1)
            if i < 0:
                return -1
            i = _skip_ws(s, i)
            if i >= len(s):
                return -1
            c2 = char_at(s, i)
            if c2 == ",":
                i += 1
                continue
            if c2 == "\}":
                return i + 1
            return -1
    if c == "[":
        i = _skip_ws(s, i + 1)
        if i < len(s) && char_at(s, i) == "]":
            return i + 1
        while true:
            i = _scan_value(s, i)
            if i < 0:
                return -1
            i = _skip_ws(s, i)
            if i >= len(s):
                return -1
            c2 = char_at(s, i)
            if c2 == ",":
                i += 1
                continue
            if c2 == "]":
                return i + 1
            return -1
    if substr(s, i, 4) == "true":
        return i + 4
    if substr(s, i, 5) == "false":
        return i + 5
    if substr(s, i, 4) == "null":
        return i + 4
    return _scan_number(s, i)

fn is_valid(s: str) -> bool:
    end = _scan_value(s, 0)
    if end < 0:
        return false
    return _skip_ws(s, end) == len(s)

fn kind(s: str) -> str:
    if !is_valid(s):
        return "invalid"
    i = _skip_ws(s, 0)
    c = char_at(s, i)
    if c == "\{":
        return "object"
    if c == "[":
        return "array"
    if c == "\"":
        return "string"
    if c == "t" || c == "f":
        return "boolean"
    if c == "n":
        return "null"
    return "number"

fn extract_string(doc: str, key: str) -> str:
    needle = "\"" + key + "\""
    at = index_of(doc, needle)
    if at < 0:
        return ""
    i = _skip_ws(doc, at + len(needle))
    if i >= len(doc) || char_at(doc, i) != ":":
        return ""
    i = _skip_ws(doc, i + 1)
    if i >= len(doc) || char_at(doc, i) != "\"":
        return ""
    end = _scan_string(doc, i)
    if end < 0:
        return ""
    return substr(doc, i + 1, end - i - 2)

fn extract_int(doc: str, key: str, fallback: i32) -> i32:
    needle = "\"" + key + "\""
    at = index_of(doc, needle)
    if at < 0:
        return fallback
    i = _skip_ws(doc, at + len(needle))
    if i >= len(doc) || char_at(doc, i) != ":":
        return fallback
    i = _skip_ws(doc, i + 1)
    end = _scan_number(doc, i)
    if end < 0:
        return fallback
    return parse_int(substr(doc, i, end - i))

// jsonschema - helper checks for JSON text and schema-like rules
// Ported subset of Python's jsonschema library.

fn json_escape(s: str) -> str:
    bs = chr(92)
    dq = chr(34)
    out = dq
    for i in 0..len(s):
        c = char_at(s, i)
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

fn looks_like_object(s: str) -> bool:
    t = trim(s)
    return starts_with(t, "\{") && ends_with(t, "\}")

fn looks_like_array(s: str) -> bool:
    t = trim(s)
    return starts_with(t, "[") && ends_with(t, "]")

fn braces_balanced(s: str) -> bool:
    dq = chr(34)
    bs = chr(92)
    curly = 0
    square = 0
    round_ = 0
    in_str = false
    escaped = false
    for i in 0..len(s):
        c = char_at(s, i)
        if in_str:
            if escaped:
                escaped = false
            elif c == bs:
                escaped = true
            elif c == dq:
                in_str = false
            continue
        if c == dq:
            in_str = true
        elif c == "\{":
            curly += 1
        elif c == "\}":
            curly -= 1
            if curly < 0:
                return false
        elif c == "[":
            square += 1
        elif c == "]":
            square -= 1
            if square < 0:
                return false
        elif c == "(":
            round_ += 1
        elif c == ")":
            round_ -= 1
            if round_ < 0:
                return false
    return !in_str && curly == 0 && square == 0 && round_ == 0

fn has_field(json_text: str, key: str) -> bool:
    dq = chr(34)
    needle = dq + key + dq
    pos = 0
    while pos < len(json_text):
        rel = index_of(substr(json_text, pos, len(json_text) - pos), needle)
        if rel < 0:
            return false
        idx = pos + rel
        after = idx + len(needle)
        p = after
        while p < len(json_text) && char_at(json_text, p) == " ":
            p += 1
        if p < len(json_text) && char_at(json_text, p) == ":":
            return true
        pos = after
    return false

fn is_number_text(s: str) -> bool:
    t = trim(s)
    if len(t) == 0:
        return false
    i = 0
    if char_at(t, 0) == "-":
        i = 1
    if i >= len(t):
        return false
    if char_at(t, i) == "0":
        i += 1
    else:
        digits = 0
        while i < len(t) && char_at(t, i) >= "0" && char_at(t, i) <= "9":
            digits += 1
            i += 1
        if digits == 0:
            return false
    if i < len(t) && char_at(t, i) == ".":
        i += 1
        digits = 0
        while i < len(t) && char_at(t, i) >= "0" && char_at(t, i) <= "9":
            digits += 1
            i += 1
        if digits == 0:
            return false
    if i < len(t) && (char_at(t, i) == "e" || char_at(t, i) == "E"):
        i += 1
        if i < len(t) && (char_at(t, i) == "+" || char_at(t, i) == "-"):
            i += 1
        digits = 0
        while i < len(t) && char_at(t, i) >= "0" && char_at(t, i) <= "9":
            digits += 1
            i += 1
        if digits == 0:
            return false
    return i == len(t)

fn is_json_scalar(s: str) -> bool:
    t = trim(s)
    if t == "true" || t == "false" || t == "null":
        return true
    if is_number_text(t):
        return true
    if len(t) >= 2 && char_at(t, 0) == "\"" && char_at(t, len(t) - 1) == "\"":
        bs = chr(92)
        escaped = false
        for i in 1..len(t) - 1:
            c = char_at(t, i)
            if escaped:
                escaped = false
            elif c == bs:
                escaped = true
            elif c == "\"":
                return false
        return !escaped
    return false

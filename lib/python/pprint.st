// pprint - pretty-printing helpers (Python pprint-inspired subset)
// Ported subset of Python's pprint module.

fn repr_str(s: str) -> str:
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
        else:
            out = out + c
    return out + dq

fn indent_lines(text: str, spaces: i32) -> str:
    if spaces < 0:
        spaces = 0
    pad = repeat(" ", spaces)
    out = ""
    start = 0
    for i in 0..len(text):
        if char_at(text, i) == "\n":
            line = substr(text, start, i - start)
            out = out + pad + line + "\n"
            start = i + 1
    out = out + pad + substr(text, start, len(text) - start)
    return out

fn wrap_text(text: str, width: i32) -> str:
    if width < 1:
        width = 1
    n = len(text)
    pos = 0
    out = ""
    line = ""
    while pos < n:
        while pos < n && (char_at(text, pos) == " " || char_at(text, pos) == "\n" || char_at(text, pos) == "\t"):
            pos += 1
        start = pos
        while pos < n && char_at(text, pos) != " " && char_at(text, pos) != "\n" && char_at(text, pos) != "\t":
            pos += 1
        if pos > start:
            w = substr(text, start, pos - start)
            if len(line) == 0:
                line = w
            elif len(line) + 1 + len(w) <= width:
                line = line + " " + w
            else:
                out = out + line + "\n"
                line = w
    if len(line) > 0:
        out = out + line
    return out

fn pretty_pair(key: str, value: str) -> str:
    return "{key}: {value}"

fn align_columns(left: str, right: str, width: i32) -> str:
    if len(left) >= width:
        return left + " " + right
    return left + repeat(" ", width - len(left)) + right

fn center_text(text: str, width: i32) -> str:
    if width <= len(text):
        return text
    left = (width - len(text)) / 2
    return repeat(" ", left) + text + repeat(" ", width - len(text) - left)

fn dedent_lines(text: str) -> str:
    if len(text) == 0:
        return ""
    s = text + "\n"
    n = len(s)
    min_indent = -1
    start = 0
    for i in 0..n:
        if char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if trim(line) != "":
                spaces = 0
                while spaces < len(line) && char_at(line, spaces) == " ":
                    spaces += 1
                if min_indent < 0 || spaces < min_indent:
                    min_indent = spaces
            start = i + 1
    if min_indent <= 0:
        return text
    out = ""
    start = 0
    for i in 0..n:
        if char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if trim(line) == "":
                line = ""
            elif len(line) >= min_indent:
                line = substr(line, min_indent, len(line) - min_indent)
            if out != "":
                out = out + "\n"
            out = out + line
            start = i + 1
    return out

fn mapping_lines(rows: str, width: i32) -> str:
    out = ""
    s = rows + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = trim(substr(s, start, i - start))
            if line != "":
                at = index_of(line, "=")
                key = line
                val = ""
                if at >= 0:
                    key = trim(substr(line, 0, at))
                    val = trim(substr(line, at + 1, len(line) - at - 1))
                if out != "":
                    out = out + "\n"
                out = out + align_columns(key, val, width)
            start = i + 1
    return out

fn truncate_repr(s: str, width: i32) -> str:
    if width <= 0:
        return ""
    text = repr_str(s)
    if len(text) <= width:
        return text
    if width <= 3:
        return substr(text, 0, width)
    return substr(text, 0, width - 3) + "..."

fn prefix_lines(text: str, prefix: str) -> str:
    out = ""
    s = text + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if line != "":
                if out != "":
                    out = out + "\n"
                out = out + prefix + line
            start = i + 1
    return out

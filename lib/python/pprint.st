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

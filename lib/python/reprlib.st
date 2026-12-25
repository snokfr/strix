// reprlib - short repr helpers (Python reprlib-inspired subset)
// Ported subset of Python's reprlib module.

fn repr_text(s: str) -> str:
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
        else:
            out = out + c
    return out + dq

fn shorten(s: str, max_len: i32) -> str:
    if max_len < 0:
        return ""
    if len(s) <= max_len:
        return s
    if max_len <= 3:
        return substr(s, 0, max_len)
    return substr(s, 0, max_len - 3) + "..."

fn repr_bool(b: bool) -> str:
    if b:
        return "True"
    return "False"

fn default_maxlen() -> i32:
    return 30

fn items_summary(items: str, max_items: i32) -> str:
    norm = trim(items)
    if len(norm) == 0:
        return "[]"
    limit = max_items
    if limit < 0:
        limit = 0
    count = 0
    shown = ""
    n = len(norm)
    pos = 0
    while true:
        start = pos
        while pos < n && char_at(norm, pos) != ",":
            pos += 1
        item = trim(substr(norm, start, pos - start))
        if len(item) > 0:
            count += 1
            if count <= limit:
                if len(shown) > 0:
                    shown = shown + ", "
                shown = shown + item
        if pos >= n:
            break
        pos += 1
    if count == 0:
        return "[]"
    if count > limit:
        shown = shown + ", ..."
    return "[" + shown + "]"

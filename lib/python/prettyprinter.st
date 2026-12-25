// prettyprinter - readable text formatting helpers
// Ported subset of Python's prettyprinter library.

fn quote_text(s: str) -> str:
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

fn format_bool(b: bool) -> str:
    if b:
        return "true"
    return "false"

fn format_percent(x: f64) -> str:
    rounded = round(x * 100.0 * 10.0) / 10.0
    return str(rounded) + "%"

fn truncate_middle(s: str, max_len: i32) -> str:
    n = len(s)
    if n <= max_len:
        return s
    if max_len <= 3:
        return substr(s, 0, max_len)
    keep = max_len - 3
    head = keep / 2
    tail = keep - head
    return substr(s, 0, head) + "..." + substr(s, n - tail, tail)

fn abbreviate(s: str, max_len: i32) -> str:
    if len(s) <= max_len:
        return s
    if max_len <= 3:
        return substr(s, 0, max_len)
    return substr(s, 0, max_len - 3) + "..."

fn indent_lines(text: str, spaces: i32) -> str:
    pad = ""
    n = spaces
    if n < 0:
        n = 0
    for i in 0..n:
        pad = pad + " "
    out = ""
    start = 0
    for i in 0..len(text) + 1:
        if i == len(text) || char_at(text, i) == "\n":
            if i > start:
                out = out + pad + substr(text, start, i - start)
            if i < len(text):
                out = out + "\n"
            start = i + 1
    return out

fn format_key_value(key: str, value: str) -> str:
    return key + ": " + value

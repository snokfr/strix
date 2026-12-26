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

fn _pow10(places: i32) -> f64:
    p = 1.0
    for i in 0..places:
        p = p * 10.0
    return p

fn format_thousands(n: i64) -> str:
    if n == 0:
        return "0"
    neg = n < 0
    x = n
    if neg:
        x = -x
    out = ""
    count = 0
    while x > 0:
        if count > 0 && count % 3 == 0:
            out = "," + out
        d = i32(x % 10)
        out = char_at("0123456789", d) + out
        x = x / 10
        count += 1
    if neg:
        return "-" + out
    return out

fn format_number(x: f64, places: i32) -> str:
    p = places
    if p < 0:
        p = 0
    if p > 10:
        p = 10
    scale = _pow10(p)
    scale_i = i64(scale)
    neg = x < 0.0
    ax = x
    if neg:
        ax = -ax
    scaled = i64(round(ax * scale))
    int_part = scaled / scale_i
    frac_part = scaled % scale_i
    sign = ""
    if neg && scaled != 0:
        sign = "-"
    if p == 0:
        return sign + str(int_part)
    frac = str(frac_part)
    while len(frac) < p:
        frac = "0" + frac
    return sign + str(int_part) + "." + frac

fn format_hex(n: i32) -> str:
    if n == 0:
        return "0x0"
    neg = n < 0
    x = i64(n)
    if neg:
        x = -x
    digits = "0123456789abcdef"
    out = ""
    while x > 0:
        out = char_at(digits, i32(x % 16)) + out
        x = x / 16
    if neg:
        return "-0x" + out
    return "0x" + out

fn format_binary(n: i32) -> str:
    if n == 0:
        return "0b0"
    neg = n < 0
    x = i64(n)
    if neg:
        x = -x
    out = ""
    while x > 0:
        out = str(i32(x % 2)) + out
        x = x / 2
    if neg:
        return "-0b" + out
    return "0b" + out

fn format_duration(seconds: i64) -> str:
    neg = seconds < 0
    sec = seconds
    if neg:
        sec = -sec
    days = sec / 86400
    rem = sec % 86400
    hours = rem / 3600
    rem = rem % 3600
    mins = rem / 60
    secs = rem % 60
    out = ""
    if days > 0:
        out = out + str(days) + "d"
    if hours > 0:
        if len(out) > 0:
            out = out + " "
        out = out + str(hours) + "h"
    if mins > 0:
        if len(out) > 0:
            out = out + " "
        out = out + str(mins) + "m"
    if secs > 0 || len(out) == 0:
        if len(out) > 0:
            out = out + " "
        out = out + str(secs) + "s"
    if neg:
        out = "-" + out
    return out

fn format_bytes(n: i64) -> str:
    neg = n < 0
    x = n
    if neg:
        x = -x
    sign = ""
    if neg:
        sign = "-"
    if x < 1024:
        return sign + str(x) + " B"
    size = f64(x)
    unit = 0
    while size >= 1024.0 && unit < 4:
        size = size / 1024.0
        unit += 1
    rounded = round(size * 10.0) / 10.0
    units = "B,KB,MB,GB,TB"
    return sign + str(rounded) + " " + split_get(units, ",", unit)

fn format_key_value(key: str, value: str) -> str:
    return key + ": " + value

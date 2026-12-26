// copy - copy and replace helpers for text and bounds
// Ported subset of Python's copy library.

fn clone_text(s: str) -> str:
    return substr(s, 0, len(s))

fn clamp_copy(x: i32, lo: i32, hi: i32) -> i32:
    if hi < lo:
        return lo
    if x < lo:
        return lo
    if x > hi:
        return hi
    return x

fn sign_copy(magnitude: f64, sign_source: f64) -> f64:
    m = abs(magnitude)
    if sign_source < 0.0:
        return -m
    return m

fn replace_copy(text: str, old: str, new: str) -> str:
    if old == "":
        return text
    out = ""
    i = 0
    n = len(text)
    wlen = len(old)
    while i < n:
        if i + wlen <= n && substr(text, i, wlen) == old:
            out = out + new
            i += wlen
        else:
            out = out + char_at(text, i)
            i += 1
    return out

fn fill_text(ch: str, n: i32) -> str:
    if ch == "" || n <= 0:
        return ""
    c = char_at(ch, 0)
    out = ""
    for i in 0..n:
        out = out + c
    return out

// clamp_decimal keeps x inside [lo, hi].
fn clamp_decimal(x: f64, lo: f64, hi: f64) -> f64:
    if hi < lo:
        return lo
    if x < lo:
        return lo
    if x > hi:
        return hi
    return x

// clamp_long keeps a 64-bit integer inside [lo, hi].
fn clamp_long(x: i64, lo: i64, hi: i64) -> i64:
    if hi < lo:
        return lo
    if x < lo:
        return lo
    if x > hi:
        return hi
    return x

// replace_first replaces only the first occurrence of old.
fn replace_first(text: str, old: str, new: str) -> str:
    if old == "":
        return text
    at = index_of(text, old)
    if at < 0:
        return text
    return substr(text, 0, at) + new + substr(text, at + len(old), len(text) - at - len(old))

// replace_last replaces only the last non-overlapping occurrence of old.
fn replace_last(text: str, old: str, new: str) -> str:
    if old == "":
        return text
    wlen = len(old)
    last = -1
    i = 0
    while i + wlen <= len(text):
        if substr(text, i, wlen) == old:
            last = i
        i += 1
    if last < 0:
        return text
    return substr(text, 0, last) + new + substr(text, last + wlen, len(text) - last - wlen)

// pad_right_copy adds fill characters on the right up to width.
fn pad_right_copy(text: str, width: i32, fill: str) -> str:
    if width <= len(text):
        return text
    c = " "
    if fill != "":
        c = char_at(fill, 0)
    out = text
    while len(out) < width:
        out += c
    return out

// truncate_copy keeps at most width characters (empty for width <= 0).
fn truncate_copy(text: str, width: i32) -> str:
    if width <= 0:
        return ""
    if len(text) <= width:
        return substr(text, 0, len(text))
    return substr(text, 0, width)

// starts_with_ci is a case-insensitive prefix test.
fn starts_with_ci(text: str, prefix: str) -> bool:
    if len(prefix) > len(text):
        return false
    return lower(substr(text, 0, len(prefix))) == lower(prefix)

// ends_with_ci is a case-insensitive suffix test.
fn ends_with_ci(text: str, suffix: str) -> bool:
    if len(suffix) > len(text):
        return false
    return lower(substr(text, len(text) - len(suffix), len(suffix))) == lower(suffix)

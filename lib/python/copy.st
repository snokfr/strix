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

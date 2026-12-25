// pydash - utility functions for text and numbers
// Ported subset of Python's pydash library.

fn is_empty(s: str) -> bool:
    return len(s) == 0

fn default_to(s: str, fallback: str) -> str:
    if s == "":
        return fallback
    return s

fn dup(s: str, n: i32) -> str:
    if n <= 0:
        return ""
    return repeat(s, n)

fn clamp_num(n: i32, lo: i32, hi: i32) -> i32:
    a = lo
    b = hi
    if a > b:
        a = hi
        b = lo
    if n < a:
        return a
    if n > b:
        return b
    return n

fn digit_sum(n: i32) -> i32:
    v = i64(n)
    if v < 0:
        v = -v
    total = i64(0)
    if v == 0:
        return 0
    while v > 0:
        total += v % i64(10)
        v = v / i64(10)
    return i32(total)

fn pad_left(s: str, width: i32, ch: str) -> str:
    if len(s) >= width:
        return s
    fill = " "
    if len(ch) > 0:
        fill = char_at(ch, 0)
    out = s
    while len(out) < width:
        out = fill + out
    return out

fn pad_right(s: str, width: i32, ch: str) -> str:
    if len(s) >= width:
        return s
    fill = " "
    if len(ch) > 0:
        fill = char_at(ch, 0)
    out = s
    while len(out) < width:
        out = out + fill
    return out

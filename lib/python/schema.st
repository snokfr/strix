// schema - small scalar validation rules
// Ported subset of Python's schema library.

fn required(s: str) -> bool:
    return len(trim(s)) > 0

fn length_between(s: str, lo: i32, hi: i32) -> bool:
    a = lo
    b = hi
    if a < 0:
        a = 0
    if b < a:
        return false
    n = len(s)
    return n >= a && n <= b

fn in_choices(s: str, choices: str) -> bool:
    start = 0
    for i in 0..len(choices) + 1:
        if i == len(choices) || char_at(choices, i) == "|":
            cand = trim(substr(choices, start, i - start))
            if cand == trim(s) && len(cand) > 0:
                return true
            start = i + 1
    return false

fn is_numeric_text(s: str) -> bool:
    t = trim(s)
    n = len(t)
    if n == 0:
        return false
    i = 0
    if char_at(t, 0) == "+" || char_at(t, 0) == "-":
        i = 1
    if i >= n:
        return false
    digits = 0
    dots = 0
    for j in i..n:
        c = char_at(t, j)
        if c >= "0" && c <= "9":
            digits += 1
        elif c == ".":
            dots += 1
            if dots > 1:
                return false
        else:
            return false
    return digits > 0

fn is_integer_text(s: str) -> bool:
    t = trim(s)
    n = len(t)
    if n == 0:
        return false
    i = 0
    if char_at(t, 0) == "+" || char_at(t, 0) == "-":
        i = 1
    if i >= n:
        return false
    for j in i..n:
        c = char_at(t, j)
        if c < "0" || c > "9":
            return false
    return true

fn in_range(n: i32, lo: i32, hi: i32) -> bool:
    return n >= lo && n <= hi

fn int_text_in_range(s: str, lo: i32, hi: i32) -> bool:
    if !is_integer_text(s):
        return false
    return in_range(parse_int(trim(s)), lo, hi)

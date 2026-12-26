// voluptuous - coercion and range checks for small schemas
// Ported subset of Python's voluptuous library.

fn valid_int_text(s: str) -> bool:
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

fn coerce_int(s: str) -> i32:
    if !valid_int_text(s):
        return 0
    return parse_int(trim(s))

fn as_bool(s: str) -> bool:
    t = lower(trim(s))
    return t == "true" || t == "1" || t == "yes" || t == "on"

fn is_positive(n: i32) -> bool:
    return n > 0

fn is_non_negative(n: i32) -> bool:
    return n >= 0

fn clamp_value(n: i32, lo: i32, hi: i32) -> i32:
    if lo > hi:
        return n
    if n < lo:
        return lo
    if n > hi:
        return hi
    return n

fn match_text(s: str, expected: str) -> bool:
    return trim(s) == trim(expected)

fn validate_range_text(s: str, lo: i32, hi: i32) -> bool:
    if !valid_int_text(s):
        return false
    v = parse_int(trim(s))
    return v >= lo && v <= hi

fn valid_bool_text(s: str) -> bool:
    t = lower(trim(s))
    if t == "true" || t == "false" || t == "1" || t == "0":
        return true
    return t == "yes" || t == "no" || t == "on" || t == "off"

fn valid_float_text(s: str) -> bool:
    t = trim(s)
    if t == "":
        return false
    i = 0
    if char_at(t, 0) == "+" || char_at(t, 0) == "-":
        i = 1
    if i >= len(t):
        return false
    dots = 0
    digits = 0
    for j in i..len(t):
        c = char_at(t, j)
        if c == ".":
            dots += 1
            if dots > 1:
                return false
        elif c >= "0" && c <= "9":
            digits += 1
        else:
            return false
    return digits > 0

fn coerce_float(s: str) -> f64:
    if !valid_float_text(s):
        return 0.0
    return parse_float(trim(s))

fn is_non_empty(s: str) -> bool:
    return trim(s) != ""

fn validate_length(s: str, lo: i32, hi: i32) -> bool:
    if lo > hi:
        return false
    n = len(s)
    return n >= lo && n <= hi

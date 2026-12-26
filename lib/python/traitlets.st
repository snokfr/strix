// traitlets - config trait helpers: booleans, identifiers, bounded ints
// Ported subset of Python's traitlets library.

fn is_bool_text(s: str) -> bool:
    t = lower(trim(s))
    return t == "true" || t == "false" || t == "1" || t == "0" || t == "yes" || t == "no" || t == "on" || t == "off"

fn to_bool(s: str) -> bool:
    t = lower(trim(s))
    return t == "true" || t == "1" || t == "yes" || t == "on"

fn is_letter(c: str) -> bool:
    o = ord(c)
    return (o >= 65 && o <= 90) || (o >= 97 && o <= 122)

fn is_digit(c: str) -> bool:
    o = ord(c)
    return o >= 48 && o <= 57

fn is_identifier(s: str) -> bool:
    if len(s) == 0:
        return false
    first = char_at(s, 0)
    if !is_letter(first) && first != "_":
        return false
    for i in 1..len(s):
        c = char_at(s, i)
        if !is_letter(c) && !is_digit(c) && c != "_":
            return false
    return true

fn clamp_int(n: i32, lo: i32, hi: i32) -> i32:
    if lo > hi:
        return n
    if n < lo:
        return lo
    if n > hi:
        return hi
    return n

fn is_int_text(s: str) -> bool:
    t = trim(s)
    if len(t) == 0:
        return false
    i = 0
    if char_at(t, 0) == "+" || char_at(t, 0) == "-":
        i = 1
    if i >= len(t):
        return false
    for j in i..len(t):
        if !is_digit(char_at(t, j)):
            return false
    return true

fn int_text_in_range(s: str, lo: i32, hi: i32) -> bool:
    if !is_int_text(s):
        return false
    v = parse_int(trim(s))
    return v >= lo && v <= hi

fn is_choice(s: str, choices: str) -> bool:
    target = trim(s)
    start = 0
    for i in 0..len(choices) + 1:
        if i == len(choices) || char_at(choices, i) == "|":
            cand = trim(substr(choices, start, i - start))
            if len(cand) > 0 && cand == target:
                return true
            start = i + 1
    return false

fn is_float_text(s: str) -> bool:
    t = trim(s)
    if len(t) == 0:
        return false
    i = 0
    if char_at(t, 0) == "+" || char_at(t, 0) == "-":
        i = 1
    digits = 0
    dot = false
    while i < len(t):
        c = char_at(t, i)
        if is_digit(c):
            digits += 1
        elif c == "." && !dot:
            dot = true
        else:
            return false
        i += 1
    return digits > 0

fn float_text_in_range(s: str, lo: f64, hi: f64) -> bool:
    if !is_float_text(s):
        return false
    v = parse_float(trim(s))
    return v >= lo && v <= hi

fn is_identifier_list(s: str) -> bool:
    t = trim(s)
    if t == "":
        return false
    for i in 0..split_count(t, ","):
        part = trim(split_get(t, ",", i))
        if len(part) == 0 || !is_identifier(part):
            return false
    return true

fn is_choice_ci(s: str, choices: str) -> bool:
    target = lower(trim(s))
    start = 0
    for i in 0..len(choices) + 1:
        if i == len(choices) || char_at(choices, i) == "|":
            cand = lower(trim(substr(choices, start, i - start)))
            if len(cand) > 0 && cand == target:
                return true
            start = i + 1
    return false

fn normalize_choice(s: str, choices: str) -> str:
    target = lower(trim(s))
    start = 0
    for i in 0..len(choices) + 1:
        if i == len(choices) || char_at(choices, i) == "|":
            cand = trim(substr(choices, start, i - start))
            if len(cand) > 0 && lower(cand) == target:
                return cand
            start = i + 1
    return ""

fn bounded_int(s: str, lo: i32, hi: i32, fallback: i32) -> i32:
    if !is_int_text(s):
        return fallback
    v = parse_int(trim(s))
    if v < lo || v > hi:
        return fallback
    return v

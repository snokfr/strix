// cerberus - validation rules that return readable errors
// Ported subset of Python's cerberus library.

fn only_digits(s: str, start: i32) -> bool:
    if start >= len(s):
        return false
    for i in start..len(s):
        c = char_at(s, i)
        if c < "0" || c > "9":
            return false
    return true

fn is_integer_text(s: str) -> bool:
    t = trim(s)
    if len(t) == 0:
        return false
    if char_at(t, 0) == "+" || char_at(t, 0) == "-":
        return only_digits(t, 1)
    return only_digits(t, 0)

fn is_number_text(s: str) -> bool:
    t = trim(s)
    if len(t) == 0:
        return false
    i = 0
    if char_at(t, 0) == "+" || char_at(t, 0) == "-":
        i = 1
    digits = 0
    dots = 0
    for j in i..len(t):
        c = char_at(t, j)
        if c >= "0" && c <= "9":
            digits += 1
        elif c == "." && dots == 0:
            dots = 1
        else:
            return false
    return digits > 0

fn is_boolean_text(s: str) -> bool:
    t = lower(trim(s))
    return t == "true" || t == "false" || t == "1" || t == "0" || t == "yes" || t == "no"

fn min_length_ok(s: str, n: i32) -> bool:
    return len(s) >= n

fn max_length_ok(s: str, n: i32) -> bool:
    return len(s) <= n

fn validate_kind(kind: str, value: str) -> str:
    k = lower(trim(kind))
    if k == "string":
        if len(value) > 0:
            return "ok"
        return "must be a non-empty string"
    if k == "integer":
        if is_integer_text(value):
            return "ok"
        return "must be an integer"
    if k == "number":
        if is_number_text(value):
            return "ok"
        return "must be a number"
    if k == "boolean":
        if is_boolean_text(value):
            return "ok"
        return "must be true or false"
    return "unknown rule `" + k + "`"

fn error_report(errors: str) -> str:
    n = 0
    first = ""
    start = 0
    for i in 0..len(errors) + 1:
        if i == len(errors) || char_at(errors, i) == "|":
            item = trim(substr(errors, start, i - start))
            if len(item) > 0:
                n += 1
                if len(first) == 0:
                    first = item
            start = i + 1
    if n == 0:
        return "no errors"
    if n == 1:
        return "1 error: " + first
    return str(n) + " errors: " + first

// cs_regex - simple text pattern checks
// Ported subset of .NET Regex (common whole-text patterns, no backtracking).

fn is_digits(s: str) -> bool:
    if len(s) == 0:
        return false
    i = 0
    while i < len(s):
        c = char_at(s, i)
        if c < "0" || c > "9":
            return false
        i += 1
    return true

fn is_alpha(s: str) -> bool:
    if len(s) == 0:
        return false
    i = 0
    while i < len(s):
        c = char_at(s, i)
        ok = (c >= "a" && c <= "z") || (c >= "A" && c <= "Z")
        if !ok:
            return false
        i += 1
    return true

fn is_alpha_num(s: str) -> bool:
    if len(s) == 0:
        return false
    i = 0
    while i < len(s):
        c = char_at(s, i)
        ok = (c >= "a" && c <= "z") || (c >= "A" && c <= "Z") || (c >= "0" && c <= "9")
        if !ok:
            return false
        i += 1
    return true

fn is_identifier(s: str) -> bool:
    if len(s) == 0:
        return false
    first = char_at(s, 0)
    ok = (first >= "a" && first <= "z") || (first >= "A" && first <= "Z") || first == "_"
    if !ok:
        return false
    i = 1
    while i < len(s):
        c = char_at(s, i)
        ok = (c >= "a" && c <= "z") || (c >= "A" && c <= "Z") || (c >= "0" && c <= "9") || c == "_"
        if !ok:
            return false
        i += 1
    return true

fn is_hex_char(ch: str) -> bool:
    if len(ch) == 0:
        return false
    c = ord(ch)
    return (c >= 48 && c <= 57) || (c >= 65 && c <= 70) || (c >= 97 && c <= 102)

fn matches_hex(s: str) -> bool:
    if len(s) == 0:
        return false
    i = 0
    while i < len(s):
        if !is_hex_char(char_at(s, i)):
            return false
        i += 1
    return true

fn count_digits(s: str) -> i32:
    n = 0
    i = 0
    while i < len(s):
        c = char_at(s, i)
        if c >= "0" && c <= "9":
            n += 1
        i += 1
    return n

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

fn is_whitespace(s: str) -> bool:
    if len(s) == 0:
        return false
    for i in 0..len(s):
        c = char_at(s, i)
        if c != " " && c != "\t" && c != "\n" && c != "\r":
            return false
    return true

fn is_lower(s: str) -> bool:
    if len(s) == 0:
        return false
    has_lower = false
    for i in 0..len(s):
        c = char_at(s, i)
        if c >= "A" && c <= "Z":
            return false
        if c >= "a" && c <= "z":
            has_lower = true
    return has_lower

fn is_upper(s: str) -> bool:
    if len(s) == 0:
        return false
    has_upper = false
    for i in 0..len(s):
        c = char_at(s, i)
        if c >= "a" && c <= "z":
            return false
        if c >= "A" && c <= "Z":
            has_upper = true
    return has_upper

fn is_integer(s: str) -> bool:
    if len(s) == 0:
        return false
    i = 0
    c = char_at(s, 0)
    if c == "-" || c == "+":
        i = 1
    if i >= len(s):
        return false
    while i < len(s):
        c = char_at(s, i)
        if c < "0" || c > "9":
            return false
        i += 1
    return true

fn is_float_text(s: str) -> bool:
    if len(s) == 0:
        return false
    i = 0
    c = char_at(s, 0)
    if c == "-" || c == "+":
        i = 1
    dots = 0
    digits = 0
    while i < len(s):
        c = char_at(s, i)
        if c >= "0" && c <= "9":
            digits += 1
        elif c == ".":
            dots += 1
            if dots > 1:
                return false
        else:
            return false
        i += 1
    return digits > 0 && dots == 1

fn is_guid(s: str) -> bool:
    if len(s) != 36:
        return false
    for i in 0..36:
        c = char_at(s, i)
        if i == 8 || i == 13 || i == 18 || i == 23:
            if c != "-":
                return false
        elif !is_hex_char(c):
            return false
    return true

fn is_email_like(s: str) -> bool:
    if len(s) == 0:
        return false
    at = -1
    ats = 0
    for i in 0..len(s):
        c = char_at(s, i)
        if c == " " || c == "\t" || c == "\n" || c == "\r":
            return false
        if c == "@":
            ats += 1
            at = i
    if ats != 1 || at <= 0 || at >= len(s) - 1:
        return false
    domain = substr(s, at + 1, len(s) - at - 1)
    dot = index_of(domain, ".")
    if dot <= 0 || dot >= len(domain) - 1:
        return false
    return true

fn word_count(s: str) -> i32:
    count = 0
    in_word = false
    for i in 0..len(s):
        c = char_at(s, i)
        if c == " " || c == "\t" || c == "\n" || c == "\r":
            in_word = false
        elif !in_word:
            count += 1
            in_word = true
    return count

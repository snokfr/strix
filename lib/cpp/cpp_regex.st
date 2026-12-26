// cpp_regex - text pattern checks and a simple wildcard matcher
// Ported subset of C++ <regex>.

fn is_digits(s: str) -> bool:
    if len(s) == 0:
        return false
    for i in 0..len(s):
        c = ord(char_at(s, i))
        if c < 48 || c > 57:
            return false
    return true

fn is_hex(s: str) -> bool:
    if len(s) == 0:
        return false
    for i in 0..len(s):
        c = ord(char_at(s, i))
        ok = (c >= 48 && c <= 57) || (c >= 65 && c <= 70) || (c >= 97 && c <= 102)
        if !ok:
            return false
    return true

fn count_digits(s: str) -> i32:
    count = 0
    for i in 0..len(s):
        c = ord(char_at(s, i))
        if c >= 48 && c <= 57:
            count += 1
    return count

fn is_identifier(s: str) -> bool:
    if len(s) == 0:
        return false
    first = ord(char_at(s, 0))
    ok = (first >= 65 && first <= 90) || (first >= 97 && first <= 122) || first == 95
    if !ok:
        return false
    for i in 1..len(s):
        c = ord(char_at(s, i))
        ok = (c >= 65 && c <= 90) || (c >= 97 && c <= 122) || (c >= 48 && c <= 57) || c == 95
        if !ok:
            return false
    return true

fn wildcard_match(pat: str, text: str) -> bool:
    p = 0
    t = 0
    star = -1
    mark = 0
    pn = len(pat)
    tn = len(text)
    while t < tn:
        if p < pn && (char_at(pat, p) == "?" || char_at(pat, p) == char_at(text, t)):
            p += 1
            t += 1
        elif p < pn && char_at(pat, p) == "*":
            star = p
            mark = t
            p += 1
        elif star != -1:
            p = star + 1
            mark += 1
            t = mark
        else:
            return false
    while p < pn && char_at(pat, p) == "*":
        p += 1
    return p == pn

fn is_lower(s: str) -> bool:
    if s == "":
        return false
    for i in 0..len(s):
        c = char_at(s, i)
        if c < "a" || c > "z":
            return false
    return true

fn is_upper(s: str) -> bool:
    if s == "":
        return false
    for i in 0..len(s):
        c = char_at(s, i)
        if c < "A" || c > "Z":
            return false
    return true

fn is_whitespace(s: str) -> bool:
    if s == "":
        return false
    for i in 0..len(s):
        c = char_at(s, i)
        if c != " " && c != "\t" && c != "\n" && c != "\r":
            return false
    return true

fn starts_with_ci(a: str, prefix: str) -> bool:
    return starts_with(lower(a), lower(prefix))

fn ends_with_ci(a: str, suffix: str) -> bool:
    return ends_with(lower(a), lower(suffix))

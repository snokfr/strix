// cpp_string - letter counting, checking and word case helpers
// Ported subset of C++ <string>.

fn count_char(s: str, c: str) -> i32:
    if len(c) == 0:
        return 0
    target = char_at(c, 0)
    count = 0
    for i in 0..len(s):
        if char_at(s, i) == target:
            count += 1
    return count

fn is_numeric(s: str) -> bool:
    if len(s) == 0:
        return false
    start = 0
    if char_at(s, 0) == "-" || char_at(s, 0) == "+":
        start = 1
    if start >= len(s):
        return false
    for i in start..len(s):
        code = ord(char_at(s, i))
        if code < 48 || code > 57:
            return false
    return true

fn is_alpha(s: str) -> bool:
    if len(s) == 0:
        return false
    for i in 0..len(s):
        code = ord(char_at(s, i))
        ok = (code >= 65 && code <= 90) || (code >= 97 && code <= 122)
        if !ok:
            return false
    return true

fn capitalize(s: str) -> str:
    if len(s) == 0:
        return ""
    rest = substr(s, 1, len(s) - 1)
    return upper(char_at(s, 0)) + lower(rest)

fn title_case(s: str) -> str:
    out = ""
    new_word = true
    for i in 0..len(s):
        ch = char_at(s, i)
        code = ord(ch)
        if code == 32 || code == 9:
            out = out + " "
            new_word = true
        else:
            if new_word:
                out = out + upper(ch)
                new_word = false
            else:
                out = out + lower(ch)
    return out

fn starts_with_ci(s: str, prefix: str) -> bool:
    return starts_with(lower(s), lower(prefix))

fn ends_with_ci(s: str, suffix: str) -> bool:
    return ends_with(lower(s), lower(suffix))

fn equals_ignore_case(a: str, b: str) -> bool:
    return lower(a) == lower(b)

fn count_substr(s: str, part: str) -> i32:
    if part == "":
        return 0
    count = 0
    i = 0
    while i + len(part) <= len(s):
        if substr(s, i, len(part)) == part:
            count += 1
            i += len(part)
        else:
            i += 1
    return count

fn strip_prefix(s: str, prefix: str) -> str:
    if prefix != "" && starts_with(s, prefix):
        return substr(s, len(prefix), len(s) - len(prefix))
    return s

fn strip_suffix(s: str, suffix: str) -> str:
    if suffix != "" && ends_with(s, suffix):
        return substr(s, 0, len(s) - len(suffix))
    return s

fn replace_first(s: str, old: str, new: str) -> str:
    if old == "":
        return s
    idx = index_of(s, old)
    if idx < 0:
        return s
    return substr(s, 0, idx) + new + substr(s, idx + len(old), len(s) - idx - len(old))

fn compact_spaces(s: str) -> str:
    out = ""
    in_space = false
    for i in 0..len(s):
        c = char_at(s, i)
        if c == " " || c == "\t" || c == "\n" || c == "\r":
            if out != "" && !in_space:
                out = out + " "
            in_space = true
        else:
            out = out + c
            in_space = false
    return trim(out)

fn is_palindrome(s: str) -> bool:
    t = lower(s)
    i = 0
    j = len(t) - 1
    while i < j:
        if char_at(t, i) != char_at(t, j):
            return false
        i += 1
        j -= 1
    return true

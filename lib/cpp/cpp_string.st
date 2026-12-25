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

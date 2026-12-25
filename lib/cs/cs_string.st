// cs_string - text helpers
// Ported subset of .NET String methods.

fn is_blank(s: str) -> bool:
    i = 0
    while i < len(s):
        c = char_at(s, i)
        if c != " " && c != "\t" && c != "\n" && c != "\r":
            return false
        i += 1
    return true

fn count_char(s: str, ch: str) -> i32:
    n = 0
    i = 0
    while i < len(s):
        if char_at(s, i) == ch:
            n += 1
        i += 1
    return n

fn pad_left(s: str, width: i32, fill: str) -> str:
    if len(s) >= width || len(fill) == 0:
        return s
    out = ""
    count = width - len(s)
    i = 0
    while i < count:
        out = out + fill
        i += 1
    return out + s

fn pad_right(s: str, width: i32, fill: str) -> str:
    if len(s) >= width || len(fill) == 0:
        return s
    out = s
    count = width - len(s)
    i = 0
    while i < count:
        out = out + fill
        i += 1
    return out

fn remove_spaces(s: str) -> str:
    out = ""
    i = 0
    while i < len(s):
        c = char_at(s, i)
        if c != " " && c != "\t":
            out = out + c
        i += 1
    return out

fn title_case(s: str) -> str:
    out = ""
    in_word = false
    i = 0
    while i < len(s):
        c = char_at(s, i)
        if c == " " || c == "\t" || c == "\n":
            out = out + c
            in_word = false
        elif in_word:
            out = out + lower(c)
        else:
            out = out + upper(c)
            in_word = true
        i += 1
    return out

fn truncate_text(s: str, n: i32) -> str:
    if n <= 0:
        return ""
    if len(s) <= n:
        return s
    if n <= 3:
        return substr(s, 0, n)
    return substr(s, 0, n - 3) + "..."

fn count_words(s: str) -> i32:
    count = 0
    in_word = false
    i = 0
    while i < len(s):
        c = char_at(s, i)
        if c == " " || c == "\t" || c == "\n" || c == "\r":
            in_word = false
        elif !in_word:
            count += 1
            in_word = true
        i += 1
    return count

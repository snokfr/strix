// cs_stringbuilder - string building helpers
// Ported subset of .NET System.Text.StringBuilder.

fn repeat_char(ch: str, count: i32) -> str:
    if len(ch) == 0 || count <= 0:
        return ""
    return repeat(char_at(ch, 0), count)

fn join_two(a: str, sep: str, b: str) -> str:
    return a + sep + b

fn join_three(a: str, b: str, c: str, sep: str) -> str:
    return a + sep + b + sep + c

fn append_line(s: str, line: str) -> str:
    if len(s) == 0:
        return line
    return s + "\n" + line

fn indent_lines(s: str, spaces: i32) -> str:
    if len(s) == 0:
        return ""
    pad = repeat(" ", spaces)
    out = pad
    i = 0
    while i < len(s):
        c = char_at(s, i)
        out = out + c
        if c == "\n" && i + 1 < len(s):
            out = out + pad
        i += 1
    return out

fn remove_prefix(s: str, prefix: str) -> str:
    if starts_with(s, prefix):
        return substr(s, len(prefix), len(s) - len(prefix))
    return s

fn remove_suffix(s: str, suffix: str) -> str:
    if len(suffix) > 0 && ends_with(s, suffix):
        return substr(s, 0, len(s) - len(suffix))
    return s

fn prepend_line(line: str, s: str) -> str:
    if len(s) == 0:
        return line
    return line + "\n" + s

fn truncate_text(s: str, max_len: i32) -> str:
    if max_len <= 0:
        return ""
    if len(s) <= max_len:
        return s
    return substr(s, 0, max_len)

fn ellipsis_text(s: str, max_len: i32) -> str:
    if max_len <= 0:
        return ""
    if len(s) <= max_len:
        return s
    if max_len <= 3:
        return substr(s, 0, max_len)
    return substr(s, 0, max_len - 3) + "..."

fn contains_any(s: str, chars: str) -> bool:
    for i in 0..len(chars):
        if contains(s, char_at(chars, i)):
            return true
    return false

fn count_occurrences(s: str, part: str) -> i32:
    if part == "":
        return 0
    return count(s, part)

fn title_case(s: str) -> str:
    out = ""
    new_word = true
    for i in 0..len(s):
        c = char_at(s, i)
        if c == " " || c == "-" || c == "_":
            out += " "
            new_word = true
        elif new_word:
            out += upper(c)
            new_word = false
        else:
            out += lower(c)
    return out

fn append_lines(s: str, block: str) -> str:
    if block == "":
        return s
    if s == "":
        return block
    return s + "\n" + block

fn replace_first(s: str, old: str, new: str) -> str:
    if old == "":
        return s
    at = index_of(s, old)
    if at < 0:
        return s
    return substr(s, 0, at) + new + substr(s, at + len(old), len(s) - at - len(old))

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

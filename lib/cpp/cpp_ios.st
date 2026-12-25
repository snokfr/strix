// cpp_ios - line counting, status text and indenting
// Ported subset of C++ <ios>.

fn count_lines(s: str) -> i32:
    if len(s) == 0:
        return 0
    count = 1
    for i in 0..len(s):
        if ord(char_at(s, i)) == 10:
            count += 1
    return count

fn strip_cr(s: str) -> str:
    out = ""
    for i in 0..len(s):
        ch = char_at(s, i)
        if ord(ch) != 13:
            out = out + ch
    return out

fn stream_status(good: bool, eof: bool, fail: bool) -> str:
    if fail:
        return "fail"
    if eof:
        return "eof"
    if good:
        return "good"
    return "bad"

fn is_eof_text(s: str) -> bool:
    return len(s) == 0

fn indent_text(s: str, spaces: i32) -> str:
    if spaces <= 0 || len(s) == 0:
        return s
    pad = repeat(" ", spaces)
    nl = chr(10)
    out = ""
    at_start = true
    for i in 0..len(s):
        ch = char_at(s, i)
        if at_start && ch != nl:
            out = out + pad
        out = out + ch
        if ch == nl:
            at_start = true
        else:
            at_start = false
    return out

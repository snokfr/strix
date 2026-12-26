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

fn unindent_text(s: str, spaces: i32) -> str:
    if spaces <= 0 || len(s) == 0:
        return s
    nl = chr(10)
    out = ""
    at_start = true
    skipped = 0
    for i in 0..len(s):
        ch = char_at(s, i)
        if at_start && ch == " " && skipped < spaces:
            skipped += 1
            continue
        out = out + ch
        if ch == nl:
            at_start = true
            skipped = 0
        else:
            at_start = false
    return out

fn ensure_newline(s: str) -> str:
    if len(s) == 0:
        return ""
    if char_at(s, len(s) - 1) == chr(10):
        return s
    return s + chr(10)

fn line_at(s: str, number: i32) -> str:
    if number < 0:
        return ""
    cur = 0
    start = 0
    for i in 0..=len(s):
        at_end = i == len(s)
        if at_end || char_at(s, i) == chr(10):
            if cur == number:
                line = substr(s, start, i - start)
                if len(line) > 0 && char_at(line, len(line) - 1) == chr(13):
                    line = substr(line, 0, len(line) - 1)
                return line
            cur += 1
            start = i + 1
    return ""

fn normalize_newlines(s: str) -> str:
    a = replace(s, chr(13) + chr(10), chr(10))
    return replace(a, chr(13), chr(10))

fn count_words(s: str) -> i32:
    count = 0
    in_word = false
    for i in 0..len(s):
        o = ord(char_at(s, i))
        if o == 32 || o == 9 || o == 10 || o == 13:
            in_word = false
        elif !in_word:
            count += 1
            in_word = true
    return count

fn last_line(s: str) -> str:
    t = s
    if len(t) > 0 && char_at(t, len(t) - 1) == chr(10):
        t = substr(t, 0, len(t) - 1)
    last = 0
    for i in 0..len(t):
        if char_at(t, i) == chr(10):
            last = i + 1
    line = substr(t, last, len(t) - last)
    if len(line) > 0 && char_at(line, len(line) - 1) == chr(13):
        line = substr(line, 0, len(line) - 1)
    return line

// textwrap - wrap, fill, shorten, and indent text.
// Ported subset of Python's textwrap module.

fn wrap_lines(s: str, width: i32) -> str:
    if width < 1:
        width = 1
    out = ""
    line = ""
    word = ""
    for i in 0..=len(s):
        c = " "
        if i < len(s):
            c = char_at(s, i)
        if c != " ":
            word = word + c
        elif len(word) > 0:
            if len(line) == 0:
                line = word
            elif len(line) + 1 + len(word) <= width:
                line = line + " " + word
            else:
                if len(out) > 0:
                    out = out + "\n"
                out = out + line
                line = word
            word = ""
    if len(word) > 0:
        if len(line) == 0:
            line = word
        elif len(line) + 1 + len(word) <= width:
            line = line + " " + word
        else:
            if len(out) > 0:
                out = out + "\n"
            out = out + line
            line = word
    if len(line) > 0:
        if len(out) > 0:
            out = out + "\n"
        out = out + line
    return out

fn fill_text(s: str, width: i32) -> str:
    return wrap_lines(s, width)

fn shorten(s: str, width: i32) -> str:
    if len(s) <= width:
        return s
    if width <= 0:
        return ""
    if width <= 3:
        return substr(s, 0, width)
    return substr(s, 0, width - 3) + "..."

fn indent_text(s: str, prefix: str) -> str:
    out = ""
    start = 0
    for i in 0..=len(s):
        if i == len(s) || char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if len(line) > 0:
                out = out + prefix
            out = out + line
            if i < len(s):
                out = out + "\n"
            start = i + 1
    return out

fn _min_indent(s: str) -> i32:
    best = -1
    start = 0
    for i in 0..=len(s):
        if i == len(s) || char_at(s, i) == "\n":
            if i > start:
                n = 0
                j = start
                while j < i && char_at(s, j) == " ":
                    n += 1
                    j += 1
                if j < i:
                    if best < 0 || n < best:
                        best = n
            start = i + 1
    if best < 0:
        return 0
    return best

fn dedent_text(s: str) -> str:
    k = _min_indent(s)
    if k == 0:
        return s
    out = ""
    start = 0
    for i in 0..=len(s):
        if i == len(s) || char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if len(line) >= k:
                out = out + substr(line, k, len(line) - k)
            else:
                out = out + line
            if i < len(s):
                out = out + "\n"
            start = i + 1
    return out

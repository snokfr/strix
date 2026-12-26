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

fn wrap_hard(s: str, width: i32) -> str:
    if width < 1:
        width = 1
    out = ""
    line = ""
    n = split_count(s, " ")
    for k in 0..n:
        word = trim(split_get(s, " ", k))
        if word == "":
            continue
        while len(word) > width:
            if line != "":
                if out != "":
                    out = out + "\n"
                out = out + line
                line = ""
            if out != "":
                out = out + "\n"
            out = out + substr(word, 0, width)
            word = substr(word, width, len(word) - width)
        if word == "":
            continue
        if line == "":
            line = word
        elif len(line) + 1 + len(word) <= width:
            line = line + " " + word
        else:
            if out != "":
                out = out + "\n"
            out = out + line
            line = word
    if line != "":
        if out != "":
            out = out + "\n"
        out = out + line
    return out

fn indent_all(s: str, prefix: str) -> str:
    out = ""
    start = 0
    for i in 0..=len(s):
        if i == len(s) || char_at(s, i) == "\n":
            out = out + prefix + substr(s, start, i - start)
            if i < len(s):
                out = out + "\n"
            start = i + 1
    return out

fn unindent_prefix(s: str, prefix: str) -> str:
    out = ""
    start = 0
    for i in 0..=len(s):
        if i == len(s) || char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if prefix != "" && starts_with(line, prefix):
                line = substr(line, len(prefix), len(line) - len(prefix))
            out = out + line
            if i < len(s):
                out = out + "\n"
            start = i + 1
    return out

fn shorten_middle(s: str, width: i32) -> str:
    if width <= 0:
        return ""
    if len(s) <= width:
        return s
    if width <= 3:
        return substr(s, 0, width)
    left = (width - 3) / 2
    right = width - 3 - left
    return substr(s, 0, left) + "..." + substr(s, len(s) - right, right)

fn center_text(s: str, width: i32, fill: str) -> str:
    if len(s) >= width:
        return s
    f = fill
    if f == "":
        f = " "
    fc = char_at(f, 0)
    pad = width - len(s)
    left = pad / 2
    right = pad - left
    out = ""
    for i in 0..left:
        out = out + fc
    out = out + s
    for i in 0..right:
        out = out + fc
    return out

fn count_lines(s: str) -> i32:
    if s == "":
        return 0
    total = 1
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            total += 1
    return total

fn reverse_words(s: str) -> str:
    n = split_count(s, " ")
    out = ""
    for k in 0..n:
        w = trim(split_get(s, " ", n - 1 - k))
        if w == "":
            continue
        if out != "":
            out = out + " "
        out = out + w
    return out

fn word_count_text(s: str) -> i32:
    total = 0
    n = split_count(s, " ")
    for k in 0..n:
        if trim(split_get(s, " ", k)) != "":
            total += 1
    return total

fn hanging_indent(s: str, first_prefix: str, rest_prefix: str) -> str:
    out = ""
    start = 0
    line_no = 0
    for i in 0..=len(s):
        if i == len(s) || char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if line_no == 0:
                out = out + first_prefix + line
            else:
                out = out + rest_prefix + line
            if i < len(s):
                out = out + "\n"
            start = i + 1
            line_no += 1
    return out

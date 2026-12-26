// radon - source code metrics: lines and cyclomatic complexity
// Ported subset of Python's radon library.

fn line_count(src: str) -> i32:
    if len(src) == 0:
        return 0
    n = 1
    for i in 0..len(src):
        if char_at(src, i) == "\n":
            n += 1
    if char_at(src, len(src) - 1) == "\n":
        n -= 1
    return n

fn count_kind(src: str, kind: i32) -> i32:
    if len(src) == 0:
        return 0
    n = 0
    start = 0
    for i in 0..len(src) + 1:
        if i == len(src) || char_at(src, i) == "\n":
            if i == len(src) && start == len(src):
                break
            line = trim(substr(src, start, i - start))
            is_blank = len(line) == 0
            is_comment = len(line) > 0 && char_at(line, 0) == "#"
            if kind == 1 && is_blank:
                n += 1
            elif kind == 2 && is_comment:
                n += 1
            elif kind == 3 && !is_blank && !is_comment:
                n += 1
            start = i + 1
    return n

fn blank_lines(src: str) -> i32:
    return count_kind(src, 1)

fn comment_lines(src: str) -> i32:
    return count_kind(src, 2)

fn code_lines(src: str) -> i32:
    return count_kind(src, 3)

fn flat_lower(src: str) -> str:
    out = ""
    for i in 0..len(src):
        c = lower(char_at(src, i))
        if c == "\n" || c == "\t" || c == "\r":
            out = out + " "
        else:
            out = out + c
    return out

fn count_word(s: str, word: str) -> i32:
    needle = " " + word + " "
    n = 0
    pos = 0
    while pos < len(s):
        idx = index_of(substr(s, pos, len(s) - pos), needle)
        if idx < 0:
            break
        n += 1
        pos = pos + idx + 1
    return n

fn cyclomatic_complexity(src: str) -> i32:
    text = " " + flat_lower(src) + " "
    total = 1
    total += count_word(text, "if")
    total += count_word(text, "elif")
    total += count_word(text, "for")
    total += count_word(text, "while")
    total += count_word(text, "and")
    total += count_word(text, "or")
    total += count_word(text, "case")
    total += count_word(text, "except")
    return total

fn is_simple(src: str) -> bool:
    return cyclomatic_complexity(src) <= 10

fn function_count(src: str) -> i32:
    if len(src) == 0:
        return 0
    n = 0
    start = 0
    for i in 0..len(src) + 1:
        if i == len(src) || char_at(src, i) == "\n":
            if i == len(src) && start == len(src):
                break
            line = trim(substr(src, start, i - start))
            if starts_with(line, "fn "):
                n += 1
            start = i + 1
    return n

fn comment_ratio(src: str) -> f64:
    total = line_count(src)
    if total <= 0:
        return 0.0
    return f64(comment_lines(src)) / f64(total)

fn blank_ratio(src: str) -> f64:
    total = line_count(src)
    if total <= 0:
        return 0.0
    return f64(blank_lines(src)) / f64(total)

fn longest_line(src: str) -> i32:
    if len(src) == 0:
        return 0
    best = 0
    cur = 0
    for i in 0..len(src):
        if char_at(src, i) == "\n":
            if cur > best:
                best = cur
            cur = 0
        else:
            cur += 1
    if cur > best:
        best = cur
    return best

fn avg_line_length(src: str) -> f64:
    total = line_count(src)
    if total <= 0:
        return 0.0
    chars = 0
    for i in 0..len(src):
        c = char_at(src, i)
        if c != "\n" && c != "\r":
            chars += 1
    return f64(chars) / f64(total)

fn _is_word_char(c: str) -> bool:
    if c == "":
        return false
    o = ord(c)
    if o >= 48 && o <= 57:
        return true
    if o >= 65 && o <= 90:
        return true
    if o >= 97 && o <= 122:
        return true
    return o == 95

fn word_count(src: str) -> i32:
    n = 0
    in_word = false
    for i in 0..len(src):
        if _is_word_char(char_at(src, i)):
            if !in_word:
                n += 1
                in_word = true
        else:
            in_word = false
    return n

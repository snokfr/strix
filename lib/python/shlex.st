// shlex - shell-like quoting helpers (Python shlex-inspired subset)
// Ported subset of Python's shlex module.

fn is_safe_char(c: str) -> bool:
    if len(c) != 1:
        return false
    o = ord(c)
    if o >= 48 && o <= 57:
        return true
    if o >= 65 && o <= 90:
        return true
    if o >= 97 && o <= 122:
        return true
    return c == "_" || c == "@" || c == "%" || c == "+" || c == "=" || c == ":" || c == "," || c == "." || c == "/" || c == "-"

fn quote(s: str) -> str:
    if len(s) == 0:
        return "''"
    safe = true
    for i in 0..len(s):
        if !is_safe_char(char_at(s, i)):
            safe = false
    if safe:
        return s
    sq = "'"
    bs = chr(92)
    out = sq
    for i in 0..len(s):
        c = char_at(s, i)
        if c == sq:
            out = out + sq + bs + sq + sq
        else:
            out = out + c
    return out + sq

fn unquote(s: str) -> str:
    n = len(s)
    if n >= 2:
        a = char_at(s, 0)
        b = char_at(s, n - 1)
        if (a == "'" && b == "'") || (a == "\"" && b == "\""):
            return substr(s, 1, n - 2)
    return s

fn is_quoted(s: str) -> bool:
    n = len(s)
    if n < 2:
        return false
    a = char_at(s, 0)
    b = char_at(s, n - 1)
    return (a == "'" && b == "'") || (a == "\"" && b == "\"")

fn word_count(s: str) -> i32:
    count = 0
    inword = false
    for i in 0..len(s):
        c = char_at(s, i)
        if c == " " || c == "\t" || c == "\n":
            inword = false
        elif !inword:
            count += 1
            inword = true
    return count

fn first_word(s: str) -> str:
    n = len(s)
    i = 0
    while i < n && (char_at(s, i) == " " || char_at(s, i) == "\t" || char_at(s, i) == "\n"):
        i += 1
    start = i
    while i < n && char_at(s, i) != " " && char_at(s, i) != "\t" && char_at(s, i) != "\n":
        i += 1
    return substr(s, start, i - start)

fn _space(c: str) -> bool:
    return c == " " || c == "\t" || c == "\n" || c == "\r"

fn last_word(s: str) -> str:
    i = len(s)
    while i > 0 && _space(char_at(s, i - 1)):
        i -= 1
    end = i
    while i > 0 && !_space(char_at(s, i - 1)):
        i -= 1
    return substr(s, i, end - i)

fn split_words(s: str) -> str:
    out = ""
    cur = ""
    in_sq = false
    in_dq = false
    escaped = false
    bs = chr(92)
    for i in 0..len(s):
        c = char_at(s, i)
        if escaped:
            cur += c
            escaped = false
        elif c == bs && !in_sq:
            escaped = true
        elif c == "'" && !in_dq:
            in_sq = !in_sq
        elif c == "\"" && !in_sq:
            in_dq = !in_dq
        elif _space(c) && !in_sq && !in_dq:
            if cur != "":
                if out != "":
                    out += ","
                out += cur
                cur = ""
        else:
            cur += c
    if cur != "":
        if out != "":
            out += ","
        out += cur
    return out

fn join_words(words: str) -> str:
    if trim(words) == "":
        return ""
    out = ""
    n = split_count(words, ",")
    for i in 0..n:
        w = trim(split_get(words, ",", i))
        if out != "":
            out += " "
        out += quote(w)
    return out

fn word_at(s: str, index: i32) -> str:
    if index < 0:
        return ""
    count = 0
    i = 0
    n = len(s)
    while i < n:
        while i < n && _space(char_at(s, i)):
            i += 1
        start = i
        while i < n && !_space(char_at(s, i)):
            i += 1
        if start < i:
            if count == index:
                return substr(s, start, i - start)
            count += 1
    return ""

fn has_quotes(s: str) -> bool:
    return contains(s, "'") || contains(s, "\"")

fn is_comment_line(s: str) -> bool:
    return starts_with(trim(s), "#")

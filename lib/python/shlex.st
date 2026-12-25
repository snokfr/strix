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

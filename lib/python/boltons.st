// boltons - small text and number helpers (boltons-style utilities)
// Ported subset of Python's boltons library.

fn is_blank(s: str) -> bool:
    return len(trim(s)) == 0

fn first_nonempty(a: str, b: str, c: str) -> str:
    if len(a) > 0:
        return a
    if len(b) > 0:
        return b
    if len(c) > 0:
        return c
    return ""

fn strip_quotes(s: str) -> str:
    if len(s) >= 2:
        first = char_at(s, 0)
        last = char_at(s, len(s) - 1)
        if (first == "\"" && last == "\"") || (first == "'" && last == "'"):
            return substr(s, 1, len(s) - 2)
    return s

fn is_vowel(c: str) -> bool:
    u = lower(c)
    return u == "a" || u == "e" || u == "i" || u == "o" || u == "u"

fn pluralize(word: str, count: i32) -> str:
    if count == 1 || len(word) == 0:
        return word
    if ends_with(word, "s") || ends_with(word, "x") || ends_with(word, "z") || ends_with(word, "ch") || ends_with(word, "sh"):
        return word + "es"
    if len(word) >= 2 && char_at(word, len(word) - 1) == "y" && !is_vowel(char_at(word, len(word) - 2)):
        return substr(word, 0, len(word) - 1) + "ies"
    return word + "s"

fn chunk_text(s: str, size: i32) -> str:
    if size <= 0 || len(s) == 0:
        return ""
    out = ""
    i = 0
    while i < len(s):
        piece = substr(s, i, size)
        if len(out) > 0:
            out = out + "|"
        out = out + piece
        i += size
    return out

fn byte_size_text(n: i64) -> str:
    v = n
    if v < 0:
        v = -v
    idx = 0
    while v >= i64(1024) && idx < 4:
        v = v / i64(1024)
        idx += 1
    names = "B|KiB|MiB|GiB|TiB"
    label = "B"
    start = 0
    for k in 0..idx + 1:
        rel = index_of(substr(names, start, len(names) - start), "|")
        if rel < 0:
            label = substr(names, start, len(names) - start)
            break
        if k == idx:
            label = substr(names, start, rel)
            break
        start = start + rel + 1
    sign = ""
    if n < 0:
        sign = "-"
    if idx == 0:
        return sign + str(v) + " " + label
    div = i64(1)
    for k in 0..idx:
        div = div * i64(1024)
    rem = v % div
    tenth = (rem * i64(10) + div / i64(2)) / div
    return sign + str(v) + "." + str(tenth) + " " + label

fn before_sep(s: str, sep: str) -> str:
    if sep == "":
        return s
    p = index_of(s, sep)
    if p < 0:
        return s
    return substr(s, 0, p)

fn after_sep(s: str, sep: str) -> str:
    if sep == "":
        return ""
    p = index_of(s, sep)
    if p < 0:
        return ""
    return substr(s, p + len(sep), len(s) - p - len(sep))

fn ensure_prefix(s: str, prefix: str) -> str:
    if prefix == "" || starts_with(s, prefix):
        return s
    return prefix + s

fn ensure_suffix(s: str, suffix: str) -> str:
    if suffix == "" || ends_with(s, suffix):
        return s
    return s + suffix

fn truncate_middle(s: str, width: i32) -> str:
    if width <= 0:
        return ""
    if len(s) <= width:
        return s
    if width <= 3:
        return substr(s, 0, width)
    left = (width - 3) / 2
    right = width - 3 - left
    return substr(s, 0, left) + "..." + substr(s, len(s) - right, right)

fn is_palindrome(s: str) -> bool:
    clean = ""
    for i in 0..len(s):
        c = lower(char_at(s, i))
        if (c >= "a" && c <= "z") || (c >= "0" && c <= "9"):
            clean = clean + c
    n = len(clean)
    for i in 0..n / 2:
        if char_at(clean, i) != char_at(clean, n - 1 - i):
            return false
    return true

fn slug_text(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = lower(char_at(s, i))
        if (c >= "a" && c <= "z") || (c >= "0" && c <= "9"):
            out = out + c
        elif out != "" && !ends_with(out, "-"):
            out = out + "-"
    while ends_with(out, "-"):
        out = substr(out, 0, len(out) - 1)
    return out

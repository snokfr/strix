// collections - character counts and small text collections
// Ported subset of Python's collections library.

fn count_char(text: str, ch: str) -> i32:
    if ch == "":
        return 0
    n = len(text)
    total = 0
    for i in 0..n:
        if char_at(text, i) == ch:
            total += 1
    return total

fn most_common_char(text: str) -> str:
    best = ""
    best_count = 0
    n = len(text)
    for i in 0..n:
        c = char_at(text, i)
        k = count_char(text, c)
        if k > best_count:
            best_count = k
            best = c
    return best

fn count_word(text: str, word: str) -> i32:
    wl = len(word)
    if wl == 0:
        return 0
    n = len(text)
    total = 0
    i = 0
    while i + wl <= n:
        if substr(text, i, wl) == word:
            total += 1
            i += wl
        else:
            i += 1
    return total

fn unique_chars(text: str) -> i32:
    n = len(text)
    total = 0
    for i in 0..n:
        c = char_at(text, i)
        if contains(substr(text, 0, i), c):
            total = total
        else:
            total += 1
    return total

fn is_anagram(a: str, b: str) -> bool:
    x = lower(a)
    y = lower(b)
    if len(x) != len(y):
        return false
    n = len(x)
    for i in 0..n:
        c = char_at(x, i)
        if count_char(x, c) != count_char(y, c):
            return false
    return true

fn strip_char(text: str, ch: str) -> str:
    out = ""
    n = len(text)
    for i in 0..n:
        c = char_at(text, i)
        if c != ch:
            out = out + c
    return out

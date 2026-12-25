// regex - word, number, and escaped-pattern helpers.
// Ported subset of the regex package (word and number scanning).

fn _is_digit(ch: str) -> bool:
    return len(ch) == 1 && ch >= "0" && ch <= "9"

fn _is_alpha(ch: str) -> bool:
    return len(ch) == 1 && ((ch >= "a" && ch <= "z") || (ch >= "A" && ch <= "Z"))

fn _word_char(ch: str) -> bool:
    return _is_alpha(ch) || _is_digit(ch) || ch == "_"

fn is_word(text: str) -> bool:
    if len(text) == 0:
        return false
    for i in 0..len(text):
        if !_word_char(char_at(text, i)):
            return false
    return true

fn is_number(text: str) -> bool:
    if len(text) == 0:
        return false
    i = 0
    if char_at(text, i) == "-":
        i += 1
    digits = 0
    while i < len(text) && _is_digit(char_at(text, i)):
        i += 1
        digits += 1
    if digits == 0:
        return false
    if i < len(text) && char_at(text, i) == ".":
        i += 1
        digits = 0
        while i < len(text) && _is_digit(char_at(text, i)):
            i += 1
            digits += 1
        if digits == 0:
            return false
    return i == len(text)

fn escape_meta(s: str) -> str:
    meta = ".*+?[]()\{\}^$|\\"
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if index_of(meta, c) >= 0:
            out = out + "\\"
        out = out + c
    return out

fn find_all_digits(s: str) -> str:
    out = ""
    i = 0
    while i < len(s):
        if _is_digit(char_at(s, i)):
            start = i
            while i < len(s) && _is_digit(char_at(s, i)):
                i += 1
            part = substr(s, start, i - start)
            if len(out) > 0:
                out = out + "," + part
            else:
                out = part
        else:
            i += 1
    return out

fn contains_word(s: str, word: str) -> bool:
    if len(word) == 0:
        return false
    start = 0
    while start + len(word) <= len(s):
        k = index_of(substr(s, start, len(s) - start), word)
        if k < 0:
            return false
        pos = start + k
        before_ok = pos == 0 || !_word_char(char_at(s, pos - 1))
        after = pos + len(word)
        after_ok = after >= len(s) || !_word_char(char_at(s, after))
        if before_ok && after_ok:
            return true
        start = pos + 1
    return false

fn count_word(s: str, word: str) -> i32:
    if len(word) == 0:
        return 0
    n = 0
    start = 0
    while start + len(word) <= len(s):
        k = index_of(substr(s, start, len(s) - start), word)
        if k < 0:
            return n
        pos = start + k
        before_ok = pos == 0 || !_word_char(char_at(s, pos - 1))
        after = pos + len(word)
        after_ok = after >= len(s) || !_word_char(char_at(s, after))
        if before_ok && after_ok:
            n += 1
        start = pos + len(word)
    return n

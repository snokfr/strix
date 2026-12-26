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

fn find_all_words(s: str) -> str:
    out = ""
    i = 0
    while i < len(s):
        if _word_char(char_at(s, i)):
            start = i
            while i < len(s) && _word_char(char_at(s, i)):
                i += 1
            part = substr(s, start, i - start)
            if out != "":
                out = out + ","
            out = out + part
        else:
            i += 1
    return out

fn find_first_number(s: str) -> str:
    i = 0
    while i < len(s):
        c = char_at(s, i)
        start_num = -1
        if c >= "0" && c <= "9":
            start_num = i
        elif c == "-" && i + 1 < len(s):
            n1 = char_at(s, i + 1)
            if n1 >= "0" && n1 <= "9":
                start_num = i
        if start_num >= 0:
            j = start_num
            if char_at(s, j) == "-":
                j += 1
            while j < len(s) && char_at(s, j) >= "0" && char_at(s, j) <= "9":
                j += 1
            if j + 1 < len(s) && char_at(s, j) == "." && char_at(s, j + 1) >= "0" && char_at(s, j + 1) <= "9":
                j += 1
                while j < len(s) && char_at(s, j) >= "0" && char_at(s, j) <= "9":
                    j += 1
            return substr(s, start_num, j - start_num)
        i += 1
    return ""

fn is_identifier(s: str) -> bool:
    if len(s) == 0:
        return false
    c = char_at(s, 0)
    if !_is_alpha(c) && c != "_":
        return false
    for i in 1..len(s):
        if !_word_char(char_at(s, i)):
            return false
    return true

fn starts_with_word(s: str, word: str) -> bool:
    if len(word) == 0 || !starts_with(s, word):
        return false
    if len(s) == len(word):
        return true
    return !_word_char(char_at(s, len(word)))

fn ends_with_word(s: str, word: str) -> bool:
    if len(word) == 0 || !ends_with(s, word):
        return false
    pos = len(s) - len(word)
    if pos == 0:
        return true
    return !_word_char(char_at(s, pos - 1))

fn count_digit_groups(s: str) -> i32:
    total = 0
    i = 0
    while i < len(s):
        if _is_digit(char_at(s, i)):
            total += 1
            while i < len(s) && _is_digit(char_at(s, i)):
                i += 1
        else:
            i += 1
    return total

fn find_quoted(s: str) -> str:
    p = index_of(s, "\"")
    if p < 0:
        return ""
    rest = substr(s, p + 1, len(s) - p - 1)
    e = index_of(rest, "\"")
    if e < 0:
        return ""
    return substr(rest, 0, e)

fn strip_digits(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if !_is_digit(c):
            out = out + c
    return out

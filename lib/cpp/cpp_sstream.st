// cpp_sstream - word and text stream helpers
// Ported subset of C++ <sstream>.

fn append_number(text: str, n: i32) -> str:
    return text + str(n)

fn count_words(s: str) -> i32:
    count = 0
    in_word = false
    for i in 0..len(s):
        c = ord(char_at(s, i))
        is_space = c == 32 || c == 9 || c == 10 || c == 13
        if is_space:
            in_word = false
        elif !in_word:
            count += 1
            in_word = true
    return count

fn first_word(s: str) -> str:
    text = trim(s)
    if len(text) == 0:
        return ""
    for i in 0..len(text):
        c = ord(char_at(text, i))
        if c == 32 || c == 9 || c == 10 || c == 13:
            return substr(text, 0, i)
    return text

fn last_word(s: str) -> str:
    text = trim(s)
    if len(text) == 0:
        return ""
    start = 0
    for i in 0..len(text):
        c = ord(char_at(text, i))
        if c == 32 || c == 9 || c == 10 || c == 13:
            start = i + 1
    return substr(text, start, len(text) - start)

fn split_part(s: str, sep: str, index: i32) -> str:
    if index < 0 || len(sep) == 0:
        return ""
    rest = s
    idx = 0
    while true:
        if idx == index:
            pos = index_of(rest, sep)
            if pos < 0:
                return rest
            return substr(rest, 0, pos)
        pos = index_of(rest, sep)
        if pos < 0:
            return ""
        rest = substr(rest, pos + len(sep), len(rest) - pos - len(sep))
        idx += 1
    return ""

fn _is_space_c(c: str) -> bool:
    return c == " " || c == "\t" || c == "\n" || c == "\r"

fn word_at(s: str, index: i32) -> str:
    if index < 0:
        return ""
    text = trim(s)
    n = len(text)
    pos = 0
    idx = 0
    while pos < n:
        while pos < n && _is_space_c(char_at(text, pos)):
            pos += 1
        start = pos
        while pos < n && !_is_space_c(char_at(text, pos)):
            pos += 1
        if pos > start:
            if idx == index:
                return substr(text, start, pos - start)
            idx += 1
    return ""

fn drop_first_word(s: str) -> str:
    text = trim(s)
    if text == "":
        return ""
    for i in 0..len(text):
        if _is_space_c(char_at(text, i)):
            return trim(substr(text, i + 1, len(text) - i - 1))
    return ""

fn drop_last_word(s: str) -> str:
    text = trim(s)
    if text == "":
        return ""
    last_space = -1
    for i in 0..len(text):
        if _is_space_c(char_at(text, i)):
            last_space = i
    if last_space < 0:
        return ""
    return trim_end(substr(text, 0, last_space))

fn reverse_words(s: str) -> str:
    text = trim(s)
    if text == "":
        return ""
    out = ""
    end = len(text)
    while end > 0:
        while end > 0 && _is_space_c(char_at(text, end - 1)):
            end -= 1
        stop = end
        while end > 0 && !_is_space_c(char_at(text, end - 1)):
            end -= 1
        if stop > end:
            word = substr(text, end, stop - end)
            if out != "":
                out = out + " "
            out = out + word
    return out

fn contains_word(s: str, word: str) -> bool:
    w = trim(word)
    if w == "":
        return false
    text = trim(s)
    n = len(text)
    pos = 0
    while pos < n:
        while pos < n && _is_space_c(char_at(text, pos)):
            pos += 1
        start = pos
        while pos < n && !_is_space_c(char_at(text, pos)):
            pos += 1
        if pos > start && substr(text, start, pos - start) == w:
            return true
    return false

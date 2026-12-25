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

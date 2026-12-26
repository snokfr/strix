// re - small pattern and character-class helpers.
// Ported subset of Python's re module.

fn is_digit(ch: str) -> bool:
    if len(ch) == 0:
        return false
    return ch >= "0" && ch <= "9"

fn is_alpha(ch: str) -> bool:
    if len(ch) == 0:
        return false
    return (ch >= "a" && ch <= "z") || (ch >= "A" && ch <= "Z")

fn _is_word_char(ch: str) -> bool:
    return is_alpha(ch) || is_digit(ch) || ch == "_"

fn _is_space(ch: str) -> bool:
    return ch == " " || ch == "\t" || ch == "\n" || ch == "\r"

// matches checks a whole string against a tiny pattern: literal characters,
// `.` (any character), `\d` (digit), `\w` (word character), and `\s` (space).
fn _atom(pat: str, j: i32, c: str) -> bool:
    pc = char_at(pat, j)
    if pc == ".":
        return true
    if pc == "\\" && j + 1 < len(pat):
        k = char_at(pat, j + 1)
        if k == "d":
            return is_digit(c)
        if k == "w":
            return _is_word_char(c)
        if k == "s":
            return _is_space(c)
        return c == k
    return c == pc

fn matches(pat: str, text: str) -> bool:
    i = 0
    j = 0
    while i < len(text):
        if j >= len(pat):
            return false
        c = char_at(text, i)
        if !_atom(pat, j, c):
            return false
        if char_at(pat, j) == "\\" && j + 1 < len(pat):
            j += 2
        else:
            j += 1
        i += 1
    return j == len(pat)

fn find_number(s: str) -> str:
    i = 0
    while i < len(s):
        c = char_at(s, i)
        if is_digit(c) || (c == "-" && i + 1 < len(s) && is_digit(char_at(s, i + 1))):
            start = i
            if c == "-":
                i += 1
            while i < len(s) && is_digit(char_at(s, i)):
                i += 1
            return substr(s, start, i - start)
        i += 1
    return ""

fn find_word(s: str) -> str:
    i = 0
    while i < len(s):
        if _is_word_char(char_at(s, i)):
            start = i
            while i < len(s) && _is_word_char(char_at(s, i)):
                i += 1
            return substr(s, start, i - start)
        i += 1
    return ""

fn count_digits(s: str) -> i32:
    n = 0
    for i in 0..len(s):
        if is_digit(char_at(s, i)):
            n += 1
    return n

// is_upper_char is true for one ASCII uppercase letter.
fn is_upper_char(ch: str) -> bool:
    return len(ch) == 1 && ch >= "A" && ch <= "Z"

// is_lower_char is true for one ASCII lowercase letter.
fn is_lower_char(ch: str) -> bool:
    return len(ch) == 1 && ch >= "a" && ch <= "z"

// is_alnum_char is true for one ASCII letter or digit.
fn is_alnum_char(ch: str) -> bool:
    return is_alpha(ch) || is_digit(ch)

// escape_pattern puts a backslash before regex punctuation so the text can be
// matched literally by simple pattern engines.
fn escape_pattern(s: str) -> str:
    bs = chr(92)
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if c == "." || c == bs || c == "+" || c == "*" || c == "?" || c == "[" || c == "]" || c == "^" || c == "$" || c == "(" || c == ")" || c == "|" || ord(c) == 123 || ord(c) == 125:
            out += bs + c
        else:
            out += c
    return out

// digits_only keeps ASCII digits and drops everything else.
fn digits_only(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if is_digit(c):
            out += c
    return out

// normalize_spaces collapses whitespace runs to one space and trims ends.
fn normalize_spaces(s: str) -> str:
    out = ""
    pending = false
    for i in 0..len(s):
        c = char_at(s, i)
        if _is_space(c):
            if out != "":
                pending = true
        elif pending && out != "":
            out += " " + c
            pending = false
        else:
            out += c
            pending = false
    return out

// count_word counts whole-word occurrences, case-sensitive.
fn count_word(s: str, word: str) -> i32:
    if word == "":
        return 0
    wlen = len(word)
    found = 0
    i = 0
    while i + wlen <= len(s):
        if substr(s, i, wlen) == word:
            before_ok = i == 0 || !_is_word_char(char_at(s, i - 1))
            after_ok = i + wlen == len(s) || !_is_word_char(char_at(s, i + wlen))
            if before_ok && after_ok:
                found += 1
                i += wlen
                continue
        i += 1
    return found

// find_all_words returns all word runs joined by commas.
fn find_all_words(s: str) -> str:
    out = ""
    i = 0
    while i < len(s):
        if _is_word_char(char_at(s, i)):
            start = i
            while i < len(s) && _is_word_char(char_at(s, i)):
                i += 1
            if out != "":
                out += ","
            out += substr(s, start, i - start)
        else:
            i += 1
    return out

// find_all_numbers returns all signed integer runs joined by commas.
fn find_all_numbers(s: str) -> str:
    out = ""
    i = 0
    while i < len(s):
        c = char_at(s, i)
        if is_digit(c) || (c == "-" && i + 1 < len(s) && is_digit(char_at(s, i + 1))):
            start = i
            if c == "-":
                i += 1
            while i < len(s) && is_digit(char_at(s, i)):
                i += 1
            if out != "":
                out += ","
            out += substr(s, start, i - start)
        else:
            i += 1
    return out

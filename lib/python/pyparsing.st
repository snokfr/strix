// pyparsing - tiny scanning helpers (pyparsing-inspired subset)
// Ported subset of pyparsing.

fn skip_spaces(text: str) -> i32:
    i = 0
    while i < len(text) && (char_at(text, i) == " " || char_at(text, i) == "\t" || char_at(text, i) == "\n"):
        i += 1
    return i

fn read_integer(text: str) -> str:
    i = skip_spaces(text)
    n = len(text)
    start = i
    if i < n && (char_at(text, i) == "-" || char_at(text, i) == "+"):
        i += 1
    dstart = i
    while i < n:
        o = ord(char_at(text, i))
        if o < 48 || o > 57:
            break
        i += 1
    if i == dstart:
        return ""
    return substr(text, start, i - start)

fn read_identifier(text: str) -> str:
    i = skip_spaces(text)
    n = len(text)
    if i >= n:
        return ""
    c = char_at(text, i)
    o = ord(c)
    first_ok = (o >= 65 && o <= 90) || (o >= 97 && o <= 122) || c == "_"
    if !first_ok:
        return ""
    start = i
    while i < n:
        c = char_at(text, i)
        o = ord(c)
        ok = (o >= 65 && o <= 90) || (o >= 97 && o <= 122) || (o >= 48 && o <= 57) || c == "_"
        if !ok:
            break
        i += 1
    return substr(text, start, i - start)

fn count_digits(text: str) -> i32:
    count = 0
    for i in 0..len(text):
        o = ord(char_at(text, i))
        if o >= 48 && o <= 57:
            count += 1
    return count

fn scan_keyword(text: str, word: str) -> bool:
    return index_of(text, word) >= 0

fn read_word(text: str) -> str:
    i = skip_spaces(text)
    start = i
    n = len(text)
    while i < n:
        c = char_at(text, i)
        if c == " " || c == "\t" || c == "\n" || c == "\r":
            break
        i += 1
    return substr(text, start, i - start)

fn read_float(text: str) -> str:
    i = skip_spaces(text)
    n = len(text)
    start = i
    if i < n && (char_at(text, i) == "-" || char_at(text, i) == "+"):
        i += 1
    digits = 0
    while i < n:
        o = ord(char_at(text, i))
        if o < 48 || o > 57:
            break
        digits += 1
        i += 1
    if i < n && char_at(text, i) == ".":
        j = i + 1
        frac = 0
        while j < n:
            o = ord(char_at(text, j))
            if o < 48 || o > 57:
                break
            frac += 1
            j += 1
        if frac > 0:
            i = j
            digits += frac
        elif digits == 0:
            return ""
    if digits == 0:
        return ""
    if i < n && (char_at(text, i) == "e" || char_at(text, i) == "E"):
        j = i + 1
        if j < n && (char_at(text, j) == "+" || char_at(text, j) == "-"):
            j += 1
        ed = 0
        while j < n:
            o = ord(char_at(text, j))
            if o < 48 || o > 57:
                break
            ed += 1
            j += 1
        if ed > 0:
            i = j
    return substr(text, start, i - start)

fn read_quoted(text: str) -> str:
    i = skip_spaces(text)
    if i >= len(text) || char_at(text, i) != chr(34):
        return ""
    i += 1
    out = ""
    while i < len(text):
        c = char_at(text, i)
        if c == chr(92) && i + 1 < len(text):
            out += char_at(text, i + 1)
            i += 2
        elif c == chr(34):
            return out
        else:
            out += c
            i += 1
    return ""

fn strip_comment(text: str, marker: str) -> str:
    if marker == "":
        return text
    at = index_of(text, marker)
    if at < 0:
        return text
    return trim_end(substr(text, 0, at))

fn count_words(text: str) -> i32:
    count = 0
    in_word = false
    for i in 0..len(text):
        c = char_at(text, i)
        sep = c == " " || c == "\t" || c == "\n" || c == "\r"
        if sep:
            in_word = false
        elif !in_word:
            count += 1
            in_word = true
    return count

fn starts_with_word(text: str, word: str) -> bool:
    if word == "":
        return false
    return read_identifier(text) == word

fn scan_integer_after(text: str, marker: str) -> str:
    at = index_of(text, marker)
    if at < 0:
        return ""
    rest = substr(text, at + len(marker), len(text) - at - len(marker))
    return read_integer(rest)

fn is_blank_text(text: str) -> bool:
    return trim(text) == ""

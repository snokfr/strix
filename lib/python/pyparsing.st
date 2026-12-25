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

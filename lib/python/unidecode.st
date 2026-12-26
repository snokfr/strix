// unidecode - ASCII transliteration for common accents (Unidecode-inspired subset)
// Ported subset of Unidecode.

fn replace_all(text: str, old: str, fresh: str) -> str:
    if len(old) == 0:
        return text
    out = ""
    rest = text
    idx = index_of(rest, old)
    while idx >= 0:
        out = out + substr(rest, 0, idx) + fresh
        rest = substr(rest, idx + len(old), len(rest) - idx - len(old))
        idx = index_of(rest, old)
    return out + rest

fn to_ascii(text: str) -> str:
    s = text
    s = replace_all(s, "é", "e")
    s = replace_all(s, "è", "e")
    s = replace_all(s, "ê", "e")
    s = replace_all(s, "ë", "e")
    s = replace_all(s, "á", "a")
    s = replace_all(s, "à", "a")
    s = replace_all(s, "â", "a")
    s = replace_all(s, "ä", "a")
    s = replace_all(s, "ã", "a")
    s = replace_all(s, "å", "a")
    s = replace_all(s, "í", "i")
    s = replace_all(s, "ì", "i")
    s = replace_all(s, "î", "i")
    s = replace_all(s, "ï", "i")
    s = replace_all(s, "ó", "o")
    s = replace_all(s, "ò", "o")
    s = replace_all(s, "ô", "o")
    s = replace_all(s, "ö", "o")
    s = replace_all(s, "õ", "o")
    s = replace_all(s, "ø", "o")
    s = replace_all(s, "ú", "u")
    s = replace_all(s, "ù", "u")
    s = replace_all(s, "û", "u")
    s = replace_all(s, "ü", "u")
    s = replace_all(s, "ñ", "n")
    s = replace_all(s, "ç", "c")
    s = replace_all(s, "ý", "y")
    s = replace_all(s, "ÿ", "y")
    s = replace_all(s, "ß", "ss")
    s = replace_all(s, "æ", "ae")
    s = replace_all(s, "œ", "oe")
    s = replace_all(s, "É", "E")
    s = replace_all(s, "È", "E")
    s = replace_all(s, "Ê", "E")
    s = replace_all(s, "Á", "A")
    s = replace_all(s, "À", "A")
    s = replace_all(s, "Â", "A")
    s = replace_all(s, "Ä", "A")
    s = replace_all(s, "Ö", "O")
    s = replace_all(s, "Ü", "U")
    s = replace_all(s, "Ñ", "N")
    s = replace_all(s, "Ç", "C")
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if ord(c) < 128:
            out = out + c
    return out

fn is_ascii(text: str) -> bool:
    for i in 0..len(text):
        if ord(char_at(text, i)) >= 128:
            return false
    return true

fn ascii_length(text: str) -> i32:
    count = 0
    for i in 0..len(text):
        if ord(char_at(text, i)) < 128:
            count += 1
    return count

fn normalize_text(text: str) -> str:
    return lower(to_ascii(text))

fn has_non_ascii(text: str) -> bool:
    return !is_ascii(text)

fn count_non_ascii(text: str) -> i32:
    count = 0
    for i in 0..len(text):
        if ord(char_at(text, i)) >= 128:
            count += 1
    return count

fn ascii_ratio(text: str) -> f64:
    if len(text) == 0:
        return 1.0
    return f64(ascii_length(text)) / f64(len(text))

fn strip_non_ascii(text: str) -> str:
    out = ""
    for i in 0..len(text):
        c = char_at(text, i)
        if ord(c) < 128:
            out = out + c
    return out

fn ascii_truncate(text: str, max_len: i32) -> str:
    if max_len <= 0:
        return ""
    a = to_ascii(text)
    if len(a) <= max_len:
        return a
    return substr(a, 0, max_len)

fn slug_ascii(text: str) -> str:
    s = lower(to_ascii(text))
    out = ""
    pending = false
    for i in 0..len(s):
        c = char_at(s, i)
        ok = (c >= "a" && c <= "z") || (c >= "0" && c <= "9")
        if ok:
            if pending && out != "":
                out = out + "-"
            out = out + c
            pending = false
        else:
            pending = true
    return out

// metaphone - Soundex and simplified Metaphone phonetic codes
// Ported subset of Python's metaphone library.

fn soundex_digit(c: str) -> str:
    u = upper(c)
    if u == "B" || u == "F" || u == "P" || u == "V":
        return "1"
    if u == "C" || u == "G" || u == "J" || u == "K" || u == "Q" || u == "S" || u == "X" || u == "Z":
        return "2"
    if u == "D" || u == "T":
        return "3"
    if u == "L":
        return "4"
    if u == "M" || u == "N":
        return "5"
    if u == "R":
        return "6"
    return ""

fn soundex_code(s: str) -> str:
    first = ""
    first_pos = 0
    for i in 0..len(s):
        c = upper(char_at(s, i))
        o = ord(c)
        if o >= 65 && o <= 90:
            first = c
            first_pos = i
            break
    if first == "":
        return "0000"
    code = first
    prev = soundex_digit(first)
    for i in first_pos + 1..len(s):
        c = upper(char_at(s, i))
        o = ord(c)
        if o < 65 || o > 90:
            continue
        d = soundex_digit(c)
        if d == "":
            prev = ""
        elif d != prev:
            code = code + d
            prev = d
    while len(code) < 4:
        code = code + "0"
    if len(code) > 4:
        code = substr(code, 0, 4)
    return code

fn metaphone_code(s: str) -> str:
    // Simplified Metaphone: keep the first letter, drop vowels, fold look-alike sounds.
    out = ""
    for i in 0..len(s):
        c = upper(char_at(s, i))
        o = ord(c)
        if o < 65 || o > 90:
            continue
        if out == "":
            out = c
            continue
        mapped = c
        if c == "C" || c == "G" || c == "Q" || c == "K":
            mapped = "K"
        elif c == "D":
            mapped = "T"
        elif c == "V":
            mapped = "F"
        elif c == "Z":
            mapped = "S"
        elif c == "X":
            mapped = "KS"
        elif c == "A" || c == "E" || c == "I" || c == "O" || c == "U" || c == "H" || c == "W" || c == "Y":
            continue
        if c == "C" && i + 1 < len(s):
            nxt = upper(char_at(s, i + 1))
            if nxt == "H":
                mapped = "X"
            elif nxt == "E" || nxt == "I" || nxt == "Y":
                mapped = "S"
        if ends_with(out, mapped):
            continue
        out = out + mapped
    return out

fn phonetic_match(a: str, b: str) -> bool:
    if trim(a) == "" || trim(b) == "":
        return false
    return soundex_code(a) == soundex_code(b) || metaphone_code(a) == metaphone_code(b)

fn vowel_count(s: str) -> i32:
    n = 0
    for i in 0..len(s):
        c = upper(char_at(s, i))
        if c == "A" || c == "E" || c == "I" || c == "O" || c == "U":
            n += 1
    return n

fn consonant_count(s: str) -> i32:
    n = 0
    for i in 0..len(s):
        c = upper(char_at(s, i))
        o = ord(c)
        if o >= 65 && o <= 90:
            if c != "A" && c != "E" && c != "I" && c != "O" && c != "U":
                n += 1
    return n

fn starts_with_vowel(s: str) -> bool:
    for i in 0..len(s):
        c = upper(char_at(s, i))
        o = ord(c)
        if o >= 65 && o <= 90:
            return c == "A" || c == "E" || c == "I" || c == "O" || c == "U"
    return false

fn ends_with_vowel(s: str) -> bool:
    for i in 0..len(s):
        idx = len(s) - 1 - i
        c = upper(char_at(s, idx))
        o = ord(c)
        if o >= 65 && o <= 90:
            return c == "A" || c == "E" || c == "I" || c == "O" || c == "U"
    return false

fn syllable_estimate(s: str) -> i32:
    count = 0
    in_vowel = false
    for i in 0..len(s):
        c = upper(char_at(s, i))
        o = ord(c)
        if o < 65 || o > 90:
            in_vowel = false
            continue
        isv = c == "A" || c == "E" || c == "I" || c == "O" || c == "U"
        if isv && !in_vowel:
            count += 1
        in_vowel = isv
    if count == 0 && letter_count(s) > 0:
        return 1
    return count

fn letter_count(s: str) -> i32:
    n = 0
    for i in 0..len(s):
        o = ord(upper(char_at(s, i)))
        if o >= 65 && o <= 90:
            n += 1
    return n

fn is_all_letters(s: str) -> bool:
    if len(s) == 0:
        return false
    for i in 0..len(s):
        o = ord(upper(char_at(s, i)))
        if o < 65 || o > 90:
            return false
    return true

fn normalize_word(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = lower(char_at(s, i))
        o = ord(c)
        if o >= 97 && o <= 122:
            out += c
    return out

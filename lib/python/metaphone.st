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

// word2number - turn English number words into whole numbers.
// Ported subset of the word2number package.

fn _small_value(w: str) -> i32:
    switch w:
        case "zero": return 0
        case "one": return 1
        case "two": return 2
        case "three": return 3
        case "four": return 4
        case "five": return 5
        case "six": return 6
        case "seven": return 7
        case "eight": return 8
        case "nine": return 9
        case "ten": return 10
        case "eleven": return 11
        case "twelve": return 12
        case "thirteen": return 13
        case "fourteen": return 14
        case "fifteen": return 15
        case "sixteen": return 16
        case "seventeen": return 17
        case "eighteen": return 18
        case "nineteen": return 19
    return -1

fn _tens_value(w: str) -> i32:
    switch w:
        case "twenty": return 20
        case "thirty": return 30
        case "forty": return 40
        case "fifty": return 50
        case "sixty": return 60
        case "seventy": return 70
        case "eighty": return 80
        case "ninety": return 90
    return -1

fn _word_value(w: str) -> i32:
    s = _small_value(w)
    if s >= 0:
        return s
    t = _tens_value(w)
    if t >= 0:
        return t
    if w == "hundred":
        return 100
    if w == "thousand":
        return 1000
    if w == "million":
        return 1000000
    if w == "and":
        return 0
    return -1

fn word_to_number(s: str) -> i32:
    t = lower(trim(s))
    sign = 1
    if starts_with(t, "minus "):
        sign = -1
        t = trim(substr(t, 6, len(t) - 6))
    elif starts_with(t, "negative "):
        sign = -1
        t = trim(substr(t, 9, len(t) - 9))
    if len(t) == 0:
        return 0
    total = 0
    current = 0
    tok = ""
    for i in 0..=len(t):
        c = " "
        if i < len(t):
            c = char_at(t, i)
        if c == " " || c == "-":
            if len(tok) > 0:
                v = _word_value(tok)
                if v == 1000000:
                    if current == 0:
                        current = 1
                    total += current * 1000000
                    current = 0
                elif v == 1000:
                    if current == 0:
                        current = 1
                    total += current * 1000
                    current = 0
                elif v == 100:
                    if current == 0:
                        current = 1
                    current = current * 100
                elif v > 0:
                    current += v
                elif v < 0:
                    return -1
                tok = ""
        else:
            tok = tok + c
    return sign * (total + current)

fn is_number_word(s: str) -> bool:
    t = lower(trim(s))
    if starts_with(t, "minus "):
        t = trim(substr(t, 6, len(t) - 6))
    elif starts_with(t, "negative "):
        t = trim(substr(t, 9, len(t) - 9))
    if len(t) == 0:
        return false
    numeric = false
    tok = ""
    for i in 0..=len(t):
        c = " "
        if i < len(t):
            c = char_at(t, i)
        if c == " " || c == "-":
            if len(tok) > 0:
                if _word_value(tok) < 0:
                    return false
                if _small_value(tok) >= 0 || _tens_value(tok) >= 0 || tok == "hundred" || tok == "thousand" || tok == "million":
                    numeric = true
                tok = ""
        else:
            tok = tok + c
    return numeric

fn digits_from_words(s: str) -> str:
    t = lower(trim(s))
    out = ""
    tok = ""
    for i in 0..=len(t):
        c = " "
        if i < len(t):
            c = char_at(t, i)
        if c == " " || c == "-":
            if len(tok) > 0:
                v = _small_value(tok)
                if v >= 0 && v <= 9:
                    out = out + str(v)
                elif tok != "and":
                    return ""
                tok = ""
        else:
            tok = tok + c
    return out

fn number_words_sum(a: str, b: str) -> i32:
    va = word_to_number(a)
    vb = word_to_number(b)
    if va < 0 || vb < 0:
        return -1
    return va + vb

fn number_words_cmp(a: str, b: str) -> i32:
    va = word_to_number(a)
    vb = word_to_number(b)
    if va < vb:
        return -1
    if va > vb:
        return 1
    return 0

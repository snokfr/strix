// num2words - turn whole numbers into English words.
// Ported subset of the num2words package (0 to 2,147,483,647).

fn _small(n: i32) -> str:
    switch n:
        case 0: return "zero"
        case 1: return "one"
        case 2: return "two"
        case 3: return "three"
        case 4: return "four"
        case 5: return "five"
        case 6: return "six"
        case 7: return "seven"
        case 8: return "eight"
        case 9: return "nine"
        case 10: return "ten"
        case 11: return "eleven"
        case 12: return "twelve"
        case 13: return "thirteen"
        case 14: return "fourteen"
        case 15: return "fifteen"
        case 16: return "sixteen"
        case 17: return "seventeen"
        case 18: return "eighteen"
        case 19: return "nineteen"
    return ""

fn _tens(n: i32) -> str:
    switch n:
        case 2: return "twenty"
        case 3: return "thirty"
        case 4: return "forty"
        case 5: return "fifty"
        case 6: return "sixty"
        case 7: return "seventy"
        case 8: return "eighty"
        case 9: return "ninety"
    return ""

fn _join(a: str, b: str) -> str:
    if len(a) == 0:
        return b
    if len(b) == 0:
        return a
    return a + " " + b

fn _under100(n: i32) -> str:
    if n < 20:
        return _small(n)
    t = n / 10
    r = n % 10
    if r == 0:
        return _tens(t)
    return _tens(t) + "-" + _small(r)

fn _under1000(n: i32) -> str:
    if n < 100:
        return _under100(n)
    h = n / 100
    r = n % 100
    head = _small(h) + " hundred"
    if r == 0:
        return head
    return head + " " + _under100(r)

fn to_words(n: i32) -> str:
    if n == 0:
        return "zero"
    if n < 0:
        return "minus " + to_words(-n)
    out = ""
    billions = n / 1000000000
    if billions > 0:
        out = _join(out, _small(billions) + " billion")
        n = n % 1000000000
    millions = n / 1000000
    if millions > 0:
        out = _join(out, _under1000(millions) + " million")
        n = n % 1000000
    thousands = n / 1000
    if thousands > 0:
        out = _join(out, _under1000(thousands) + " thousand")
        n = n % 1000
    if n > 0:
        out = _join(out, _under1000(n))
    return out

fn ordinal_words(n: i32) -> str:
    if n == 0:
        return "zeroth"
    w = to_words(n)
    if ends_with(w, "twelve"):
        return substr(w, 0, len(w) - 6) + "twelfth"
    if ends_with(w, "one"):
        return substr(w, 0, len(w) - 3) + "first"
    if ends_with(w, "two"):
        return substr(w, 0, len(w) - 3) + "second"
    if ends_with(w, "three"):
        return substr(w, 0, len(w) - 5) + "third"
    if ends_with(w, "five"):
        return substr(w, 0, len(w) - 4) + "fifth"
    if ends_with(w, "eight"):
        return substr(w, 0, len(w) - 5) + "eighth"
    if ends_with(w, "nine"):
        return substr(w, 0, len(w) - 4) + "ninth"
    if ends_with(w, "y"):
        return substr(w, 0, len(w) - 1) + "ieth"
    return w + "th"

fn digits_to_words(n: i32) -> str:
    if n == 0:
        return "zero"
    if n < 0:
        return "minus " + digits_to_words(-n)
    s = str(n)
    out = ""
    for i in 0..len(s):
        d = parse_int(char_at(s, i))
        out = _join(out, _small(d))
    return out

fn currency_words(cents: i32, name: str) -> str:
    sign = ""
    v = cents
    if v < 0:
        sign = "minus "
        v = -v
    dollars = v / 100
    rest = v % 100
    return sign + to_words(dollars) + " " + name + " and " + to_words(rest) + " cents"

fn approx_words(n: i32) -> str:
    if n < 0:
        return "minus " + approx_words(-n)
    r = (n + 5) / 10 * 10
    if r == 0:
        return "zero"
    return "about " + to_words(r)

fn ordinal_suffix(n: i32) -> str:
    a = abs(n) % 100
    if a >= 11 && a <= 13:
        return str(n) + "th"
    last = abs(n) % 10
    if last == 1:
        return str(n) + "st"
    if last == 2:
        return str(n) + "nd"
    if last == 3:
        return str(n) + "rd"
    return str(n) + "th"

fn count_letters(n: i32) -> i32:
    w = to_words(n)
    count = 0
    for i in 0..len(w):
        o = ord(char_at(w, i))
        if (o >= 65 && o <= 90) || (o >= 97 && o <= 122):
            count += 1
    return count

fn vowel_count(n: i32) -> i32:
    w = lower(to_words(n))
    count = 0
    for i in 0..len(w):
        c = char_at(w, i)
        if c == "a" || c == "e" || c == "i" || c == "o" || c == "u":
            count += 1
    return count

fn letter_value_sum(n: i32) -> i32:
    w = lower(to_words(n))
    total = 0
    for i in 0..len(w):
        o = ord(char_at(w, i))
        if o >= 97 && o <= 122:
            total += o - 96
    return total

fn longest_word_len(n: i32) -> i32:
    w = to_words(n)
    best = 0
    cur = 0
    for i in 0..len(w):
        c = char_at(w, i)
        if c == " " || c == "-":
            if cur > best:
                best = cur
            cur = 0
        else:
            cur += 1
    if cur > best:
        best = cur
    return best

fn to_words_money(cents: i32) -> str:
    v = cents
    sign = ""
    if v < 0:
        sign = "minus "
        v = -v
    dollars = v / 100
    rest = v % 100
    unit = "dollars"
    if dollars == 1:
        unit = "dollar"
    cent_unit = "cents"
    if rest == 1:
        cent_unit = "cent"
    return sign + to_words(dollars) + " " + unit + " and " + to_words(rest) + " " + cent_unit

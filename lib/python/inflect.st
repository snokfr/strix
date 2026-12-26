// inflect - English plurals, articles, ordinals, and snake_case names.
// Ported subset of the inflect package.

fn _is_vowel(c: str) -> bool:
    return c == "a" || c == "e" || c == "i" || c == "o" || c == "u"

fn pluralize(word: str) -> str:
    if len(word) == 0:
        return ""
    w = lower(word)
    if len(w) >= 2 && char_at(w, len(w) - 1) == "y" && !_is_vowel(char_at(w, len(w) - 2)):
        return substr(word, 0, len(word) - 1) + "ies"
    if ends_with(w, "s") || ends_with(w, "x") || ends_with(w, "z") || ends_with(w, "ch") || ends_with(w, "sh"):
        return word + "es"
    return word + "s"

fn singularize(word: str) -> str:
    if len(word) == 0:
        return ""
    w = lower(word)
    if ends_with(w, "ies") && len(w) > 3:
        return substr(word, 0, len(word) - 3) + "y"
    if ends_with(w, "ches") || ends_with(w, "shes") || ends_with(w, "xes") || ends_with(w, "zes") || ends_with(w, "sses"):
        return substr(word, 0, len(word) - 2)
    if ends_with(w, "us") || ends_with(w, "ss"):
        return word
    if ends_with(w, "s") && len(w) > 1:
        return substr(word, 0, len(word) - 1)
    return word

fn article(word: str) -> str:
    w = lower(word)
    if len(w) == 0:
        return "a"
    if starts_with(w, "hour") || starts_with(w, "honest") || starts_with(w, "honor") || starts_with(w, "heir"):
        return "an"
    if starts_with(w, "university") || starts_with(w, "user") || starts_with(w, "unit") || starts_with(w, "union") || starts_with(w, "unique") || starts_with(w, "european") || starts_with(w, "one"):
        return "a"
    if _is_vowel(char_at(w, 0)):
        return "an"
    return "a"

fn ordinal(n: i32) -> str:
    m = n % 100
    if m < 0:
        m = -m
    if m >= 11 && m <= 13:
        return str(n) + "th"
    last = m % 10
    if last == 1:
        return str(n) + "st"
    if last == 2:
        return str(n) + "nd"
    if last == 3:
        return str(n) + "rd"
    return str(n) + "th"

fn underscore(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        lc = lower(c)
        if lc != c:
            if len(out) > 0 && !ends_with(out, "_"):
                out = out + "_"
            out = out + lc
        elif c == "-" || c == " ":
            if len(out) > 0 && !ends_with(out, "_"):
                out = out + "_"
        else:
            out = out + c
    return lower(out)

fn camelize(s: str) -> str:
    out = ""
    cap = false
    for i in 0..len(s):
        c = char_at(s, i)
        if c == "_" || c == "-" || c == " ":
            cap = true
            continue
        if len(out) == 0:
            out += lower(c)
        elif cap:
            out += upper(c)
            cap = false
        else:
            out += lower(c)
    return out

fn pascalize(s: str) -> str:
    out = ""
    cap = true
    for i in 0..len(s):
        c = char_at(s, i)
        if c == "_" || c == "-" || c == " ":
            cap = true
            continue
        if cap:
            out += upper(c)
            cap = false
        else:
            out += lower(c)
    return out

fn dasherize(s: str) -> str:
    return replace(underscore(s), "_", "-")

fn titleize(s: str) -> str:
    out = ""
    cap = true
    for i in 0..len(s):
        c = char_at(s, i)
        if c == "_" || c == "-" || c == " ":
            if len(out) > 0 && !ends_with(out, " "):
                out += " "
            cap = true
        elif cap:
            out += upper(c)
            cap = false
        else:
            out += lower(c)
    return trim(out)

fn pluralize_phrase(phrase: str) -> str:
    p = trim(phrase)
    if p == "":
        return ""
    last = len(p) - 1 - index_of(reverse(p), " ")
    if last >= len(p):
        return pluralize(p)
    return substr(p, 0, last + 1) + pluralize(substr(p, last + 1, len(p) - last - 1))

fn singularize_phrase(phrase: str) -> str:
    p = trim(phrase)
    if p == "":
        return ""
    last = len(p) - 1 - index_of(reverse(p), " ")
    if last >= len(p):
        return singularize(p)
    return substr(p, 0, last + 1) + singularize(substr(p, last + 1, len(p) - last - 1))

fn indefinite_phrase(word: str) -> str:
    w = trim(word)
    if w == "":
        return ""
    return article(w) + " " + w

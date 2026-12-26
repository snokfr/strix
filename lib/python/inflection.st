// inflection - English plural and case helpers for identifiers and words
// Ported subset of Python's inflection library.

fn is_vowel(c: str) -> bool:
    return c == "a" || c == "e" || c == "i" || c == "o" || c == "u"

fn pluralize(word: str) -> str:
    w = lower(word)
    if w == "person":
        return "people"
    if w == "child":
        return "children"
    if w == "man":
        return "men"
    if w == "woman":
        return "women"
    if w == "tooth":
        return "teeth"
    if w == "foot":
        return "feet"
    if w == "mouse":
        return "mice"
    if w == "goose":
        return "geese"
    if ends_with(w, "s") || ends_with(w, "x") || ends_with(w, "z") || ends_with(w, "ch") || ends_with(w, "sh"):
        return word + "es"
    if ends_with(w, "y") && len(w) > 1 && !is_vowel(char_at(w, len(w) - 2)):
        return substr(word, 0, len(word) - 1) + "ies"
    if ends_with(w, "fe") && len(w) > 2:
        return substr(word, 0, len(word) - 2) + "ves"
    if ends_with(w, "f") && len(w) > 1 && w != "roof" && w != "chief":
        return substr(word, 0, len(word) - 1) + "ves"
    return word + "s"

fn singularize(word: str) -> str:
    w = lower(word)
    if w == "people":
        return "person"
    if w == "children":
        return "child"
    if w == "men":
        return "man"
    if w == "women":
        return "woman"
    if w == "teeth":
        return "tooth"
    if w == "feet":
        return "foot"
    if w == "mice":
        return "mouse"
    if w == "geese":
        return "goose"
    if ends_with(w, "ies") && len(w) > 3:
        return substr(word, 0, len(word) - 3) + "y"
    if ends_with(w, "ves") && len(w) > 3:
        return substr(word, 0, len(word) - 3) + "fe"
    if ends_with(w, "ches") || ends_with(w, "shes") || ends_with(w, "xes") || ends_with(w, "zes") || ends_with(w, "sses"):
        return substr(word, 0, len(word) - 2)
    if ends_with(w, "s") && !ends_with(w, "ss") && len(w) > 1:
        return substr(word, 0, len(word) - 1)
    return word

fn camelize(s: str, upper_first: bool) -> str:
    out = ""
    cap = upper_first
    for i in 0..len(s):
        c = char_at(s, i)
        if c == "_" || c == " " || c == "-":
            cap = true
            continue
        if cap:
            out += upper(c)
            cap = false
        else:
            out += c
    return out

fn underscore(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        o = ord(c)
        if o >= 65 && o <= 90:
            if i > 0:
                out += "_"
            out += lower(c)
        elif c == "-" || c == " ":
            out += "_"
        else:
            out += c
    return out

fn humanize(s: str) -> str:
    t = underscore(s)
    out = ""
    for i in 0..len(t):
        c = char_at(t, i)
        if c == "_":
            out += " "
        else:
            out += c
    if len(out) == 0:
        return ""
    return upper(char_at(out, 0)) + substr(out, 1, len(out) - 1)

fn ordinalize(n: i32) -> str:
    a = n
    if a < 0:
        a = -a
    last2 = a % 100
    if last2 >= 11 && last2 <= 13:
        return str(n) + "th"
    last = a % 10
    if last == 1:
        return str(n) + "st"
    if last == 2:
        return str(n) + "nd"
    if last == 3:
        return str(n) + "rd"
    return str(n) + "th"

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

fn dasherize(s: str) -> str:
    return replace(underscore(s), "_", "-")

fn parameterize(s: str) -> str:
    t = lower(trim(s))
    out = ""
    for i in 0..len(t):
        c = char_at(t, i)
        o = ord(c)
        alnum = (o >= 97 && o <= 122) || (o >= 48 && o <= 57)
        if alnum:
            out += c
        elif len(out) > 0 && !ends_with(out, "-"):
            out += "-"
    while ends_with(out, "-"):
        out = substr(out, 0, len(out) - 1)
    return out

fn tableize(s: str) -> str:
    u = underscore(s)
    last = -1
    for i in 0..len(u):
        if char_at(u, i) == "_":
            last = i
    if last < 0:
        return pluralize(u)
    return substr(u, 0, last + 1) + pluralize(substr(u, last + 1, len(u) - last - 1))

fn classify(s: str) -> str:
    return camelize(singularize(underscore(s)), true)

fn foreign_key(s: str) -> str:
    return singularize(underscore(s)) + "_id"

fn ordinal_suffix(n: i32) -> str:
    a = n
    if a < 0:
        a = -a
    last2 = a % 100
    if last2 >= 11 && last2 <= 13:
        return "th"
    last = a % 10
    if last == 1:
        return "st"
    if last == 2:
        return "nd"
    if last == 3:
        return "rd"
    return "th"

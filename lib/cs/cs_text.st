// cs_text - word and line helpers
// Ported subset of .NET System.Text text utilities.

fn reverse_words(s: str) -> str:
    out = ""
    end = len(s)
    while end > 0:
        while end > 0 && char_at(s, end - 1) == " ":
            end -= 1
        if end == 0:
            break
        start = end
        while start > 0 && char_at(s, start - 1) != " ":
            start -= 1
        word = substr(s, start, end - start)
        if len(out) > 0:
            out = out + " "
        out = out + word
        end = start
    return out

fn clean_lower(s: str) -> str:
    out = ""
    i = 0
    while i < len(s):
        c = char_at(s, i)
        ok = (c >= "a" && c <= "z") || (c >= "A" && c <= "Z") || (c >= "0" && c <= "9")
        if ok:
            out = out + lower(c)
        i += 1
    return out

fn is_palindrome(s: str) -> bool:
    clean = clean_lower(s)
    i = 0
    j = len(clean) - 1
    while i < j:
        if char_at(clean, i) != char_at(clean, j):
            return false
        i += 1
        j -= 1
    return true

fn count_words(s: str) -> i32:
    count = 0
    in_word = false
    i = 0
    while i < len(s):
        c = char_at(s, i)
        if c == " " || c == "\t" || c == "\n" || c == "\r":
            in_word = false
        elif !in_word:
            count += 1
            in_word = true
        i += 1
    return count

fn initials(s: str) -> str:
    out = ""
    at_start = true
    i = 0
    while i < len(s):
        c = char_at(s, i)
        if c == " " || c == "\t" || c == "\n":
            at_start = true
        elif at_start:
            out = out + upper(c)
            at_start = false
        i += 1
    return out

fn count_lines(s: str) -> i32:
    if len(s) == 0:
        return 0
    n = 1
    i = 0
    while i < len(s):
        if char_at(s, i) == "\n":
            n += 1
        i += 1
    return n

fn kebab_case(s: str) -> str:
    out = ""
    i = 0
    while i < len(s):
        c = char_at(s, i)
        if c == " " || c == "_":
            out = out + "-"
        else:
            out = out + lower(c)
        i += 1
    return out

fn title_case(s: str) -> str:
    out = ""
    at_start = true
    for i in 0..len(s):
        c = char_at(s, i)
        if c == " " || c == "\t" || c == "\n" || c == "\r":
            out = out + c
            at_start = true
        elif at_start:
            out = out + upper(c)
            at_start = false
        else:
            out = out + lower(c)
    return out

fn snake_case(s: str) -> str:
    out = ""
    pending = false
    for i in 0..len(s):
        c = lower(char_at(s, i))
        ok = (c >= "a" && c <= "z") || (c >= "0" && c <= "9")
        if ok:
            if pending && out != "":
                out = out + "_"
            out = out + c
            pending = false
        else:
            pending = true
    return out

fn pascal_case(s: str) -> str:
    out = ""
    at_start = true
    for i in 0..len(s):
        c = char_at(s, i)
        if c == " " || c == "\t" || c == "\n" || c == "_" || c == "-":
            at_start = true
        elif at_start:
            out = out + upper(c)
            at_start = false
        else:
            out = out + lower(c)
    return out

fn trim_lines(s: str) -> str:
    out = ""
    start = 0
    for i in 0..=len(s):
        at_end = i == len(s)
        if at_end || char_at(s, i) == "\n":
            line = trim(substr(s, start, i - start))
            if out != "":
                out = out + "\n"
            out = out + line
            start = i + 1
    return out

fn normalize_spaces(s: str) -> str:
    out = ""
    pending = false
    for i in 0..len(s):
        c = char_at(s, i)
        ws = c == " " || c == "\t" || c == "\n" || c == "\r"
        if ws:
            pending = true
        else:
            if pending && out != "":
                out = out + " "
            out = out + c
            pending = false
    return out

fn is_upper(s: str) -> bool:
    has_letter = false
    for i in 0..len(s):
        c = char_at(s, i)
        if c >= "a" && c <= "z":
            return false
        if c >= "A" && c <= "Z":
            has_letter = true
    return has_letter

fn is_lower(s: str) -> bool:
    has_letter = false
    for i in 0..len(s):
        c = char_at(s, i)
        if c >= "A" && c <= "Z":
            return false
        if c >= "a" && c <= "z":
            has_letter = true
    return has_letter

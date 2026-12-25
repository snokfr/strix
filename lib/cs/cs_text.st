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

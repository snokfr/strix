// html - escape, unescape, and strip HTML tags.
// Ported subset of Python's html module.

fn escape_html(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if c == "&":
            out = out + "&amp;"
        elif c == "<":
            out = out + "&lt;"
        elif c == ">":
            out = out + "&gt;"
        elif c == "\"":
            out = out + "&quot;"
        elif c == "'":
            out = out + "&#x27;"
        else:
            out = out + c
    return out

fn unescape_html(s: str) -> str:
    out = ""
    i = 0
    n = len(s)
    while i < n:
        if char_at(s, i) == "&":
            if substr(s, i, 5) == "&amp;":
                out = out + "&"
                i += 5
            elif substr(s, i, 4) == "&lt;":
                out = out + "<"
                i += 4
            elif substr(s, i, 4) == "&gt;":
                out = out + ">"
                i += 4
            elif substr(s, i, 6) == "&quot;":
                out = out + "\""
                i += 6
            elif substr(s, i, 5) == "&apos;":
                out = out + "'"
                i += 5
            elif substr(s, i, 6) == "&#x27;":
                out = out + "'"
                i += 6
            elif substr(s, i, 6) == "&nbsp;":
                out = out + " "
                i += 6
            elif substr(s, i, 2) == "&#":
                window = substr(s, i, 12)
                j = index_of(window, ";")
                if j > 2 && char_at(s, i + 2) != "x":
                    code = parse_int(substr(s, i + 2, j - 2))
                    out = out + chr(code)
                    i = i + j + 1
                else:
                    out = out + "&"
                    i += 1
            else:
                out = out + "&"
                i += 1
        else:
            out = out + char_at(s, i)
            i += 1
    return out

fn strip_tags(s: str) -> str:
    out = ""
    i = 0
    n = len(s)
    while i < n:
        if char_at(s, i) == "<":
            while i < n && char_at(s, i) != ">":
                i += 1
            if i < n:
                i += 1
        else:
            out = out + char_at(s, i)
            i += 1
    return out

fn tag_name(s: str) -> str:
    at = index_of(s, "<")
    if at < 0:
        return ""
    i = at + 1
    if i < len(s) && (char_at(s, i) == "/" || char_at(s, i) == "!"):
        i += 1
    out = ""
    while i < len(s):
        c = char_at(s, i)
        o = ord(c)
        is_letter_digit = (o >= 65 && o <= 90) || (o >= 97 && o <= 122) || (o >= 48 && o <= 57) || c == "-" || c == "_"
        if !is_letter_digit:
            break
        out = out + c
        i += 1
    return lower(out)

fn word_count(s: str) -> i32:
    text = strip_tags(s)
    n = 0
    in_word = false
    for i in 0..len(text):
        c = char_at(text, i)
        if c == " " || c == "\t" || c == "\n" || c == "\r":
            in_word = false
        elif !in_word:
            n += 1
            in_word = true
    return n

fn is_self_closing(tag: str) -> bool:
    return ends_with(trim(tag), "/>")

fn has_attribute(tag: str, name: str) -> bool:
    t = lower(tag)
    key = lower(trim(name))
    if key == "":
        return false
    return contains(t, " " + key + "=") || contains(t, " " + key + " ") || contains(t, " " + key + ">")

fn extract_attr(tag: str, name: str) -> str:
    t = lower(tag)
    key = lower(trim(name))
    if key == "":
        return ""
    pos = index_of(t, key)
    while pos >= 0:
        after = pos + len(key)
        while after < len(t) && char_at(t, after) == " ":
            after += 1
        if after < len(t) && char_at(t, after) == "=":
            j = after + 1
            while j < len(t) && char_at(t, j) == " ":
                j += 1
            if j < len(t):
                q = char_at(t, j)
                if q == "\"" || q == "'":
                    close_rel = index_of(substr(t, j + 1, len(t) - j - 1), q)
                    if close_rel >= 0:
                        return substr(tag, j + 1, close_rel)
                    return ""
                k = j
                while k < len(t) && char_at(t, k) != " " && char_at(t, k) != ">" && char_at(t, k) != "/":
                    k += 1
                return substr(tag, j, k - j)
        next_start = pos + len(key)
        more = index_of(substr(t, next_start, len(t) - next_start), key)
        if more < 0:
            return ""
        pos = next_start + more
    return ""

fn text_content(html: str) -> str:
    return trim(unescape_html(strip_tags(html)))

fn heading_level(tag: str) -> i32:
    t = tag_name(tag)
    if len(t) == 2 && char_at(t, 0) == "h":
        o = ord(char_at(t, 1))
        if o >= 49 && o <= 54:
            return o - 48
    return 0

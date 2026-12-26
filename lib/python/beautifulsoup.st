// beautifulsoup - small HTML text helpers (strip tags, attributes)
// Ported subset of Python's beautifulsoup4 package.

// strip_tags removes every <...> tag and keeps the text between tags.
fn strip_tags(html: str) -> str:
    out = ""
    inside = false
    for i in 0..len(html):
        c = char_at(html, i)
        if c == "<":
            inside = true
        elif c == ">":
            inside = false
        elif !inside:
            out = out + c
    return out

fn get_text(html: str) -> str:
    return trim(strip_tags(html))

fn has_tag(html: str, tag: str) -> bool:
    if tag == "":
        return false
    return contains(html, "<" + tag)

// attribute reads the first value of attr, with double or single quotes.
fn attribute(html: str, attr: str) -> str:
    key = attr + "=\""
    i = index_of(html, key)
    quote = "\""
    if i < 0:
        key = attr + "='"
        i = index_of(html, key)
        quote = "'"
    if i < 0:
        return ""
    start = i + len(key)
    rest = substr(html, start, len(html) - start)
    end = index_of(rest, quote)
    if end < 0:
        return ""
    return substr(rest, 0, end)

fn count_occurrences(text: str, needle: str) -> i32:
    if needle == "":
        return 0
    count = 0
    pos = 0
    while pos < len(text):
        i = index_of(substr(text, pos, len(text) - pos), needle)
        if i < 0:
            break
        count += 1
        pos = pos + i + len(needle)
    return count

// count_tag counts opening and closing tags that start with <tag.
fn count_tag(html: str, tag: str) -> i32:
    if tag == "":
        return 0
    return count_occurrences(html, "<" + tag)

fn _add_csv(out: str, name: str) -> str:
    if len(name) == 0:
        return out
    if len(out) == 0:
        return name
    if contains("," + out + ",", "," + name + ","):
        return out
    return out + "," + name

// tags_of lists unique opening tag names in lower case.
fn tags_of(html: str) -> str:
    low = lower(html)
    out = ""
    i = 0
    n = len(low)
    while i < n:
        if char_at(low, i) == "<":
            j = i + 1
            if j < n && (char_at(low, j) == "/" || char_at(low, j) == "!" || char_at(low, j) == "?"):
                while j < n && char_at(low, j) != ">":
                    j += 1
                i = j + 1
                continue
            start = j
            while j < n:
                c = char_at(low, j)
                o = ord(c)
                if c == ">" || c == "/" || c == " " || o == 9 || o == 10 || o == 13:
                    break
                j += 1
            if j > start:
                out = _add_csv(out, substr(low, start, j - start))
            while j < n && char_at(low, j) != ">":
                j += 1
            i = j + 1
        else:
            i += 1
    return out

// count_open_tag counts opening tags whose name matches exactly.
fn count_open_tag(html: str, tag: str) -> i32:
    t = lower(trim(tag))
    if t == "":
        return 0
    low = lower(html)
    needle = "<" + t
    n = 0
    pos = 0
    while pos < len(low):
        i = index_of(substr(low, pos, len(low) - pos), needle)
        if i < 0:
            break
        at = pos + i + len(needle)
        ok = false
        if at >= len(low):
            ok = true
        else:
            c = char_at(low, at)
            o = ord(c)
            if c == ">" || c == "/" || c == " " || o == 9 || o == 10 || o == 13:
                ok = true
        if ok:
            n += 1
        pos = pos + i + len(needle)
    return n

// text_of_tag returns the text inside the first matching tag pair.
fn text_of_tag(html: str, tag: str) -> str:
    t = lower(trim(tag))
    if t == "":
        return ""
    low = lower(html)
    needle = "<" + t
    found = false
    after = 0
    pos = 0
    while pos < len(low):
        rel = index_of(substr(low, pos, len(low) - pos), needle)
        if rel < 0:
            break
        at = pos + rel
        next_at = at + len(needle)
        if next_at < len(low):
            c = char_at(low, next_at)
            o = ord(c)
            if c == ">" || c == "/" || c == " " || o == 9 || o == 10 || o == 13:
                found = true
                after = next_at
                break
        pos = next_at
    if !found:
        return ""
    gt = index_of(substr(low, after, len(low) - after), ">")
    if gt < 0:
        return ""
    start = after + gt + 1
    close = "</" + t + ">"
    end = index_of(substr(low, start, len(low) - start), close)
    if end < 0:
        return ""
    return trim(strip_tags(substr(html, start, end)))

// links collects all href values from double- or single-quoted attributes.
fn links(html: str) -> str:
    low = lower(html)
    out = ""
    pos = 0
    while pos < len(low):
        rel = index_of(substr(low, pos, len(low) - pos), "href=")
        if rel < 0:
            break
        i = pos + rel + 5
        while i < len(low) && (char_at(low, i) == " " || ord(char_at(low, i)) == 9):
            i += 1
        if i >= len(low):
            break
        q = char_at(low, i)
        if q == chr(34) || q == chr(39):
            i += 1
            start = i
            while i < len(low) && char_at(low, i) != q:
                i += 1
            out = _add_csv(out, substr(html, start, i - start))
            pos = i + 1
        else:
            start = i
            while i < len(low) && char_at(low, i) != " " && char_at(low, i) != ">" && ord(char_at(low, i)) != 9:
                i += 1
            out = _add_csv(out, substr(html, start, i - start))
            pos = i
    return out

fn has_attribute(html: str, attr: str) -> bool:
    a = lower(trim(attr))
    if a == "":
        return false
    low = lower(html)
    return contains(low, a + "=") || contains(low, a + " =")

fn normalize_text(html: str) -> str:
    s = get_text(html)
    out = ""
    pending = false
    for i in 0..len(s):
        c = char_at(s, i)
        o = ord(c)
        if c == " " || o == 9 || o == 10 || o == 13:
            if len(out) > 0:
                pending = true
        else:
            if pending:
                out = out + " "
                pending = false
            out = out + c
    return trim(out)

fn text_length(html: str) -> i32:
    return len(get_text(html))

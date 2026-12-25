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

fn text_length(html: str) -> i32:
    return len(get_text(html))

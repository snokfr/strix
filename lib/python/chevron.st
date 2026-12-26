// chevron - Mustache-style templates with {{ key }} tags and comments
// Ported subset of Python's chevron library.

fn open_tag() -> str:
    return chr(123) + chr(123)

fn close_tag() -> str:
    return chr(125) + chr(125)

fn replace_all(s: str, old: str, new: str) -> str:
    if old == "":
        return s
    out = ""
    i = 0
    n = len(s)
    while i < n:
        pos = index_of(substr(s, i, n - i), old)
        if pos < 0:
            out += substr(s, i, n - i)
            return out
        out += substr(s, i, pos) + new
        i += pos + len(old)
    return out

fn has_key(tpl: str, key: str) -> bool:
    o = open_tag()
    c = close_tag()
    if index_of(tpl, o + key + c) >= 0:
        return true
    return index_of(tpl, o + " " + key + " " + c) >= 0

fn render(tpl: str, key: str, value: str) -> str:
    o = open_tag()
    c = close_tag()
    out = replace_all(tpl, o + " " + key + " " + c, value)
    out = replace_all(out, o + key + c, value)
    return out

fn render_two(tpl: str, key1: str, value1: str, key2: str, value2: str) -> str:
    return render(render(tpl, key1, value1), key2, value2)

fn strip_comments(tpl: str) -> str:
    o = open_tag() + "!"
    c = close_tag()
    out = ""
    i = 0
    n = len(tpl)
    while i < n:
        pos = index_of(substr(tpl, i, n - i), o)
        if pos < 0:
            out += substr(tpl, i, n - i)
            return out
        out += substr(tpl, i, pos)
        i += pos + len(o)
        end = index_of(substr(tpl, i, n - i), c)
        if end < 0:
            return out
        i += end + len(c)
    return out

fn escape_html(s: str) -> str:
    t = replace_all(s, "&", "&amp;")
    t = replace_all(t, "<", "&lt;")
    t = replace_all(t, ">", "&gt;")
    t = replace_all(t, "\"", "&quot;")
    return replace_all(t, "'", "&#39;")

fn has_any_tag(tpl: str) -> bool:
    return index_of(tpl, open_tag()) >= 0

fn tag_count(tpl: str) -> i32:
    o = open_tag()
    n = 0
    i = 0
    while i < len(tpl):
        p = index_of(substr(tpl, i, len(tpl) - i), o)
        if p < 0:
            return n
        n += 1
        i = i + p + len(o)
    return n

fn strip_tags(tpl: str) -> str:
    o = open_tag()
    c = close_tag()
    out = ""
    i = 0
    n = len(tpl)
    while i < n:
        p = index_of(substr(tpl, i, n - i), o)
        if p < 0:
            out += substr(tpl, i, n - i)
            return out
        out += substr(tpl, i, p)
        j = i + p + len(o)
        e = index_of(substr(tpl, j, n - j), c)
        if e < 0:
            return out
        i = j + e + len(c)
    return out

fn _section_tag(key: str, closed: bool) -> str:
    mark = "#"
    if closed:
        mark = "/"
    return open_tag() + mark + key + close_tag()

// render_section replaces {{#key}}...{{/key}} with body when the section
// exists; a missing or unclosed section leaves the template unchanged.
fn render_section(tpl: str, key: str, body: str) -> str:
    o = _section_tag(key, false)
    c = _section_tag(key, true)
    p = index_of(tpl, o)
    if p < 0:
        return tpl
    rest_start = p + len(o)
    q = index_of(substr(tpl, rest_start, len(tpl) - rest_start), c)
    if q < 0:
        return tpl
    q = rest_start + q
    return substr(tpl, 0, p) + body + substr(tpl, q + len(c), len(tpl) - q - len(c))

fn render_section_if(tpl: str, key: str, show: bool, body: str) -> str:
    if show:
        return render_section(tpl, key, body)
    return render_section(tpl, key, "")

fn render_default(tpl: str, key: str, value: str, fallback: str) -> str:
    chosen = value
    if chosen == "":
        chosen = fallback
    return render(tpl, key, chosen)

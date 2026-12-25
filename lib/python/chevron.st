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

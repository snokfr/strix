// xml - Escape text and build simple XML tags and attributes
// Ported subset of Python's xml package.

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

fn escape_text(s: str) -> str:
    t = replace_all(s, "&", "&amp;")
    t = replace_all(t, "<", "&lt;")
    t = replace_all(t, ">", "&gt;")
    t = replace_all(t, "\"", "&quot;")
    return replace_all(t, "'", "&apos;")

fn unescape_text(s: str) -> str:
    t = replace_all(s, "&lt;", "<")
    t = replace_all(t, "&gt;", ">")
    t = replace_all(t, "&quot;", "\"")
    t = replace_all(t, "&apos;", "'")
    return replace_all(t, "&amp;", "&")

fn is_valid_tag(name: str) -> bool:
    if len(name) == 0:
        return false
    o = ord(char_at(name, 0))
    first_ok = (o >= 65 && o <= 90) || (o >= 97 && o <= 122) || o == 95
    if !first_ok:
        return false
    for i in 1..len(name):
        o = ord(char_at(name, i))
        ok = (o >= 65 && o <= 90) || (o >= 97 && o <= 122) || (o >= 48 && o <= 57) || o == 95 || o == 45 || o == 46
        if !ok:
            return false
    return true

fn tag(name: str, content: str) -> str:
    if !is_valid_tag(name):
        return ""
    return "<" + name + ">" + content + "</" + name + ">"

fn self_closing(name: str, attrs: str) -> str:
    if !is_valid_tag(name):
        return ""
    if attrs == "":
        return "<" + name + "/>"
    return "<" + name + " " + attrs + "/>"

fn attr(name: str, value: str) -> str:
    if !is_valid_tag(name):
        return ""
    return name + "=\"" + escape_text(value) + "\""

fn strip_tags(s: str) -> str:
    out = ""
    inside = false
    for i in 0..len(s):
        c = char_at(s, i)
        if c == "<":
            inside = true
        elif c == ">":
            inside = false
        elif !inside:
            out += c
    return out

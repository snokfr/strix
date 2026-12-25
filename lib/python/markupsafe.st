// markupsafe - Escape and clean text for safe HTML output
// Ported subset of Python's MarkupSafe library.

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

fn escape(s: str) -> str:
    t = replace_all(s, "&", "&amp;")
    t = replace_all(t, "<", "&lt;")
    t = replace_all(t, ">", "&gt;")
    t = replace_all(t, "\"", "&quot;")
    return replace_all(t, "'", "&#39;")

fn unescape(s: str) -> str:
    t = replace_all(s, "&lt;", "<")
    t = replace_all(t, "&gt;", ">")
    t = replace_all(t, "&quot;", "\"")
    t = replace_all(t, "&#39;", "'")
    return replace_all(t, "&amp;", "&")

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

fn url_encode(s: str) -> str:
    hexs = "0123456789ABCDEF"
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        o = ord(c)
        keep = (o >= 65 && o <= 90) || (o >= 97 && o <= 122) || (o >= 48 && o <= 57)
        if keep || c == "-" || c == "_" || c == "." || c == "~":
            out += c
        else:
            out += "%" + char_at(hexs, o / 16) + char_at(hexs, o % 16)
    return out

fn linebreaks(s: str) -> str:
    t = replace_all(s, "\r\n", "\n")
    t = replace_all(t, "\n", "<br>\n")
    return t

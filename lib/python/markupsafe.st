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

fn escape_attr(s: str) -> str:
    t = escape(s)
    t = replace_all(t, chr(13) + chr(10), "&#13;&#10;")
    t = replace_all(t, chr(10), "&#10;")
    t = replace_all(t, chr(13), "&#13;")
    return replace_all(t, chr(9), "&#9;")

fn unescape_entities(s: str) -> str:
    t = unescape(s)
    t = replace_all(t, "&apos;", "'")
    t = replace_all(t, "&#x27;", "'")
    return replace_all(t, "&#x2F;", "/")

fn html_comment(text: str) -> str:
    t = replace_all(text, "--", "- -")
    return "<!-- " + t + " -->"

fn tag_text(tag: str, content: str) -> str:
    t = trim(tag)
    if t == "":
        return escape(content)
    for i in 0..len(t):
        o = ord(char_at(t, i))
        ok = (o >= 65 && o <= 90) || (o >= 97 && o <= 122) || (o >= 48 && o <= 57) || o == 45
        if !ok:
            return ""
    return "<" + t + ">" + escape(content) + "</" + t + ">"

fn link_tag(href: str, label: str) -> str:
    q = chr(34)
    return "<a href=" + q + escape_attr(href) + q + ">" + escape(label) + "</a>"

fn is_safe_url(url: str) -> bool:
    u = lower(trim(url))
    if len(u) == 0:
        return false
    if starts_with(u, "http://") || starts_with(u, "https://") || starts_with(u, "mailto:"):
        return true
    return starts_with(u, "/") || starts_with(u, "#")

fn linebreaks(s: str) -> str:
    t = replace_all(s, "\r\n", "\n")
    t = replace_all(t, "\n", "<br>\n")
    return t

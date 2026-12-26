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

fn cdata(content: str) -> str:
    return "<![CDATA[" + replace_all(content, "]]>", "]]]]><![CDATA[>") + "]]>"

fn comment(text: str) -> str:
    t = text
    while contains(t, "--"):
        t = replace_all(t, "--", "- -")
    return "<!-- " + t + " -->"

fn processing_instruction(target: str, data: str) -> str:
    if !is_valid_tag(target):
        return ""
    if data == "":
        return "<?" + target + "?>"
    return "<?" + target + " " + data + "?>"

fn element(name: str, attrs: str, content: str) -> str:
    if !is_valid_tag(name):
        return ""
    open = "<" + name
    if attrs != "":
        open = open + " " + attrs
    return open + ">" + content + "</" + name + ">"

fn count_elements(xml_text: str, name: str) -> i32:
    if !is_valid_tag(name):
        return 0
    needle = "<" + name
    total = 0
    i = 0
    while i + len(needle) <= len(xml_text):
        if substr(xml_text, i, len(needle)) == needle:
            nxt = char_at(xml_text, i + len(needle))
            if nxt == ">" || nxt == "/" || nxt == " " || nxt == "\t" || nxt == "\n":
                total += 1
                i += len(needle)
                continue
        i += 1
    return total

fn first_element_text(xml_text: str, name: str) -> str:
    if !is_valid_tag(name):
        return ""
    open = "<" + name + ">"
    close = "</" + name + ">"
    p = index_of(xml_text, open)
    if p < 0:
        return ""
    start = p + len(open)
    rest = substr(xml_text, start, len(xml_text) - start)
    e = index_of(rest, close)
    if e < 0:
        return ""
    return substr(rest, 0, e)

fn namespace_prefix(tag_name: str) -> str:
    p = index_of(tag_name, ":")
    if p <= 0:
        return ""
    return substr(tag_name, 0, p)

fn is_self_closing(xml_text: str) -> bool:
    t = trim(xml_text)
    if len(t) < 3:
        return false
    return starts_with(t, "<") && ends_with(t, "/>")


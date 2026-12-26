// cs_xml - XML text helpers
// Ported subset of .NET System.Xml writer escaping helpers.

fn xml_escape(s: str) -> str:
    out = ""
    i = 0
    while i < len(s):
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
            out = out + "&apos;"
        else:
            out = out + c
        i += 1
    return out

fn xml_attr(name: str, value: str) -> str:
    return name + "=\"" + xml_escape(value) + "\""

fn xml_element(tag: str, text: str) -> str:
    return "<" + tag + ">" + xml_escape(text) + "</" + tag + ">"

fn xml_self_closing(tag: str, attr: str) -> str:
    if len(attr) == 0:
        return "<" + tag + "/>"
    return "<" + tag + " " + attr + "/>"

fn is_xml_decl(s: str) -> bool:
    return starts_with(trim(s), "<?xml")

fn xml_unescape(s: str) -> str:
    t = s
    t = replace(t, "&lt;", "<")
    t = replace(t, "&gt;", ">")
    t = replace(t, "&quot;", chr(34))
    t = replace(t, "&apos;", "'")
    t = replace(t, "&amp;", "&")
    return t

fn xml_open(tag: str, attr: str) -> str:
    if len(attr) == 0:
        return "<" + tag + ">"
    return "<" + tag + " " + attr + ">"

fn xml_close(tag: str) -> str:
    return "</" + tag + ">"

fn xml_cdata(text: str) -> str:
    safe = replace(text, "]]>", "]]]]><![CDATA[>")
    return "<![CDATA[" + safe + "]]>"

fn xml_comment(text: str) -> str:
    return "<!--" + text + "-->"

fn tag_name(s: str) -> str:
    t = trim(s)
    if len(t) < 2 || char_at(t, 0) != "<":
        return ""
    if char_at(t, 1) == "/" || char_at(t, 1) == "?" || char_at(t, 1) == "!":
        return ""
    start = 1
    i = 1
    while i < len(t):
        c = char_at(t, i)
        if c == " " || c == "\t" || c == "\n" || c == ">" || c == "/":
            if i > start:
                return substr(t, start, i - start)
            return ""
        i += 1
    if len(t) > start:
        return substr(t, start, len(t) - start)
    return ""

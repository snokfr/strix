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

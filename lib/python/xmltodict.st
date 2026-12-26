// xmltodict - Read text out of simple XML and wrap XML fragments
// Ported subset of Python's xmltodict library.

fn find_after(s: str, start: i32, marker: str) -> i32:
    if start >= len(s):
        return -1
    pos = index_of(substr(s, start, len(s) - start), marker)
    if pos < 0:
        return -1
    return start + pos

fn tag_close(tag: str) -> str:
    return "</" + tag + ">"

fn tag_open(tag: str) -> str:
    return "<" + tag + ">"

fn get_text(xml: str, tag: str) -> str:
    pattern = tag_open(tag)
    start = find_after(xml, 0, pattern)
    body_start = -1
    if start >= 0:
        body_start = start + len(pattern)
    else:
        // Also accept an opening tag with attributes: <tag ...>
        p = find_after(xml, 0, "<" + tag + " ")
        if p < 0:
            return ""
        gt = find_after(xml, p, ">")
        if gt < 0:
            return ""
        body_start = gt + 1
    end = find_after(xml, body_start, tag_close(tag))
    if end < 0:
        return ""
    return substr(xml, body_start, end - body_start)

fn has_tag(xml: str, tag: str) -> bool:
    if find_after(xml, 0, tag_open(tag)) >= 0:
        return true
    return find_after(xml, 0, "<" + tag + " ") >= 0

fn count_tag(xml: str, tag: str) -> i32:
    count = 0
    i = 0
    while i < len(xml):
        pos = find_after(xml, i, "<" + tag)
        if pos < 0:
            return count
        after = pos + 1 + len(tag)
        if after >= len(xml):
            return count
        c = char_at(xml, after)
        if c == ">" || c == " " || c == "/":
            count += 1
        i = pos + 1
    return count

fn get_attr(xml: str, tag: str, attr: str) -> str:
    p = find_after(xml, 0, "<" + tag)
    if p < 0:
        return ""
    gt = find_after(xml, p, ">")
    if gt < 0:
        return ""
    open_tag = substr(xml, p, gt - p)
    q = index_of(open_tag, " " + attr + "=\"")
    if q < 0:
        return ""
    vstart = q + len(attr) + 3
    vlen = len(open_tag) - vstart
    if vlen <= 0:
        return ""
    rest = substr(open_tag, vstart, vlen)
    quote = index_of(rest, "\"")
    if quote < 0:
        return ""
    return substr(rest, 0, quote)

fn wrap(root: str, inner: str) -> str:
    return tag_open(root) + inner + tag_close(root)

fn _xml_replace_all(s: str, old: str, new: str) -> str:
    if old == "":
        return s
    out = ""
    i = 0
    while i < len(s):
        p = index_of(substr(s, i, len(s) - i), old)
        if p < 0:
            return out + substr(s, i, len(s) - i)
        out += substr(s, i, p) + new
        i += p + len(old)
    return out

fn escape_xml(s: str) -> str:
    t = _xml_replace_all(s, "&", "&amp;")
    t = _xml_replace_all(t, "<", "&lt;")
    t = _xml_replace_all(t, ">", "&gt;")
    t = _xml_replace_all(t, "\"", "&quot;")
    return _xml_replace_all(t, "'", "&apos;")

fn unescape_xml(s: str) -> str:
    t = _xml_replace_all(s, "&lt;", "<")
    t = _xml_replace_all(t, "&gt;", ">")
    t = _xml_replace_all(t, "&quot;", "\"")
    t = _xml_replace_all(t, "&apos;", "'")
    return _xml_replace_all(t, "&amp;", "&")

fn _is_number_text(s: str, allow_dot: bool) -> bool:
    if len(s) == 0:
        return false
    start = 0
    if char_at(s, 0) == "-" || char_at(s, 0) == "+":
        start = 1
    if start >= len(s):
        return false
    dots = 0
    digits = 0
    for i in start..len(s):
        c = char_at(s, i)
        if c >= "0" && c <= "9":
            digits += 1
        elif c == "." && allow_dot:
            dots += 1
            if dots > 1:
                return false
        else:
            return false
    return digits > 0

fn get_int(xml: str, tag: str, fallback: i32) -> i32:
    s = trim(get_text(xml, tag))
    if !_is_number_text(s, false):
        return fallback
    return parse_int(s)

fn get_float(xml: str, tag: str, fallback: f64) -> f64:
    s = trim(get_text(xml, tag))
    if !_is_number_text(s, true):
        return fallback
    return parse_float(s)

fn get_bool(xml: str, tag: str, fallback: bool) -> bool:
    s = lower(trim(get_text(xml, tag)))
    if s == "true" || s == "1" || s == "yes":
        return true
    if s == "false" || s == "0" || s == "no":
        return false
    return fallback

fn remove_tag(xml: str, tag: str) -> str:
    p = find_after(xml, 0, "<" + tag)
    if p < 0:
        return xml
    gt = find_after(xml, p, ">")
    if gt < 0:
        return xml
    if gt > p && char_at(xml, gt - 1) == "/":
        return substr(xml, 0, p) + substr(xml, gt + 1, len(xml) - gt - 1)
    close = tag_close(tag)
    c = find_after(xml, gt + 1, close)
    if c < 0:
        return xml
    return substr(xml, 0, p) + substr(xml, c + len(close), len(xml) - c - len(close))

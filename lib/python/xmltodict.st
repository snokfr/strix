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

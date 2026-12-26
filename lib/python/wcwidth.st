// wcwidth - terminal display width (wcwidth-inspired subset)
// Ported subset of wcwidth.

fn char_width(c: str) -> i32:
    if len(c) == 0:
        return 0
    o = ord(c)
    if o < 32 || o == 127:
        return 0
    if o < 127:
        return 1
    if o < 0xC2:
        return 0
    if o < 0xE0:
        return 1
    if o < 0xF8:
        return 2
    return 0

fn text_width(s: str) -> i32:
    width = 0
    for i in 0..len(s):
        width += char_width(char_at(s, i))
    return width

fn pad_right(s: str, width: i32) -> str:
    n = text_width(s)
    if n >= width:
        return s
    return s + repeat(" ", width - n)

fn pad_left(s: str, width: i32) -> str:
    n = text_width(s)
    if n >= width:
        return s
    return repeat(" ", width - n) + s

fn truncate_width(s: str, width: i32) -> str:
    if width <= 0:
        return ""
    out = ""
    used = 0
    i = 0
    n = len(s)
    while i < n:
        c = char_at(s, i)
        o = ord(c)
        clen = 1
        if o >= 0xF0 && o < 0xF8:
            clen = 4
        elif o >= 0xE0 && o < 0xF0:
            clen = 3
        elif o >= 0xC0 && o < 0xE0:
            clen = 2
        w = char_width(c)
        if used + w > width:
            break
        out = out + substr(s, i, clen)
        used += w
        i += clen
    return out

fn is_wide(c: str) -> bool:
    return char_width(c) == 2

fn center_text(s: str, width: i32) -> str:
    tw = text_width(s)
    if width <= tw:
        return s
    pad = width - tw
    left = pad / 2
    right = pad - left
    return repeat(" ", left) + s + repeat(" ", right)

fn truncate_ellipsis(s: str, width: i32) -> str:
    if width <= 0:
        return ""
    if text_width(s) <= width:
        return s
    if width <= 3:
        return truncate_width(s, width)
    return truncate_width(s, width - 3) + "..."

fn fill_text(s: str, width: i32, fill: str) -> str:
    if text_width(s) >= width:
        return s
    if len(fill) == 0:
        return s
    unit = char_at(fill, 0)
    fw = char_width(unit)
    if fw <= 0:
        return s
    out = s
    while text_width(out) + fw <= width:
        out = out + unit
    return pad_right(out, width)

fn fit_width(s: str, width: i32) -> str:
    if width <= 0:
        return ""
    return pad_right(truncate_width(s, width), width)

fn is_ascii_text(s: str) -> bool:
    for i in 0..len(s):
        if ord(char_at(s, i)) >= 128:
            return false
    return true

fn strip_control(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        o = ord(c)
        if o >= 32 && o != 127:
            out += c
    return out

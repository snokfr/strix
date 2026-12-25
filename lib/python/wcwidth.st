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

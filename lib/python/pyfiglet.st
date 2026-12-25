// pyfiglet - simple text banners (pyfiglet-inspired subset)
// Ported subset of pyfiglet.

fn border(text: str) -> str:
    w = len(text) + 2
    top = "+" + repeat("-", w) + "+"
    body = "| " + text + " |"
    return top + "\n" + body + "\n" + top

fn stretch(text: str, gap: i32) -> str:
    if gap < 0:
        gap = 0
    pad = repeat(" ", gap)
    out = ""
    for i in 0..len(text):
        if i > 0:
            out = out + pad
        out = out + char_at(text, i)
    return out

fn repeat_line(ch: str, count: i32) -> str:
    if len(ch) == 0:
        ch = "*"
    if count < 0:
        count = 0
    return repeat(ch, count)

fn full_banner(text: str) -> str:
    big = stretch(upper(text), 1)
    return border(big)

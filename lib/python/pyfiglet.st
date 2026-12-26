// pyfiglet - simple text banners (pyfiglet-inspired subset)
// Ported subset of pyfiglet: framed banners plus a built-in 4x5 block
// font covering A-Z, 0-9, space, and common punctuation.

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

fn _glyph(ch: str) -> str:
    if ch == "A":
        return " ## " + "#  #" + "####" + "#  #" + "#  #"
    if ch == "B":
        return "### " + "#  #" + "### " + "#  #" + "### "
    if ch == "C":
        return " ###" + "#   " + "#   " + "#   " + " ###"
    if ch == "D":
        return "### " + "#  #" + "#  #" + "#  #" + "### "
    if ch == "E":
        return "####" + "#   " + "### " + "#   " + "####"
    if ch == "F":
        return "####" + "#   " + "### " + "#   " + "#   "
    if ch == "G":
        return " ###" + "#   " + "# ##" + "#  #" + " ###"
    if ch == "H":
        return "#  #" + "#  #" + "####" + "#  #" + "#  #"
    if ch == "I":
        return "####" + " ## " + " ## " + " ## " + "####"
    if ch == "J":
        return "####" + "   #" + "   #" + "#  #" + " ## "
    if ch == "K":
        return "#  #" + "# # " + "##  " + "# # " + "#  #"
    if ch == "L":
        return "#   " + "#   " + "#   " + "#   " + "####"
    if ch == "M":
        return "#  #" + "####" + "####" + "#  #" + "#  #"
    if ch == "N":
        return "#  #" + "## #" + "# ##" + "#  #" + "#  #"
    if ch == "O":
        return " ## " + "#  #" + "#  #" + "#  #" + " ## "
    if ch == "P":
        return "### " + "#  #" + "### " + "#   " + "#   "
    if ch == "Q":
        return " ## " + "#  #" + "#  #" + "# ##" + " ###"
    if ch == "R":
        return "### " + "#  #" + "### " + "# # " + "#  #"
    if ch == "S":
        return " ###" + "#   " + " ## " + "   #" + "### "
    if ch == "T":
        return "####" + " ## " + " ## " + " ## " + " ## "
    if ch == "U":
        return "#  #" + "#  #" + "#  #" + "#  #" + " ## "
    if ch == "V":
        return "#  #" + "#  #" + "#  #" + " ## " + " ## "
    if ch == "W":
        return "#  #" + "#  #" + "####" + "####" + "#  #"
    if ch == "X":
        return "#  #" + "#  #" + " ## " + "#  #" + "#  #"
    if ch == "Y":
        return "#  #" + "#  #" + " ## " + " ## " + " ## "
    if ch == "Z":
        return "####" + "   #" + " ## " + "#   " + "####"
    if ch == "0":
        return " ## " + "#  #" + "#  #" + "#  #" + " ## "
    if ch == "1":
        return " ## " + "  # " + "  # " + "  # " + " ###"
    if ch == "2":
        return "### " + "   #" + " ## " + "#   " + "####"
    if ch == "3":
        return "### " + "   #" + " ## " + "   #" + "### "
    if ch == "4":
        return "#  #" + "#  #" + "####" + "   #" + "   #"
    if ch == "5":
        return "####" + "#   " + "### " + "   #" + "### "
    if ch == "6":
        return " ###" + "#   " + "### " + "#  #" + " ## "
    if ch == "7":
        return "####" + "   #" + "  # " + " #  " + " #  "
    if ch == "8":
        return " ## " + "#  #" + " ## " + "#  #" + " ## "
    if ch == "9":
        return " ## " + "#  #" + " ###" + "   #" + "### "
    if ch == ".":
        return "    " + "    " + "    " + " ## " + " ## "
    if ch == ",":
        return "    " + "    " + "    " + " ## " + " #  "
    if ch == "!":
        return " ## " + " ## " + " ## " + "    " + " ## "
    if ch == "?":
        return "### " + "   #" + " ## " + "    " + " ## "
    if ch == "-":
        return "    " + "    " + "####" + "    " + "    "
    if ch == "_":
        return "    " + "    " + "    " + "    " + "####"
    if ch == ":":
        return "    " + " ## " + "    " + " ## " + "    "
    if ch == "/":
        return "   #" + "  # " + " #  " + "#   " + "    "
    if ch == "+":
        return "    " + " #  " + "### " + " #  " + "    "
    if ch == "=":
        return "    " + "####" + "    " + "####" + "    "
    if ch == "'":
        return " ## " + " #  " + "    " + "    " + "    "
    if ch == "\"":
        return "# # " + "# # " + "    " + "    " + "    "
    if ch == " ":
        return "    " + "    " + "    " + "    " + "    "
    return "####" + "#  #" + "#  #" + "#  #" + "####"

fn _glyph_row(ch: str, row: i32) -> str:
    g = _glyph(upper(ch))
    if row < 0 || row > 4:
        return "    "
    return substr(g, row * 4, 4)

// banner_with draws upper-case text in the 4x5 block font; gap spaces go
// between letters. Rows are five lines joined by newlines.
fn banner_with(text: str, gap: i32) -> str:
    if gap < 0:
        gap = 0
    text = upper(text)
    out = ""
    for row in 0..5:
        line = ""
        for i in 0..len(text):
            if i > 0:
                line = line + repeat(" ", gap)
            line = line + _glyph_row(char_at(text, i), row)
        if row > 0:
            out = out + "\n"
        out = out + trim_end(line)
    return out

fn banner(text: str) -> str:
    return banner_with(text, 1)

fn center_line(text: str, width: i32) -> str:
    if width <= len(text):
        return text
    left = (width - len(text)) / 2
    right = width - len(text) - left
    return repeat(" ", left) + text + repeat(" ", right)

fn banner_width(text: str, gap: i32) -> i32:
    art = banner_with(text, gap)
    lines = split_count(art, "\n")
    best = 0
    for i in 0..lines:
        line = split_get(art, "\n", i)
        if len(line) > best:
            best = len(line)
    return best

fn banner_center(text: str, width: i32) -> str:
    art = banner_with(text, 1)
    lines = split_count(art, "\n")
    out = ""
    for i in 0..lines:
        if i > 0:
            out = out + "\n"
        out = out + center_line(split_get(art, "\n", i), width)
    return out

fn frame_char(text: str, ch: str) -> str:
    edge = ch
    if len(edge) != 1:
        edge = "*"
    bar = repeat(edge, len(text) + 4)
    return bar + "\n" + edge + " " + text + " " + edge + "\n" + bar

fn initials(text: str) -> str:
    out = ""
    in_word = false
    for i in 0..len(text):
        c = char_at(text, i)
        if c == " " || c == "\t" || c == "\n" || c == "\r":
            in_word = false
        else:
            if !in_word:
                out = out + upper(c)
                in_word = true
    return out

fn glyph_art(ch: str) -> str:
    target = upper(ch)
    if len(target) == 0:
        target = " "
    out = ""
    for row in 0..5:
        if row > 0:
            out = out + "\n"
        out = out + trim_end(_glyph_row(target, row))
    return out

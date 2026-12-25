// terminaltables - ASCII table borders and rows
// Ported subset of Python's terminaltables library.

fn fill_char(c: str, n: i32) -> str:
    out = ""
    k = n
    if k < 0:
        k = 0
    ch = c
    if len(ch) == 0:
        ch = " "
    ch = char_at(ch, 0)
    for i in 0..k:
        out = out + ch
    return out

fn pad_cell(text: str, width: i32) -> str:
    if len(text) >= width:
        return substr(text, 0, width)
    return text + fill_char(" ", width - len(text))

fn border_with(corner: str, edge: str, w1: i32, w2: i32) -> str:
    a = width_safe(w1)
    b = width_safe(w2)
    return corner + fill_char(edge, a + 2) + corner + fill_char(edge, b + 2) + corner

fn width_safe(w: i32) -> i32:
    if w < 0:
        return 0
    return w

fn row_with(edge: str, a: str, b: str, w1: i32, w2: i32) -> str:
    return edge + " " + pad_cell(a, w1) + " " + edge + " " + pad_cell(b, w2) + " " + edge

fn ascii_border(w1: i32, w2: i32) -> str:
    return border_with("+", "-", w1, w2)

fn ascii_row(a: str, b: str, w1: i32, w2: i32) -> str:
    return row_with("|", a, b, w1, w2)

fn double_border(w1: i32, w2: i32) -> str:
    return border_with("+", "=", w1, w2)

fn double_row(a: str, b: str, w1: i32, w2: i32) -> str:
    return row_with("|", a, b, w1, w2)

fn hash_border(w1: i32, w2: i32) -> str:
    return border_with("#", "-", w1, w2)

fn table(h1: str, h2: str, r1a: str, r1b: str, r2a: str, r2b: str, w1: i32, w2: i32) -> str:
    line = ""
    line = ascii_border(w1, w2) + "\n"
    line = line + ascii_row(h1, h2, w1, w2) + "\n"
    line = line + double_border(w1, w2) + "\n"
    line = line + ascii_row(r1a, r1b, w1, w2) + "\n"
    line = line + ascii_row(r2a, r2b, w1, w2) + "\n"
    line = line + ascii_border(w1, w2)
    return line

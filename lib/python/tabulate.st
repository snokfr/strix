// tabulate - align text into simple plain-text table cells.
// Ported subset of the tabulate package.

fn pad_right(s: str, width: i32) -> str:
    if len(s) >= width:
        return s
    return s + repeat(" ", width - len(s))

fn pad_left(s: str, width: i32) -> str:
    if len(s) >= width:
        return s
    return repeat(" ", width - len(s)) + s

fn center_text(s: str, width: i32) -> str:
    extra = width - len(s)
    if extra <= 0:
        return s
    left = extra / 2
    return repeat(" ", left) + s + repeat(" ", extra - left)

fn format_row2(a: str, b: str, w1: i32, w2: i32) -> str:
    return pad_right(a, w1) + " | " + pad_right(b, w2)

fn format_row3(a: str, b: str, c: str, w1: i32, w2: i32, w3: i32) -> str:
    return pad_right(a, w1) + " | " + pad_right(b, w2) + " | " + pad_right(c, w3)

fn table2(h1: str, h2: str, r1a: str, r1b: str, r2a: str, r2b: str) -> str:
    w1 = len(h1)
    if len(r1a) > w1:
        w1 = len(r1a)
    if len(r2a) > w1:
        w1 = len(r2a)
    w2 = len(h2)
    if len(r1b) > w2:
        w2 = len(r1b)
    if len(r2b) > w2:
        w2 = len(r2b)
    return format_row2(h1, h2, w1, w2) + "\n" + repeat("-", w1) + "-+-" + repeat("-", w2) + "\n" + format_row2(r1a, r1b, w1, w2) + "\n" + format_row2(r2a, r2b, w1, w2)

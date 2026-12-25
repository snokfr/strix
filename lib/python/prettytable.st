// prettytable - plain text tables (PrettyTable-inspired subset)
// Ported subset of prettytable.

fn fit(text: str, width: i32) -> str:
    if width < 0:
        width = 0
    if len(text) >= width:
        return substr(text, 0, width)
    return text + repeat(" ", width - len(text))

fn separator(w1: i32, w2: i32) -> str:
    if w1 < 0:
        w1 = 0
    if w2 < 0:
        w2 = 0
    return "+" + repeat("-", w1 + 2) + "+" + repeat("-", w2 + 2) + "+"

fn row2(a: str, b: str, w1: i32, w2: i32) -> str:
    return "| " + fit(a, w1) + " | " + fit(b, w2) + " |"

fn header2(t1: str, t2: str, w1: i32, w2: i32) -> str:
    return row2(upper(t1), upper(t2), w1, w2)

fn table2(t1: str, t2: str, a: str, b: str, w1: i32, w2: i32) -> str:
    sep = separator(w1, w2)
    return sep + "\n" + header2(t1, t2, w1, w2) + "\n" + sep + "\n" + row2(a, b, w1, w2) + "\n" + sep

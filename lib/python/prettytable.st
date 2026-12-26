// prettytable - plain text tables (PrettyTable-inspired subset)
// Ported subset of prettytable: two-column helpers plus a general CSV-row
// renderer with per-column widths and left/right/center alignment.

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

// align_cell fits text in width using "l" (left), "r" (right), or "c" (center).
fn align_cell(text: str, width: i32, align: str) -> str:
    if width < 0:
        width = 0
    t = text
    if len(t) > width:
        t = substr(t, 0, width)
    pad = width - len(t)
    if pad <= 0:
        return t
    if align == "r":
        return repeat(" ", pad) + t
    if align == "c":
        left = pad / 2
        return repeat(" ", left) + t + repeat(" ", pad - left)
    return t + repeat(" ", pad)

fn _pt_count(widths: str) -> i32:
    if trim(widths) == "":
        return 0
    return split_count(widths, ",")

fn _pt_width(widths: str, idx: i32) -> i32:
    w = parse_int(trim(split_get(widths, ",", idx)))
    if w < 0:
        w = 0
    return w

fn _pt_align(aligns: str, idx: i32) -> str:
    a = lower(trim(split_get(aligns, ",", idx)))
    if a == "r" || a == "c":
        return a
    return "l"

fn _pt_border(widths: str) -> str:
    n = _pt_count(widths)
    out = "+"
    for c in 0..n:
        if c > 0:
            out = out + "+"
        out = out + repeat("-", _pt_width(widths, c) + 2)
    return out + "+"

fn _pt_row(line: str, widths: str, aligns: str) -> str:
    n = _pt_count(widths)
    out = "|"
    for c in 0..n:
        cell = trim(split_get(line, ",", c))
        out = out + " " + align_cell(cell, _pt_width(widths, c), _pt_align(aligns, c)) + " |"
    return out

// render draws newline-separated CSV rows as a bordered table. styles uses
// comma-separated "l", "r", or "c" alignment per column. When header is true,
// the first row is shown in upper case and gets a line under it.
fn render(rows: str, widths: str, aligns: str, header: bool) -> str:
    if _pt_count(widths) == 0 || trim(rows) == "":
        return ""
    out = _pt_border(widths)
    first = true
    s = rows + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if trim(line) != "":
                if first && header:
                    out = out + "\n" + _pt_row(upper(line), widths, aligns) + "\n" + _pt_border(widths)
                else:
                    out = out + "\n" + _pt_row(line, widths, aligns)
                first = false
            start = i + 1
    if first:
        return ""
    return out + "\n" + _pt_border(widths)

fn left_cell(text: str, width: i32) -> str:
    return align_cell(text, width, "l")

fn center_cell(text: str, width: i32) -> str:
    return align_cell(text, width, "c")

fn right_cell(text: str, width: i32) -> str:
    return align_cell(text, width, "r")

fn header_row(line: str, widths: str, aligns: str) -> str:
    if _pt_count(widths) == 0:
        return ""
    return _pt_row(upper(line), widths, aligns)

fn row_count(rows: str) -> i32:
    count = 0
    s = rows + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if trim(line) != "":
                count += 1
            start = i + 1
    return count

fn table_width(widths: str) -> i32:
    n = _pt_count(widths)
    if n <= 0:
        return 0
    total = 1
    for c in 0..n:
        total += _pt_width(widths, c) + 3
    return total

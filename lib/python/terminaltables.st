// terminaltables - ASCII table borders and rows
// Ported subset of Python's terminaltables library: two-column helpers plus
// a general renderer for newline CSV rows with ascii, double, hash, or
// markdown styles.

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
    if width < 0:
        width = 0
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

fn _tt_count(widths: str) -> i32:
    if trim(widths) == "":
        return 0
    return split_count(widths, ",")

fn _tt_width(widths: str, idx: i32) -> i32:
    w = parse_int(trim(split_get(widths, ",", idx)))
    if w < 0:
        w = 0
    return w

fn _tt_border(widths: str, corner: str, edge: str) -> str:
    n = _tt_count(widths)
    out = corner
    for c in 0..n:
        if c > 0:
            out = out + corner
        out = out + fill_char(edge, _tt_width(widths, c) + 2)
    return out + corner

fn _tt_row(line: str, widths: str, edge: str) -> str:
    n = _tt_count(widths)
    out = edge
    for c in 0..n:
        cell = trim(split_get(line, ",", c))
        out = out + " " + pad_cell(cell, _tt_width(widths, c)) + " " + edge
    return out

// markdown_table renders CSV rows as a Markdown table (first row is header).
fn markdown_table(rows: str, widths: str) -> str:
    if _tt_count(widths) == 0 || trim(rows) == "":
        return ""
    n = _tt_count(widths)
    out = ""
    first = true
    s = rows + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if trim(line) != "":
                row = "|"
                for c in 0..n:
                    row = row + " " + pad_cell(trim(split_get(line, ",", c)), _tt_width(widths, c)) + " |"
                if out != "":
                    out = out + "\n"
                out = out + row
                if first:
                    sep = "|"
                    for c in 0..n:
                        sep = sep + " " + repeat("-", _tt_width(widths, c)) + " |"
                    out = out + "\n" + sep
                    first = false
            start = i + 1
    return out

// render draws CSV rows with style "ascii" (default), "double", "hash", or
// "markdown". Widths are comma-separated column widths.
fn render(rows: str, widths: str, style: str) -> str:
    if _tt_count(widths) == 0 || trim(rows) == "":
        return ""
    if style == "markdown":
        return markdown_table(rows, widths)
    corner = "+"
    edge = "-"
    if style == "double":
        edge = "="
    elif style == "hash":
        corner = "#"
    border = _tt_border(widths, corner, edge)
    out = border
    first = true
    s = rows + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if trim(line) != "":
                out = out + "\n" + _tt_row(line, widths, "|")
                if first:
                    out = out + "\n" + border
                    first = false
            start = i + 1
    return out + "\n" + border

fn pad_center(text: str, width: i32) -> str:
    if width <= len(text):
        return text
    total = width - len(text)
    left = total / 2
    return repeat(" ", left) + text + repeat(" ", total - left)

fn row_count(rows: str) -> i32:
    if trim(rows) == "":
        return 0
    s = rows + "\n"
    count = 0
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            if trim(substr(s, start, i - start)) != "":
                count += 1
            start = i + 1
    return count

fn column_count(rows: str) -> i32:
    s = rows + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = trim(substr(s, start, i - start))
            if line != "":
                return split_count(line, ",")
            start = i + 1
    return 0

fn csv_cell(rows: str, row_index: i32, col_index: i32) -> str:
    if row_index < 0 || col_index < 0:
        return ""
    s = rows + "\n"
    start = 0
    pos = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if trim(line) != "":
                if pos == row_index:
                    return trim(split_get(line, ",", col_index))
                pos += 1
            start = i + 1
    return ""

fn _tt_align(text: str, width: i32, how: str) -> str:
    w = width_safe(width)
    if len(text) >= w:
        return substr(text, 0, w)
    pad = w - len(text)
    if how == "r" || how == "right":
        return repeat(" ", pad) + text
    if how == "c" || how == "center":
        left = pad / 2
        return repeat(" ", left) + text + repeat(" ", pad - left)
    return text + repeat(" ", pad)

fn column_widths(rows: str) -> str:
    n = column_count(rows)
    if n == 0:
        return ""
    out = ""
    s = rows + "\n"
    for c in 0..n:
        best = 0
        start = 0
        for i in 0..len(s):
            if char_at(s, i) == "\n":
                line = substr(s, start, i - start)
                if trim(line) != "":
                    cell = trim(split_get(line, ",", c))
                    if len(cell) > best:
                        best = len(cell)
                start = i + 1
        if c > 0:
            out = out + ","
        out = out + str(best)
    return out

fn render_aligned(rows: str, widths: str, aligns: str, style: str) -> str:
    if _tt_count(widths) == 0 || trim(rows) == "":
        return ""
    n = _tt_count(widths)
    corner = "+"
    edge = "-"
    if style == "double":
        edge = "="
    elif style == "hash":
        corner = "#"
    border = _tt_border(widths, corner, edge)
    out = border
    first = true
    s = rows + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if trim(line) != "":
                row = "|"
                for c in 0..n:
                    cell = trim(split_get(line, ",", c))
                    how = "l"
                    if c < len(aligns):
                        how = char_at(aligns, c)
                    row = row + " " + _tt_align(cell, _tt_width(widths, c), how) + " |"
                out = out + "\n" + row
                if first:
                    out = out + "\n" + border
                    first = false
            start = i + 1
    return out + "\n" + border

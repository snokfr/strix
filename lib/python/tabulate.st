// tabulate - align text into simple plain-text table cells.
// Ported subset of the tabulate package: width helpers, two- and three-column
// formatters, and a general CSV-row formatter with plain, pipe, or grid style.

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

// align_text fits text in width using "l", "r", or "c" alignment.
fn align_text(s: str, width: i32, align: str) -> str:
    if width < 0:
        width = 0
    t = s
    if len(t) > width:
        t = substr(t, 0, width)
    if align == "r":
        return pad_left(t, width)
    if align == "c":
        return center_text(t, width)
    return pad_right(t, width)

fn _tab_count(widths: str) -> i32:
    if trim(widths) == "":
        return 0
    return split_count(widths, ",")

fn _tab_width(widths: str, idx: i32) -> i32:
    w = parse_int(trim(split_get(widths, ",", idx)))
    if w < 0:
        w = 0
    return w

fn _tab_align(aligns: str, idx: i32) -> str:
    a = lower(trim(split_get(aligns, ",", idx)))
    if a == "r" || a == "c":
        return a
    return "l"

fn _tab_cells(line: str, widths: str, aligns: str, outer: bool) -> str:
    n = _tab_count(widths)
    out = ""
    if outer:
        out = "|"
    for c in 0..n:
        cell = trim(split_get(line, ",", c))
        if !outer && c > 0:
            out = out + " | "
        if outer:
            out = out + " " + align_text(cell, _tab_width(widths, c), _tab_align(aligns, c)) + " |"
        else:
            out = out + align_text(cell, _tab_width(widths, c), _tab_align(aligns, c))
    return out

fn _tab_plain_rule(widths: str) -> str:
    n = _tab_count(widths)
    out = ""
    for c in 0..n:
        if c > 0:
            out = out + "-+-"
        out = out + repeat("-", _tab_width(widths, c))
    return out

fn _tab_rule(widths: str, left: str, mid: str, right: str, fill: str) -> str:
    n = _tab_count(widths)
    out = left
    for c in 0..n:
        if c > 0:
            out = out + mid
        out = out + repeat(fill, _tab_width(widths, c) + 2)
    return out + right

// format_table renders newline CSV rows with comma-separated widths and
// alignments. Style "plain" (default) underlines the header with dashes,
// "pipe" adds outer pipes, and "grid" draws a full border.
fn format_table(rows: str, widths: str, aligns: str, style: str) -> str:
    if _tab_count(widths) == 0 || trim(rows) == "":
        return ""
    out = ""
    first = true
    s = rows + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if trim(line) != "":
                if style == "grid":
                    rule = _tab_rule(widths, "+", "+", "+", "-")
                    if first:
                        out = rule + "\n" + _tab_cells(line, widths, aligns, true) + "\n" + rule
                        first = false
                    else:
                        out = out + "\n" + _tab_cells(line, widths, aligns, true)
                elif style == "pipe":
                    if first:
                        out = _tab_cells(line, widths, aligns, true)
                        sep = "|"
                        for c in 0.._tab_count(widths):
                            sep = sep + " " + repeat("-", _tab_width(widths, c)) + " |"
                        out = out + "\n" + sep
                        first = false
                    else:
                        out = out + "\n" + _tab_cells(line, widths, aligns, true)
                else:
                    if first:
                        out = _tab_cells(line, widths, aligns, false)
                        out = out + "\n" + _tab_plain_rule(widths)
                        first = false
                    else:
                        out = out + "\n" + _tab_cells(line, widths, aligns, false)
            start = i + 1
    if first:
        return ""
    if style == "grid":
        out = out + "\n" + _tab_rule(widths, "+", "+", "+", "-")
    return out

fn format_row_centered(a: str, b: str, w1: i32, w2: i32) -> str:
    return center_text(a, w1) + " | " + center_text(b, w2)

fn rule_line(width: i32, ch: str) -> str:
    if width <= 0 || len(ch) == 0:
        return ""
    return repeat(char_at(ch, 0), width)

fn frame_text(text: str, width: i32) -> str:
    if width < 2:
        return ""
    inner = width - 2
    border = "+" + repeat("-", inner) + "+"
    out = border
    out = out + "\n" + "|" + align_text(text, inner, "l") + "|"
    out = out + "\n" + border
    return out

fn column_widths(rows: str, cols: i32) -> str:
    if cols <= 0 || trim(rows) == "":
        return ""
    out = ""
    for c in 0..cols:
        widest = 0
        s = rows + "\n"
        start = 0
        for i in 0..len(s):
            if char_at(s, i) == "\n":
                line = substr(s, start, i - start)
                start = i + 1
                if trim(line) != "":
                    n = len(trim(split_get(line, ",", c)))
                    if n > widest:
                        widest = n
        if c > 0:
            out = out + ","
        out = out + str(widest)
    return out

fn format_right_table(rows: str, widths: str) -> str:
    n = _tab_count(widths)
    if n == 0:
        return ""
    aligns = ""
    for c in 0..n:
        if c > 0:
            aligns = aligns + ","
        aligns = aligns + "r"
    return format_table(rows, widths, aligns, "plain")

fn row_count(rows: str) -> i32:
    if rows == "":
        return 0
    count = 0
    start = 0
    for i in 0..=len(rows):
        at_end = i == len(rows)
        if at_end || char_at(rows, i) == "\n":
            if trim(substr(rows, start, i - start)) != "":
                count += 1
            start = i + 1
    return count

fn add_row(rows: str, row: str) -> str:
    if row == "":
        return rows
    if rows == "":
        return row
    if ends_with(rows, "\n"):
        return rows + row
    return rows + "\n" + row

fn truncate_cell(s: str, width: i32) -> str:
    if width <= 0:
        return ""
    if len(s) <= width:
        return s
    return substr(s, 0, width)

// rich - terminal text helpers (Rich-inspired subset, no printing)
// Ported subset of rich: panels, headings, rules, tables, trees,
// bullet lists, and bar charts as plain text.

fn panel(text: str, width: i32) -> str:
    if width < 4:
        width = 4
    inner = width - 4
    content = text
    if len(content) > inner:
        content = substr(content, 0, inner)
    pad = inner - len(content)
    top = "+" + repeat("-", width - 2) + "+"
    mid = "| " + content + repeat(" ", pad) + " |"
    return top + "\n" + mid + "\n" + top

fn bullet(text: str) -> str:
    return "- " + text

fn table_row(a: str, b: str) -> str:
    return "| " + a + " | " + b + " |"

fn heading(text: str) -> str:
    u = upper(text)
    return u + "\n" + repeat("=", len(u))

fn bar_chart(value: i32, max_value: i32, width: i32) -> str:
    if width < 1:
        width = 1
    if max_value <= 0:
        max_value = 1
    if value < 0:
        value = 0
    if value > max_value:
        value = max_value
    filled = value * width / max_value
    return repeat("#", filled)

fn _fit(text: str, width: i32) -> str:
    if width < 0:
        width = 0
    if len(text) > width:
        return substr(text, 0, width)
    return text + repeat(" ", width - len(text))

fn _col_count(widths: str) -> i32:
    if trim(widths) == "":
        return 0
    return split_count(widths, ",")

fn _width_at(widths: str, idx: i32) -> i32:
    w = parse_int(trim(split_get(widths, ",", idx)))
    if w < 0:
        w = 0
    return w

fn _cell_at(line: str, idx: i32) -> str:
    return trim(split_get(line, ",", idx))

fn _border(widths: str) -> str:
    n = _col_count(widths)
    out = "+"
    for c in 0..n:
        if c > 0:
            out = out + "+"
        out = out + repeat("-", _width_at(widths, c) + 2)
    return out + "+"

fn _row_line(line: str, widths: str) -> str:
    n = _col_count(widths)
    out = "|"
    for c in 0..n:
        out = out + " " + _fit(_cell_at(line, c), _width_at(widths, c)) + " |"
    return out

// rule draws a horizontal line with an optional centered title.
fn rule(title: str, width: i32) -> str:
    if width < 1:
        width = 1
    t = trim(title)
    if t == "":
        return repeat("-", width)
    label = " " + t + " "
    if len(label) >= width:
        return substr(label, 0, width)
    rest = width - len(label)
    left = rest / 2
    return repeat("-", left) + label + repeat("-", rest - left)

// render_panel draws a box around each line of body, with an optional title.
fn render_panel(title: str, body: str, width: i32) -> str:
    if width < 4:
        width = 4
    if len(body) > 0 && char_at(body, len(body) - 1) == "\n":
        body = substr(body, 0, len(body) - 1)
    inner = width - 4
    top = "+" + repeat("-", width - 2) + "+"
    t = trim(title)
    if t != "":
        if len(t) > inner:
            t = substr(t, 0, inner)
        top = "+-" + t + repeat("-", inner - len(t)) + "-+"
    out = top
    s = body + "\n"
    start = 0
    lines = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            out = out + "\n| " + _fit(line, inner) + " |"
            lines += 1
            start = i + 1
    if lines == 0:
        out = out + "\n| " + _fit("", inner) + " |"
    return out + "\n+" + repeat("-", width - 2) + "+"

// render_table renders newline rows with comma cells; the first row is the
// header. Widths are comma-separated column widths.
fn render_table(rows: str, widths: str) -> str:
    if _col_count(widths) == 0 || trim(rows) == "":
        return ""
    out = ""
    first = true
    s = rows + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if trim(line) != "":
                if first:
                    out = _border(widths) + "\n" + _row_line(line, widths) + "\n" + _border(widths)
                    first = false
                else:
                    out = out + "\n" + _row_line(line, widths)
            start = i + 1
    if first:
        return ""
    return out + "\n" + _border(widths)

// render_tree turns lines of "depth:label" into indented tree text.
fn render_tree(rows: str) -> str:
    out = ""
    s = rows + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = trim(substr(s, start, i - start))
            if line != "":
                colon = index_of(line, ":")
                depth = 0
                label = line
                if colon >= 0:
                    depth = parse_int(trim(substr(line, 0, colon)))
                    label = trim(substr(line, colon + 1, len(line) - colon - 1))
                if depth < 0:
                    depth = 0
                prefix = repeat("  ", depth)
                if depth > 0:
                    prefix = prefix + "|-- "
                if out != "":
                    out = out + "\n"
                out = out + prefix + label
            start = i + 1
    return out

// bullet_list turns newline-separated items into "- item" lines.
fn bullet_list(items: str) -> str:
    out = ""
    s = items + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = trim(substr(s, start, i - start))
            if line != "":
                if out != "":
                    out = out + "\n"
                out = out + "- " + line
            start = i + 1
    return out

fn truncate_text(text: str, width: i32) -> str:
    if width <= 0:
        return ""
    if len(text) <= width:
        return text
    if width <= 3:
        return substr(text, 0, width)
    return substr(text, 0, width - 3) + "..."

fn progress_bar(value: i32, max_value: i32, width: i32) -> str:
    if width < 1:
        width = 1
    if max_value <= 0:
        max_value = 1
    v = value
    if v < 0:
        v = 0
    if v > max_value:
        v = max_value
    filled = v * width / max_value
    pct = v * 100 / max_value
    return "[" + repeat("#", filled) + repeat("-", width - filled) + "] " + str(pct) + "%"

fn bar_chart_label(value: i32, max_value: i32, width: i32, label: str) -> str:
    return bar_chart(value, max_value, width) + " " + label

fn render_kv_pairs(rows: str, width: i32) -> str:
    if width < 0:
        width = 0
    out = ""
    s = rows + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = trim(substr(s, start, i - start))
            if line != "":
                at = index_of(line, "=")
                key = line
                val = ""
                if at >= 0:
                    key = trim(substr(line, 0, at))
                    val = trim(substr(line, at + 1, len(line) - at - 1))
                if out != "":
                    out = out + "\n"
                out = out + _fit(key, width) + " : " + val
            start = i + 1
    return out

fn bullet_list_with(items: str, marker: str) -> str:
    out = ""
    s = items + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = trim(substr(s, start, i - start))
            if line != "":
                if out != "":
                    out = out + "\n"
                out = out + marker + " " + line
            start = i + 1
    return out

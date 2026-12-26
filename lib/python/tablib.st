// tablib - export text rows as CSV, TSV, HTML, Markdown, LaTeX, JSON
// Ported subset of Python's tablib library.

fn esc_html(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if c == "&":
            out = out + "&amp;"
        elif c == "<":
            out = out + "&lt;"
        elif c == ">":
            out = out + "&gt;"
        else:
            out = out + c
    return out

fn csv_escape(cell: str) -> str:
    need = contains(cell, ",") || contains(cell, "\"") || contains(cell, "\n")
    dq = chr(34)
    if !need:
        return cell
    out = dq
    for i in 0..len(cell):
        c = char_at(cell, i)
        if c == dq:
            out = out + dq + dq
        else:
            out = out + c
    return out + dq

fn csv_row(cells: str) -> str:
    out = ""
    start = 0
    for i in 0..len(cells) + 1:
        if i == len(cells) || char_at(cells, i) == "|":
            cell = substr(cells, start, i - start)
            if len(out) > 0:
                out = out + ","
            out = out + csv_escape(cell)
            start = i + 1
    return out

fn tsv_row(cells: str) -> str:
    out = ""
    for i in 0..len(cells):
        c = char_at(cells, i)
        if c == "|":
            out = out + "\t"
        else:
            out = out + c
    return out

fn html_row(cells: str) -> str:
    out = "<tr>"
    start = 0
    for i in 0..len(cells) + 1:
        if i == len(cells) || char_at(cells, i) == "|":
            cell = substr(cells, start, i - start)
            out = out + "<td>" + esc_html(cell) + "</td>"
            start = i + 1
    return out + "</tr>"

fn markdown_row(cells: str) -> str:
    out = "|"
    start = 0
    for i in 0..len(cells) + 1:
        if i == len(cells) || char_at(cells, i) == "|":
            cell = trim(substr(cells, start, i - start))
            out = out + " " + cell + " |"
            start = i + 1
    return out

fn latex_row(cells: str) -> str:
    bs = chr(92)
    out = ""
    start = 0
    for i in 0..len(cells) + 1:
        if i == len(cells) || char_at(cells, i) == "|":
            cell = trim(substr(cells, start, i - start))
            if len(out) > 0:
                out = out + " & "
            out = out + cell
            start = i + 1
    return out + " " + bs + bs

fn json_array(cells: str) -> str:
    dq = chr(34)
    out = "["
    start = 0
    for i in 0..len(cells) + 1:
        if i == len(cells) || char_at(cells, i) == "|":
            cell = substr(cells, start, i - start)
            if len(out) > 1:
                out = out + ", "
            out = out + dq + cell + dq
            start = i + 1
    return out + "]"

fn html_header_row(cells: str) -> str:
    out = "<tr>"
    start = 0
    for i in 0..len(cells) + 1:
        if i == len(cells) || char_at(cells, i) == "|":
            cell = substr(cells, start, i - start)
            out = out + "<th>" + esc_html(cell) + "</th>"
            start = i + 1
    return out + "</tr>"

fn html_table(rows: str) -> str:
    out = "<table>"
    s = rows + "\n"
    start = 0
    first = true
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if trim(line) != "":
                if first:
                    out = out + html_header_row(line)
                    first = false
                else:
                    out = out + html_row(line)
            start = i + 1
    return out + "</table>"

fn markdown_table(rows: str) -> str:
    out = ""
    s = rows + "\n"
    start = 0
    first = true
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if trim(line) != "":
                if out != "":
                    out = out + "\n"
                out = out + markdown_row(line)
                if first:
                    sep = "|"
                    cols = split_count(line, "|")
                    for c in 0..cols:
                        sep = sep + " --- |"
                    out = out + "\n" + sep
                    first = false
            start = i + 1
    return out

fn tsv_table(rows: str) -> str:
    out = ""
    s = rows + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if trim(line) != "":
                if out != "":
                    out = out + "\n"
                out = out + tsv_row(line)
            start = i + 1
    return out

fn json_rows(rows: str) -> str:
    out = "["
    s = rows + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if trim(line) != "":
                if out != "[":
                    out = out + ", "
                out = out + json_array(line)
            start = i + 1
    return out + "]"

fn latex_table(rows: str) -> str:
    out = ""
    s = rows + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if trim(line) != "":
                if out != "":
                    out = out + "\n"
                out = out + latex_row(line)
            start = i + 1
    return out

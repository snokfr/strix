// markdown - tiny Markdown text to HTML helpers
// Ported subset of Python's markdown package.

fn heading_level(line: str) -> i32:
    n = 0
    while n < len(line) && n < 6 && char_at(line, n) == "#":
        n += 1
    if n == 0:
        return 0
    if n < len(line) && char_at(line, n) != " ":
        return 0
    return n

fn heading(line: str) -> str:
    lvl = heading_level(line)
    if lvl == 0:
        if trim(line) == "":
            return ""
        return "<p>" + line + "</p>"
    text = trim(substr(line, lvl + 1, len(line) - lvl - 1))
    return "<h{lvl}>{text}</h{lvl}>"

fn replace_all(s: str, old: str, new: str) -> str:
    if old == "":
        return s
    out = ""
    i = 0
    while i < len(s):
        if i + len(old) <= len(s) && substr(s, i, len(old)) == old:
            out = out + new
            i += len(old)
        else:
            out = out + char_at(s, i)
            i += 1
    return out

// to_html turns heading lines and plain lines into simple HTML blocks.
fn to_html(text: str) -> str:
    s = text + "\n"
    out = ""
    start = 0
    first = true
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = trim(substr(s, start, i - start))
            if !first:
                out = out + "\n"
            first = false
            out = out + heading(line)
            start = i + 1
    return out

fn strip_heading_marks(line: str) -> str:
    i = 0
    while i < len(line) && char_at(line, i) == "#":
        i += 1
    while i < len(line) && char_at(line, i) == " ":
        i += 1
    return substr(line, i, len(line) - i)

// strip_markdown removes heading marks, bold stars, and code marks.
fn strip_markdown(text: str) -> str:
    s = text + "\n"
    out = ""
    start = 0
    first = true
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = strip_heading_marks(trim(substr(s, start, i - start)))
            line = replace_all(line, "**", "")
            line = replace_all(line, "`", "")
            if !first:
                out = out + "\n"
            first = false
            out = out + line
            start = i + 1
    return out

fn html_escape(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if c == "&":
            out = out + "&amp;"
        elif c == "<":
            out = out + "&lt;"
        elif c == ">":
            out = out + "&gt;"
        elif c == "\"":
            out = out + "&quot;"
        else:
            out = out + c
    return out

fn bold(s: str) -> str:
    return "**" + s + "**"

fn has_heading(text: str) -> bool:
    s = text + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            if heading_level(trim(substr(s, start, i - start))) > 0:
                return true
            start = i + 1
    return false

fn italic(s: str) -> str:
    return "*" + s + "*"

fn code_span(s: str) -> str:
    return "`" + s + "`"

fn link(text: str, url: str) -> str:
    return "[" + text + "](" + url + ")"

fn image(alt: str, url: str) -> str:
    return "![" + alt + "](" + url + ")"

fn bullet(item: str) -> str:
    return "- " + item

fn numbered(n: i32, item: str) -> str:
    return "{n}. {item}"

fn blockquote(line: str) -> str:
    return "> " + line

fn count_headings(text: str) -> i32:
    s = text + "\n"
    count = 0
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            if heading_level(trim(substr(s, start, i - start))) > 0:
                count += 1
            start = i + 1
    return count

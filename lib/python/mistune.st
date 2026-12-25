// mistune - small Markdown-to-HTML helper functions
// Ported subset of Python's mistune library.

fn escape_html(s: str) -> str:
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
        elif c == "'":
            out = out + "&#39;"
        else:
            out = out + c
    return out

fn strong(text: str) -> str:
    return "<strong>" + escape_html(text) + "</strong>"

fn emphasis(text: str) -> str:
    return "<em>" + escape_html(text) + "</em>"

fn code_span(text: str) -> str:
    return "<code>" + escape_html(text) + "</code>"

fn link(url: str, label: str) -> str:
    return "<a href=\"" + escape_html(url) + "\">" + escape_html(label) + "</a>"

fn heading(level: i32, text: str) -> str:
    n = level
    if n < 1:
        n = 1
    if n > 6:
        n = 6
    tag = "<h" + str(n) + ">"
    end = "</h" + str(n) + ">"
    return tag + escape_html(text) + end

fn paragraph(text: str) -> str:
    return "<p>" + escape_html(text) + "</p>"

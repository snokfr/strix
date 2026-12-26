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

// blockquote wraps escaped text in a blockquote element.
fn blockquote(text: str) -> str:
    return "<blockquote>" + escape_html(text) + "</blockquote>"

fn _list_items(items: str, tag: str) -> str:
    out = "<" + tag + ">"
    start = 0
    for i in 0..=len(items):
        if i == len(items) || char_at(items, i) == "\n":
            item = trim(substr(items, start, i - start))
            if item != "":
                out += "<li>" + escape_html(item) + "</li>"
            start = i + 1
    return out + "</" + tag + ">"

// unordered_list turns newline-separated items into a <ul> list.
fn unordered_list(items: str) -> str:
    return _list_items(items, "ul")

// ordered_list turns newline-separated items into an <ol> list.
fn ordered_list(items: str) -> str:
    return _list_items(items, "ol")

// image builds an img tag with escaped URL and alt text.
fn image(url: str, alt: str) -> str:
    return "<img src=\"" + escape_html(url) + "\" alt=\"" + escape_html(alt) + "\" />"

// strikethrough wraps escaped text in a del element.
fn strikethrough(text: str) -> str:
    return "<del>" + escape_html(text) + "</del>"

// mark wraps escaped text in a mark element.
fn mark(text: str) -> str:
    return "<mark>" + escape_html(text) + "</mark>"

// parse_heading converts a "## Title" line into an h2 element.
fn parse_heading(line: str) -> str:
    t = trim(line)
    level = 0
    while level < len(t) && char_at(t, level) == "#":
        level += 1
    if level < 1 || level > 6 || level >= len(t) || char_at(t, level) != " ":
        return ""
    return heading(level, trim(substr(t, level + 1, len(t) - level - 1)))

// jinja2 - Small text templates with {{ name }} placeholders
// Ported subset of Python's Jinja2 template library.

fn braces() -> str:
    return chr(123) + chr(123)

fn close_braces() -> str:
    return chr(125) + chr(125)

fn replace_all(s: str, old: str, new: str) -> str:
    if old == "":
        return s
    out = ""
    i = 0
    n = len(s)
    while i < n:
        pos = index_of(substr(s, i, n - i), old)
        if pos < 0:
            out += substr(s, i, n - i)
            return out
        out += substr(s, i, pos) + new
        i += pos + len(old)
    return out

fn has_var(tpl: str, name: str) -> bool:
    o = braces()
    c = close_braces()
    if index_of(tpl, o + name + c) >= 0:
        return true
    return index_of(tpl, o + " " + name + " " + c) >= 0

fn render(tpl: str, name: str, value: str) -> str:
    o = braces()
    c = close_braces()
    out = replace_all(tpl, o + " " + name + " " + c, value)
    out = replace_all(out, o + name + c, value)
    return out

fn render_two(tpl: str, name1: str, value1: str, name2: str, value2: str) -> str:
    return render(render(tpl, name1, value1), name2, value2)

fn strip_blocks(tpl: str) -> str:
    // Removes {# comments #} and {% statement %} blocks.
    out = ""
    i = 0
    n = len(tpl)
    while i < n:
        if i + 1 < n:
            pair = char_at(tpl, i) + char_at(tpl, i + 1)
            if pair == chr(123) + "%":
                j = i + 2
                while j + 1 < n && !(char_at(tpl, j) == "%" && char_at(tpl, j + 1) == chr(125)):
                    j += 1
                if j + 1 < n:
                    i = j + 2
                else:
                    i = n
                continue
            if pair == chr(123) + "#":
                j = i + 2
                while j + 1 < n && !(char_at(tpl, j) == "#" && char_at(tpl, j + 1) == chr(125)):
                    j += 1
                if j + 1 < n:
                    i = j + 2
                else:
                    i = n
                continue
        out += char_at(tpl, i)
        i += 1
    return out

fn escape_html(s: str) -> str:
    t = replace_all(s, "&", "&amp;")
    t = replace_all(t, "<", "&lt;")
    t = replace_all(t, ">", "&gt;")
    t = replace_all(t, "\"", "&quot;")
    return replace_all(t, "'", "&#39;")

fn render_escaped(tpl: str, name: str, value: str) -> str:
    return render(tpl, name, escape_html(value))

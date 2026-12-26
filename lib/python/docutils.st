// docutils - reStructuredText text helpers
// Ported subset of Python's docutils library.

fn rst_escape(s: str) -> str:
    bs = chr(92)
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if c == bs || c == "*" || c == "_" || c == "`" || c == "|":
            out = out + bs
        out = out + c
    return out

fn section_title(text: str, ch: str) -> str:
    mark = ch
    if len(mark) == 0:
        mark = "="
    mark = char_at(mark, 0)
    return text + "\n" + repeat(mark, len(text))

fn is_adornment(line: str, ch: str) -> bool:
    if len(line) == 0 || len(ch) != 1:
        return false
    for i in 0..len(line):
        if char_at(line, i) != ch:
            return false
    return true

fn bullet_list(items: str) -> str:
    out = ""
    start = 0
    for i in 0..len(items) + 1:
        if i == len(items) || char_at(items, i) == "|":
            item = trim(substr(items, start, i - start))
            if len(item) > 0:
                out = out + "- " + item + "\n"
            start = i + 1
    return out

fn numbered_list(items: str) -> str:
    out = ""
    start = 0
    n = 0
    for i in 0..len(items) + 1:
        if i == len(items) || char_at(items, i) == "|":
            item = trim(substr(items, start, i - start))
            if len(item) > 0:
                n += 1
                out = out + str(n) + ". " + item + "\n"
            start = i + 1
    return out

fn literal_block(text: str) -> str:
    prefix = "::\n\n    "
    body = text
    if len(text) > 0:
        lines = ""
        start = 0
        for i in 0..len(text) + 1:
            if i == len(text) || char_at(text, i) == "\n":
                line = substr(text, start, i - start)
                lines = lines + "    " + line
                if i < len(text):
                    lines = lines + "\n"
                start = i + 1
        body = lines
    return prefix + body

fn transition(ch: str, width: i32) -> str:
    mark = ch
    if len(mark) == 0:
        mark = "-"
    mark = char_at(mark, 0)
    w = width
    if w < 1:
        w = 1
    return repeat(mark, w)

fn field_list(pairs: str) -> str:
    out = ""
    n = split_count(pairs, "|")
    for i in 0..n:
        part = trim(split_get(pairs, "|", i))
        if len(part) > 0:
            eq = index_of(part, "=")
            if eq > 0:
                key = trim(substr(part, 0, eq))
                val = trim(substr(part, eq + 1, len(part) - eq - 1))
                out = out + ":" + key + ": " + val + chr(10)
    return out

fn option_list(items: str) -> str:
    out = ""
    n = split_count(items, "|")
    for i in 0..n:
        part = trim(split_get(items, "|", i))
        if len(part) > 0:
            eq = index_of(part, "=")
            if eq >= 0:
                opt = trim(substr(part, 0, eq))
                desc = trim(substr(part, eq + 1, len(part) - eq - 1))
                out = out + opt + "  " + desc + chr(10)
            else:
                out = out + part + chr(10)
    return out

fn inline_code(text: str) -> str:
    return "``" + text + "``"

fn strong(text: str) -> str:
    return "**" + text + "**"

fn emphasis(text: str) -> str:
    return "*" + text + "*"

fn link(text: str, url: str) -> str:
    if url == "":
        return "`" + text + "`_"
    return "`" + text + " <" + url + ">`_"

fn comment(text: str) -> str:
    return ".. " + text

fn definition_term(term: str, meaning: str) -> str:
    return term + "\n    " + meaning

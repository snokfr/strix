// csv - read and write simple comma-separated rows.
// Ported subset of Python's csv module.

fn escape_field(s: str) -> str:
    need = false
    for i in 0..len(s):
        c = char_at(s, i)
        if c == "," || c == "\"" || c == "\n" || c == "\r":
            need = true
    if !need:
        return s
    out = "\""
    for i in 0..len(s):
        c = char_at(s, i)
        if c == "\"":
            out = out + "\"\""
        else:
            out = out + c
    return out + "\""

fn field_count(line: str) -> i32:
    if len(line) == 0:
        return 0
    n = 0
    quoted = false
    for i in 0..len(line):
        c = char_at(line, i)
        if c == "\"":
            quoted = !quoted
        elif c == "," && !quoted:
            n += 1
    return n + 1

fn get_field(line: str, index: i32) -> str:
    if len(line) == 0:
        return ""
    n = len(line)
    i = 0
    cur = 0
    out = ""
    while i <= n:
        if i == n || char_at(line, i) == ",":
            if cur == index:
                return out
            cur += 1
            out = ""
            i += 1
            continue
        c = char_at(line, i)
        if c == "\"" && len(out) == 0:
            i += 1
            while i < n:
                c2 = char_at(line, i)
                if c2 == "\"":
                    if i + 1 < n && char_at(line, i + 1) == "\"":
                        out = out + "\""
                        i += 2
                    else:
                        i += 1
                        break
                else:
                    out = out + c2
                    i += 1
            continue
        out = out + c
        i += 1
    return ""

fn get_last_field(line: str) -> str:
    n = field_count(line)
    if n == 0:
        return ""
    return get_field(line, n - 1)

fn join_fields(a: str, b: str, c: str) -> str:
    return escape_field(a) + "," + escape_field(b) + "," + escape_field(c)

fn clean_row(line: str) -> str:
    n = field_count(line)
    out = ""
    for i in 0..n:
        if i > 0:
            out = out + ","
        out = out + escape_field(trim(get_field(line, i)))
    return out

fn row_to_tsv(line: str) -> str:
    n = field_count(line)
    out = ""
    for i in 0..n:
        if i > 0:
            out = out + "\t"
        out = out + get_field(line, i)
    return out

fn field_index(line: str, value: str) -> i32:
    n = field_count(line)
    for i in 0..n:
        if get_field(line, i) == value:
            return i
    return -1

fn prepend_field(line: str, value: str) -> str:
    if line == "":
        return escape_field(value)
    return escape_field(value) + "," + line

fn append_field(line: str, value: str) -> str:
    if line == "":
        return escape_field(value)
    return line + "," + escape_field(value)

fn replace_field(line: str, index: i32, value: str) -> str:
    n = field_count(line)
    if index < 0 || index >= n:
        return line
    out = ""
    for i in 0..n:
        if i > 0:
            out = out + ","
        if i == index:
            out = out + escape_field(value)
        else:
            out = out + escape_field(get_field(line, i))
    return out

fn row_sum_numeric(line: str) -> f64:
    n = field_count(line)
    total = 0.0
    for i in 0..n:
        f = trim(get_field(line, i))
        if f != "":
            total = total + parse_float(f)
    return total

fn count_rows(text: str) -> i32:
    if text == "":
        return 0
    total = 0
    start = 0
    for i in 0..=len(text):
        if i == len(text) || char_at(text, i) == "\n":
            line = trim(substr(text, start, i - start))
            if line != "":
                total += 1
            start = i + 1
    return total

fn first_row(text: str) -> str:
    p = index_of(text, "\n")
    if p < 0:
        return trim(text)
    return trim(substr(text, 0, p))

fn last_row(text: str) -> str:
    p = index_of(text, "\n")
    if p < 0:
        return trim(text)
    last = p
    for i in 0..len(text):
        if char_at(text, i) == "\n":
            last = i
    return trim(substr(text, last + 1, len(text) - last - 1))

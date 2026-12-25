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

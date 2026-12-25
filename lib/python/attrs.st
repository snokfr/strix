// attrs - record fields kept as name=value pairs
// Ported subset of Python's attrs library.

fn field_pair(name: str, value: str) -> str:
    return name + "=" + value

fn has_field(record: str, name: str) -> bool:
    start = 0
    for i in 0..len(record) + 1:
        if i == len(record) || char_at(record, i) == ";":
            seg = trim(substr(record, start, i - start))
            eq = index_of(seg, "=")
            if eq > 0 && trim(substr(seg, 0, eq)) == name:
                return true
            start = i + 1
    return false

fn parse_field(record: str, name: str) -> str:
    start = 0
    for i in 0..len(record) + 1:
        if i == len(record) || char_at(record, i) == ";":
            seg = trim(substr(record, start, i - start))
            eq = index_of(seg, "=")
            if eq > 0 && trim(substr(seg, 0, eq)) == name:
                return substr(seg, eq + 1, len(seg) - eq - 1)
            start = i + 1
    return ""

fn with_field(record: str, name: str, value: str) -> str:
    out = ""
    found = false
    start = 0
    for i in 0..len(record) + 1:
        if i == len(record) || char_at(record, i) == ";":
            seg = trim(substr(record, start, i - start))
            if len(seg) > 0:
                eq = index_of(seg, "=")
                if eq > 0 && trim(substr(seg, 0, eq)) == name:
                    seg = name + "=" + value
                    found = true
                if len(out) > 0:
                    out = out + ";"
                out = out + seg
            start = i + 1
    if !found:
        if len(out) > 0:
            out = out + ";"
        out = out + name + "=" + value
    return out

fn field_count(record: str) -> i32:
    n = 0
    start = 0
    for i in 0..len(record) + 1:
        if i == len(record) || char_at(record, i) == ";":
            seg = trim(substr(record, start, i - start))
            if len(seg) > 0:
                n += 1
            start = i + 1
    return n

fn to_tuple_text(record: str) -> str:
    out = "("
    start = 0
    for i in 0..len(record) + 1:
        if i == len(record) || char_at(record, i) == ";":
            seg = trim(substr(record, start, i - start))
            eq = index_of(seg, "=")
            if eq > 0:
                val = substr(seg, eq + 1, len(seg) - eq - 1)
                if len(out) > 1:
                    out = out + ", "
                out = out + val
            start = i + 1
    return out + ")"

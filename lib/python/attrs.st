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

fn without_field(record: str, name: str) -> str:
    out = ""
    start = 0
    for i in 0..len(record) + 1:
        if i == len(record) || char_at(record, i) == ";":
            seg = trim(substr(record, start, i - start))
            if len(seg) > 0:
                eq = index_of(seg, "=")
                drop = false
                if eq > 0 && trim(substr(seg, 0, eq)) == name:
                    drop = true
                if !drop:
                    if len(out) > 0:
                        out = out + ";"
                    out = out + seg
            start = i + 1
    return out

fn rename_field(record: str, old_name: str, new_name: str) -> str:
    out = ""
    start = 0
    for i in 0..len(record) + 1:
        if i == len(record) || char_at(record, i) == ";":
            seg = trim(substr(record, start, i - start))
            if len(seg) > 0:
                eq = index_of(seg, "=")
                if eq > 0 && trim(substr(seg, 0, eq)) == old_name:
                    seg = new_name + "=" + substr(seg, eq + 1, len(seg) - eq - 1)
                if len(out) > 0:
                    out = out + ";"
                out = out + seg
            start = i + 1
    return out

fn field_names(record: str) -> str:
    out = ""
    start = 0
    for i in 0..len(record) + 1:
        if i == len(record) || char_at(record, i) == ";":
            seg = trim(substr(record, start, i - start))
            eq = index_of(seg, "=")
            if eq > 0:
                if len(out) > 0:
                    out = out + ","
                out = out + trim(substr(seg, 0, eq))
            start = i + 1
    return out

fn field_values(record: str) -> str:
    out = ""
    start = 0
    for i in 0..len(record) + 1:
        if i == len(record) || char_at(record, i) == ";":
            seg = trim(substr(record, start, i - start))
            eq = index_of(seg, "=")
            if eq > 0:
                if len(out) > 0:
                    out = out + ","
                out = out + substr(seg, eq + 1, len(seg) - eq - 1)
            start = i + 1
    return out

fn get_or(record: str, name: str, fallback: str) -> str:
    if has_field(record, name):
        return parse_field(record, name)
    return fallback

fn merge_records(a: str, b: str) -> str:
    out = a
    start = 0
    for i in 0..len(b) + 1:
        if i == len(b) || char_at(b, i) == ";":
            seg = trim(substr(b, start, i - start))
            eq = index_of(seg, "=")
            if eq > 0:
                key = trim(substr(seg, 0, eq))
                val = substr(seg, eq + 1, len(seg) - eq - 1)
                out = with_field(out, key, val)
            start = i + 1
    return out

// box - records of key=value pairs separated by semicolons (box-style)
// Ported subset of Python's python-box library.

fn segment_key(seg: str) -> str:
    eq = index_of(seg, "=")
    if eq < 0:
        return trim(seg)
    return trim(substr(seg, 0, eq))

fn segment_value(seg: str) -> str:
    eq = index_of(seg, "=")
    if eq < 0:
        return ""
    return trim(substr(seg, eq + 1, len(seg) - eq - 1))

fn get_value(record: str, key: str) -> str:
    start = 0
    for i in 0..len(record) + 1:
        if i == len(record) || char_at(record, i) == ";":
            seg = trim(substr(record, start, i - start))
            if len(seg) > 0 && segment_key(seg) == key:
                return segment_value(seg)
            start = i + 1
    return ""

fn has_key(record: str, key: str) -> bool:
    start = 0
    for i in 0..len(record) + 1:
        if i == len(record) || char_at(record, i) == ";":
            seg = trim(substr(record, start, i - start))
            if len(seg) > 0 && segment_key(seg) == key:
                return true
            start = i + 1
    return false

fn set_value(record: str, key: str, value: str) -> str:
    out = ""
    found = false
    start = 0
    for i in 0..len(record) + 1:
        if i == len(record) || char_at(record, i) == ";":
            seg = trim(substr(record, start, i - start))
            if len(seg) > 0:
                if segment_key(seg) == key:
                    seg = key + "=" + value
                    found = true
                if len(out) > 0:
                    out = out + ";"
                out = out + seg
            start = i + 1
    if !found:
        if len(out) > 0:
            out = out + ";"
        out = out + key + "=" + value
    return out

fn delete_key(record: str, key: str) -> str:
    out = ""
    start = 0
    for i in 0..len(record) + 1:
        if i == len(record) || char_at(record, i) == ";":
            seg = trim(substr(record, start, i - start))
            if len(seg) > 0 && segment_key(seg) != key:
                if len(out) > 0:
                    out = out + ";"
                out = out + seg
            start = i + 1
    return out

fn keys_of(record: str) -> str:
    out = ""
    start = 0
    for i in 0..len(record) + 1:
        if i == len(record) || char_at(record, i) == ";":
            seg = trim(substr(record, start, i - start))
            if len(seg) > 0:
                if len(out) > 0:
                    out = out + ","
                out = out + segment_key(seg)
            start = i + 1
    return out

fn values_of(record: str) -> str:
    out = ""
    start = 0
    for i in 0..len(record) + 1:
        if i == len(record) || char_at(record, i) == ";":
            seg = trim(substr(record, start, i - start))
            if len(seg) > 0:
                if len(out) > 0:
                    out = out + ","
                out = out + segment_value(seg)
            start = i + 1
    return out

fn merge_records(a: str, b: str) -> str:
    out = a
    start = 0
    for i in 0..len(b) + 1:
        if i == len(b) || char_at(b, i) == ";":
            seg = trim(substr(b, start, i - start))
            if len(seg) > 0:
                k = segment_key(seg)
                v = segment_value(seg)
                if len(k) > 0:
                    out = set_value(out, k, v)
            start = i + 1
    return out

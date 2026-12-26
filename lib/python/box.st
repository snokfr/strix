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

fn _is_int_text(s: str) -> bool:
    if len(s) == 0:
        return false
    start = 0
    if char_at(s, 0) == "-" || char_at(s, 0) == "+":
        start = 1
    if start >= len(s):
        return false
    for i in start..len(s):
        o = ord(char_at(s, i))
        if o < 48 || o > 57:
            return false
    return true

fn _has_digit(s: str) -> bool:
    for i in 0..len(s):
        o = ord(char_at(s, i))
        if o >= 48 && o <= 57:
            return true
    return false

fn rename_key(record: str, old_key: str, new_key: str) -> str:
    if old_key == new_key || !has_key(record, old_key):
        return record
    v = get_value(record, old_key)
    return set_value(delete_key(record, old_key), new_key, v)

fn count_keys(record: str) -> i32:
    n = 0
    start = 0
    for i in 0..len(record) + 1:
        if i == len(record) || char_at(record, i) == ";":
            if len(trim(substr(record, start, i - start))) > 0:
                n += 1
            start = i + 1
    return n

fn to_query_string(record: str) -> str:
    out = ""
    start = 0
    for i in 0..len(record) + 1:
        if i == len(record) || char_at(record, i) == ";":
            seg = trim(substr(record, start, i - start))
            if len(seg) > 0:
                if len(out) > 0:
                    out = out + "&"
                out = out + url_escape(segment_key(seg)) + "=" + url_escape(segment_value(seg))
            start = i + 1
    return out

fn from_query_string(query: str) -> str:
    out = ""
    if trim(query) == "":
        return out
    n = split_count(query, "&")
    for i in 0..n:
        part = trim(split_get(query, "&", i))
        if len(part) > 0:
            eq = index_of(part, "=")
            k = part
            v = ""
            if eq >= 0:
                k = substr(part, 0, eq)
                v = substr(part, eq + 1, len(part) - eq - 1)
            k = url_unescape(k)
            if len(k) > 0:
                out = set_value(out, k, url_unescape(v))
    return out

fn keys_with_prefix(record: str, prefix: str) -> str:
    out = ""
    start = 0
    for i in 0..len(record) + 1:
        if i == len(record) || char_at(record, i) == ";":
            seg = trim(substr(record, start, i - start))
            if len(seg) > 0:
                k = segment_key(seg)
                if starts_with(k, prefix):
                    if len(out) > 0:
                        out = out + ","
                    out = out + k
            start = i + 1
    return out

fn get_bool(record: str, key: str, fallback: bool) -> bool:
    v = lower(trim(get_value(record, key)))
    if v == "true" || v == "1" || v == "yes" || v == "on":
        return true
    if v == "false" || v == "0" || v == "no" || v == "off":
        return false
    return fallback

fn get_int(record: str, key: str, fallback: i32) -> i32:
    v = trim(get_value(record, key))
    if !_is_int_text(v):
        return fallback
    return parse_int(v)

fn get_float(record: str, key: str, fallback: f64) -> f64:
    v = trim(get_value(record, key))
    if !_has_digit(v):
        return fallback
    return parse_float(v)

// structlog - structured key=value log records
// Ported subset of Python's structlog library.

fn level_number(name: str) -> i32:
    n = lower(trim(name))
    if n == "debug":
        return 10
    if n == "info":
        return 20
    if n == "warning" || n == "warn":
        return 30
    if n == "error":
        return 40
    if n == "critical":
        return 50
    return 0

fn is_error(name: str) -> bool:
    return level_number(name) >= 40

fn needs_quote(value: str) -> bool:
    if len(value) == 0:
        return true
    for i in 0..len(value):
        c = char_at(value, i)
        if c == " " || c == "=" || c == "\"" || c == "\t" || c == "\n":
            return true
    return false

fn quote_value(value: str) -> str:
    if !needs_quote(value):
        return value
    bs = chr(92)
    dq = chr(34)
    out = dq
    for i in 0..len(value):
        c = char_at(value, i)
        if c == dq || c == bs:
            out = out + bs + c
        else:
            out = out + c
    return out + dq

fn key_value(key: str, value: str) -> str:
    return key + "=" + quote_value(value)

fn event_record(event: str, key1: str, val1: str, key2: str, val2: str) -> str:
    return event + " " + key_value(key1, val1) + " " + key_value(key2, val2)

fn render_pairs(pairs: str) -> str:
    out = ""
    start = 0
    for i in 0..len(pairs) + 1:
        if i == len(pairs) || char_at(pairs, i) == "|":
            pair = trim(substr(pairs, start, i - start))
            if len(pair) > 0:
                eq = index_of(pair, "=")
                if eq > 0:
                    k = trim(substr(pair, 0, eq))
                    v = trim(substr(pair, eq + 1, len(pair) - eq - 1))
                    if len(out) > 0:
                        out = out + " "
                    out = out + key_value(k, v)
            start = i + 1
    return out

fn key_value_int(key: str, value: i32) -> str:
    return key + "=" + str(value)

fn key_value_bool(key: str, value: bool) -> str:
    if value:
        return key + "=true"
    return key + "=false"

fn unquote_value(value: str) -> str:
    dq = chr(34)
    if len(value) < 2 || char_at(value, 0) != dq || char_at(value, len(value) - 1) != dq:
        return value
    inner = substr(value, 1, len(value) - 2)
    bs = chr(92)
    out = ""
    i = 0
    while i < len(inner):
        c = char_at(inner, i)
        if c == bs && i + 1 < len(inner):
            n = char_at(inner, i + 1)
            if n == dq || n == bs:
                out = out + n
                i += 2
            else:
                out = out + c
                i += 1
        else:
            out = out + c
            i += 1
    return out

fn count_pairs(pairs: str) -> i32:
    n = 0
    start = 0
    for i in 0..len(pairs) + 1:
        if i == len(pairs) || char_at(pairs, i) == "|":
            pair = trim(substr(pairs, start, i - start))
            if len(pair) > 0 && index_of(pair, "=") > 0:
                n += 1
            start = i + 1
    return n

fn pair_keys(pairs: str) -> str:
    out = ""
    start = 0
    for i in 0..len(pairs) + 1:
        if i == len(pairs) || char_at(pairs, i) == "|":
            pair = trim(substr(pairs, start, i - start))
            eq = index_of(pair, "=")
            if eq > 0:
                k = trim(substr(pair, 0, eq))
                if len(out) > 0:
                    out = out + ","
                out = out + k
            start = i + 1
    return out

fn merge_records(a: str, b: str) -> str:
    left = trim(a)
    right = trim(b)
    if len(left) == 0:
        return right
    if len(right) == 0:
        return left
    return left + " " + right

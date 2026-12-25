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

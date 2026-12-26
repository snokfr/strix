// croniter - cron field matching and alignment helpers
// Ported subset of Python's croniter library.
// Fields support `*`, `*/n`, `a`, `a-b`, `a-b/n`, and comma lists.

fn nth_field(expr: str, n: i32) -> str:
    count = 0
    cur = ""
    i = 0
    while i < len(expr):
        c = char_at(expr, i)
        if c == " " || c == "\t":
            if cur != "":
                if count == n:
                    return cur
                count += 1
                cur = ""
        else:
            cur = cur + c
        i += 1
    if cur != "" && count == n:
        return cur
    return ""

fn atom_matches(part: str, value: i32) -> bool:
    p = trim(part)
    if p == "":
        return false
    if p == "*":
        return true
    if starts_with(p, "*/"):
        every = parse_int(substr(p, 2, len(p) - 2))
        if every <= 0:
            return false
        return value % every == 0
    dash = index_of(p, "-")
    if dash >= 0:
        rest = substr(p, dash + 1, len(p) - dash - 1)
        every = 1
        slash = index_of(rest, "/")
        hi_text = rest
        if slash >= 0:
            every = parse_int(substr(rest, slash + 1, len(rest) - slash - 1))
            hi_text = substr(rest, 0, slash)
            if every <= 0:
                return false
        lo = parse_int(substr(p, 0, dash))
        hi = parse_int(hi_text)
        if value < lo || value > hi:
            return false
        return (value - lo) % every == 0
    return parse_int(p) == value

fn field_matches(field: str, value: i32) -> bool:
    f = trim(field)
    if f == "":
        return false
    start = 0
    for i in 0..=len(f):
        c = char_at(f, i)
        if c == "," || i == len(f):
            part = substr(f, start, i - start)
            if atom_matches(part, value):
                return true
            start = i + 1
    return false

fn valid_field(field: str, low: i32, high: i32) -> bool:
    f = trim(field)
    if f == "":
        return false
    start = 0
    for i in 0..=len(f):
        c = char_at(f, i)
        if c == "," || i == len(f):
            p = trim(substr(f, start, i - start))
            start = i + 1
            if p == "":
                return false
            if p == "*":
                continue
            if starts_with(p, "*/"):
                every = parse_int(substr(p, 2, len(p) - 2))
                if every <= 0:
                    return false
                continue
            dash = index_of(p, "-")
            if dash >= 0:
                rest = substr(p, dash + 1, len(p) - dash - 1)
                slash = index_of(rest, "/")
                every = 1
                hi_text = rest
                if slash >= 0:
                    every = parse_int(substr(rest, slash + 1, len(rest) - slash - 1))
                    hi_text = substr(rest, 0, slash)
                lo = parse_int(substr(p, 0, dash))
                hi = parse_int(hi_text)
                if every <= 0 || lo < low || hi > high || lo > hi:
                    return false
                continue
            v = parse_int(p)
            if v < low || v > high:
                return false
    return true

fn step_value(value: i32, start: i32, every: i32) -> i32:
    if every <= 0:
        return value
    if value <= start:
        return start
    off = (value - start) % every
    if off == 0:
        return value
    return value + every - off

fn cron_matches(minute: i32, hour: i32, dom: i32, month: i32, dow: i32, expr: str) -> bool:
    if minute < 0 || minute > 59 || hour < 0 || hour > 23:
        return false
    if dom < 1 || dom > 31 || month < 1 || month > 12 || dow < 0 || dow > 7:
        return false
    fields = trim(expr)
    if nth_field(fields, 5) != "":
        return false
    if !field_matches(nth_field(fields, 0), minute):
        return false
    if !field_matches(nth_field(fields, 1), hour):
        return false
    if !field_matches(nth_field(fields, 2), dom):
        return false
    if !field_matches(nth_field(fields, 3), month):
        return false
    if !field_matches(nth_field(fields, 4), dow):
        return false
    return true

fn field_count(expr: str) -> i32:
    n = 0
    in_field = false
    for i in 0..len(expr):
        c = char_at(expr, i)
        if c == " " || c == "\t":
            in_field = false
        else:
            if !in_field:
                n += 1
                in_field = true
    return n

fn expand_field(field: str, low: i32, high: i32) -> str:
    if high < low:
        return ""
    out = ""
    for v in low..=high:
        if field_matches(field, v):
            if len(out) > 0:
                out = out + ","
            out = out + str(v)
    return out

fn next_matching(field: str, from_value: i32, low: i32, high: i32) -> i32:
    if high < low:
        return -1
    start = from_value
    if start < low:
        start = low
    for v in start..=high:
        if field_matches(field, v):
            return v
    return -1

fn previous_matching(field: str, from_value: i32, low: i32, high: i32) -> i32:
    if high < low:
        return -1
    v = from_value
    if v > high:
        v = high
    while v >= low:
        if field_matches(field, v):
            return v
        v -= 1
    return -1

fn is_valid_cron(expr: str) -> bool:
    if field_count(expr) != 5:
        return false
    if !valid_field(nth_field(expr, 0), 0, 59):
        return false
    if !valid_field(nth_field(expr, 1), 0, 23):
        return false
    if !valid_field(nth_field(expr, 2), 1, 31):
        return false
    if !valid_field(nth_field(expr, 3), 1, 12):
        return false
    return valid_field(nth_field(expr, 4), 0, 7)

fn describe_field(field: str) -> str:
    f = trim(field)
    if f == "*":
        return "every value"
    if starts_with(f, "*/"):
        return "every " + substr(f, 2, len(f) - 2)
    if index_of(f, ",") >= 0:
        return "list of values"
    if index_of(f, "/") >= 0 && index_of(f, "-") >= 0:
        return "range with step"
    if index_of(f, "-") >= 0:
        return "range"
    return "exact value"

fn describe_cron(expr: str) -> str:
    if !is_valid_cron(expr):
        return "invalid cron"
    return "minute=" + describe_field(nth_field(expr, 0)) + "; hour=" + describe_field(nth_field(expr, 1)) + "; day=" + describe_field(nth_field(expr, 2)) + "; month=" + describe_field(nth_field(expr, 3)) + "; weekday=" + describe_field(nth_field(expr, 4))

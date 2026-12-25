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

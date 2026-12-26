// functools - small function-combining helpers
// Ported subset of Python's functools library.

fn identity(x: i32) -> i32:
    return x

fn apply_op(op: str, x: i32) -> i32:
    if op == "inc":
        return x + 1
    if op == "dec":
        return x - 1
    if op == "double":
        return x * 2
    if op == "square":
        return x * x
    if op == "negate":
        return -x
    if op == "half":
        return x / 2
    return x

fn apply_twice(op: str, x: i32) -> i32:
    return apply_op(op, apply_op(op, x))

fn apply_times(op: str, x: i32, n: i32) -> i32:
    if n <= 0:
        return x
    v = x
    for i in 0..n:
        v = apply_op(op, v)
    return v

fn pipeline(op1: str, op2: str, x: i32) -> i32:
    return apply_op(op2, apply_op(op1, x))

fn apply_text_op(op: str, s: str) -> str:
    if op == "upper":
        return upper(s)
    if op == "lower":
        return lower(s)
    if op == "trim":
        return trim(s)
    if op == "reverse":
        return reverse(s)
    if op == "start":
        return trim_start(s)
    if op == "end":
        return trim_end(s)
    return s

fn pipeline3(op1: str, op2: str, op3: str, x: i32) -> i32:
    return apply_op(op3, apply_op(op2, apply_op(op1, x)))

fn reduce_add(values: str) -> i32:
    if trim(values) == "":
        return 0
    total = 0
    n = split_count(values, ",")
    for i in 0..n:
        p = trim(split_get(values, ",", i))
        if p != "":
            total += parse_int(p)
    return total

fn reduce_max(values: str) -> i32:
    has = false
    best = 0
    n = split_count(values, ",")
    for i in 0..n:
        p = trim(split_get(values, ",", i))
        if p != "":
            v = parse_int(p)
            if !has || v > best:
                best = v
                has = true
    return best

fn reduce_min(values: str) -> i32:
    has = false
    best = 0
    n = split_count(values, ",")
    for i in 0..n:
        p = trim(split_get(values, ",", i))
        if p != "":
            v = parse_int(p)
            if !has || v < best:
                best = v
                has = true
    return best

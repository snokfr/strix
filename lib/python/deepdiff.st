// deepdiff - report where two texts differ
// Ported subset of Python's deepdiff library.

fn first_diff(a: str, b: str) -> i32:
    limit = min(len(a), len(b))
    for i in 0..limit:
        if char_at(a, i) != char_at(b, i):
            return i
    if len(a) == len(b):
        return -1
    return limit

fn common_prefix(a: str, b: str) -> str:
    limit = min(len(a), len(b))
    n = 0
    while n < limit && char_at(a, n) == char_at(b, n):
        n += 1
    return substr(a, 0, n)

fn common_suffix(a: str, b: str) -> str:
    limit = min(len(a), len(b))
    n = 0
    while n < limit && char_at(a, len(a) - 1 - n) == char_at(b, len(b) - 1 - n):
        n += 1
    return substr(a, len(a) - n, n)

fn changed_chars(a: str, b: str) -> i32:
    limit = min(len(a), len(b))
    n = 0
    for i in 0..limit:
        if char_at(a, i) != char_at(b, i):
            n += 1
    if len(a) > limit:
        n += len(a) - limit
    if len(b) > limit:
        n += len(b) - limit
    return n

fn line_delta(a: str, b: str) -> i32:
    la = 0
    lb = 0
    if len(a) > 0:
        la = 1
        for i in 0..len(a):
            if char_at(a, i) == "\n":
                la += 1
        if char_at(a, len(a) - 1) == "\n":
            la -= 1
    if len(b) > 0:
        lb = 1
        for i in 0..len(b):
            if char_at(b, i) == "\n":
                lb += 1
        if char_at(b, len(b) - 1) == "\n":
            lb -= 1
    return la - lb

fn diff_summary(a: str, b: str) -> str:
    at = first_diff(a, b)
    if at < 0:
        return "equal"
    if at >= len(a) || at >= len(b):
        if len(a) < len(b):
            return "first difference at " + str(at) + ": a ends, b continues"
        return "first difference at " + str(at) + ": b ends, a continues"
    return "first difference at " + str(at) + ": '" + char_at(a, at) + "' -> '" + char_at(b, at) + "'"

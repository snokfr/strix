// semver - Parse, compare, and bump semantic version strings
// Ported subset of Python's semver package.

fn all_digits(s: str) -> bool:
    if len(s) == 0:
        return false
    for i in 0..len(s):
        o = ord(char_at(s, i))
        if o < 48 || o > 57:
            return false
    return true

fn core_part(s: str) -> str:
    // Drop build metadata (+...) and prerelease (-...).
    t = s
    plus = index_of(t, "+")
    if plus >= 0:
        t = substr(t, 0, plus)
    dash = index_of(t, "-")
    if dash >= 0:
        t = substr(t, 0, dash)
    return t

fn prerelease(s: str) -> str:
    t = s
    plus = index_of(t, "+")
    if plus >= 0:
        t = substr(t, 0, plus)
    dash = index_of(t, "-")
    if dash >= 0:
        return substr(t, dash + 1, len(t) - dash - 1)
    return ""

fn seg(s: str, want: i32) -> i32:
    t = core_part(s)
    cur = 0
    start = 0
    for i in 0..len(t):
        if char_at(t, i) == ".":
            if cur == want:
                return parse_int(substr(t, start, i - start))
            cur += 1
            start = i + 1
    if cur == want:
        return parse_int(substr(t, start, len(t) - start))
    return -1

fn valid(s: str) -> bool:
    t = switch_sep(s)
    return t

fn switch_sep(s: str) -> bool:
    c = core_part(s)
    if len(c) == 0:
        return false
    parts = 1
    start = 0
    for i in 0..len(c):
        if char_at(c, i) == ".":
            if !all_digits(substr(c, start, i - start)):
                return false
            parts += 1
            start = i + 1
    if !all_digits(substr(c, start, len(c) - start)):
        return false
    return parts == 3

fn major(s: str) -> i32:
    return seg(s, 0)

fn minor(s: str) -> i32:
    return seg(s, 1)

fn patch(s: str) -> i32:
    return seg(s, 2)

fn compare(a: str, b: str) -> i32:
    if !valid(a) || !valid(b):
        return 0
    for i in 0..3:
        x = seg(a, i)
        y = seg(b, i)
        if x < y:
            return -1
        if x > y:
            return 1
    pa = prerelease(a)
    pb = prerelease(b)
    if pa == pb:
        return 0
    if pa == "":
        return 1
    if pb == "":
        return -1
    if pa < pb:
        return -1
    return 1

fn bump_major(s: str) -> str:
    return str(major(s) + 1) + ".0.0"

fn bump_minor(s: str) -> str:
    return str(major(s)) + "." + str(minor(s) + 1) + ".0"

fn bump_patch(s: str) -> str:
    return str(major(s)) + "." + str(minor(s)) + "." + str(patch(s) + 1)

// pytrie - prefix checks and longest-prefix helpers for string keys
// Ported subset of Python's pytrie library.

fn is_prefix(prefix: str, s: str) -> bool:
    return starts_with(s, prefix)

fn split_prefix(s: str, prefix: str) -> str:
    if !starts_with(s, prefix):
        return ""
    return substr(s, len(prefix), len(s) - len(prefix))

fn longest_common_prefix(a: str, b: str) -> str:
    n = len(a)
    if len(b) < n:
        n = len(b)
    count = 0
    for i in 0..n:
        if char_at(a, i) != char_at(b, i):
            break
        count += 1
    return substr(a, 0, count)

fn has_key(keys: str, sep: str, key: str) -> bool:
    if sep == "":
        return keys == key
    rest = keys
    while rest != "":
        at = index_of(rest, sep)
        item = rest
        if at >= 0:
            item = substr(rest, 0, at)
            rest = substr(rest, at + len(sep), len(rest) - at - len(sep))
        else:
            rest = ""
        if item == key:
            return true
    return false

fn prefix_matches(keys: str, sep: str, prefix: str) -> i32:
    if sep == "":
        if starts_with(keys, prefix):
            return 1
        return 0
    count = 0
    rest = keys
    while rest != "":
        at = index_of(rest, sep)
        item = rest
        if at >= 0:
            item = substr(rest, 0, at)
            rest = substr(rest, at + len(sep), len(rest) - at - len(sep))
        else:
            rest = ""
        if starts_with(item, prefix):
            count += 1
    return count

fn common_prefix_all(keys: str, sep: str) -> str:
    if sep == "":
        return keys
    rest = keys
    best = ""
    first = true
    while rest != "":
        at = index_of(rest, sep)
        item = rest
        if at >= 0:
            item = substr(rest, 0, at)
            rest = substr(rest, at + len(sep), len(rest) - at - len(sep))
        else:
            rest = ""
        if first:
            best = item
            first = false
        else:
            best = longest_common_prefix(best, item)
    return best

fn prefix_depth(keys: str, sep: str, key: str) -> i32:
    best = 0
    rest = keys
    if sep == "":
        if starts_with(key, keys) && len(keys) > 0:
            return len(keys)
        return 0
    while rest != "":
        at = index_of(rest, sep)
        item = rest
        if at >= 0:
            item = substr(rest, 0, at)
            rest = substr(rest, at + len(sep), len(rest) - at - len(sep))
        else:
            rest = ""
        if len(item) > best && starts_with(key, item):
            best = len(item)
    return best

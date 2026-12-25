// glob - pattern matching over comma-separated file name lists (offline)
// Ported subset of Python's glob module.

use fnmatch

fn has_magic(pattern: str) -> bool:
    return fnmatch.has_wildcard(pattern)

// filter_names keeps the names that fit the pattern, in input order.
fn filter_names(names: str, pattern: str) -> str:
    return fnmatch.filter_match(names, pattern)

fn first_match(names: str, pattern: str) -> str:
    got = fnmatch.filter_match(names, pattern)
    if got == "":
        return ""
    comma = index_of(got, ",")
    if comma < 0:
        return got
    return substr(got, 0, comma)

fn count_matches(names: str, pattern: str) -> i32:
    got = fnmatch.filter_match(names, pattern)
    if got == "":
        return 0
    count = 1
    for i in 0..len(got):
        if char_at(got, i) == ",":
            count += 1
    return count

// match_path matches a whole path text; "*" can cross "/" here.
fn match_path(path: str, pattern: str) -> bool:
    return fnmatch.match(path, pattern)

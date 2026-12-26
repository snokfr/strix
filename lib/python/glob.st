// glob - pattern matching over file names and folders
// Ported subset of Python's glob module. Offline calls work on
// comma-separated name lists; folder calls use read_dir and fnmatch.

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

fn _filter_lines(names: str, pattern: str) -> str:
    out = ""
    s = names + "\n"
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == "\n":
            line = substr(s, start, i - start)
            if len(line) > 0 && fnmatch.match(line, pattern):
                if out != "":
                    out = out + "\n"
                out = out + line
            start = i + 1
    return out

// match_folder lists the files in folder that fit pattern, sorted, one per
// line (read_dir order). A missing folder gives "".
fn match_folder(folder: str, pattern: str) -> str:
    return _filter_lines(read_dir(folder), pattern)

fn count_folder(folder: str, pattern: str) -> i32:
    got = match_folder(folder, pattern)
    if got == "":
        return 0
    count = 1
    for i in 0..len(got):
        if char_at(got, i) == "\n":
            count += 1
    return count

fn first_folder(folder: str, pattern: str) -> str:
    got = match_folder(folder, pattern)
    if got == "":
        return ""
    nl = index_of(got, "\n")
    if nl < 0:
        return got
    return substr(got, 0, nl)

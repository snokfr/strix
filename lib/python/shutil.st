// shutil - file name and size text helpers (offline)
// Ported subset of Python's shutil module.

use pathlib

// copy_name turns "report.txt" into "report (copy).txt".
fn copy_name(path: str) -> str:
    base = pathlib.basename(path)
    if base == "":
        return ""
    return pathlib.stem(base) + " (copy)" + pathlib.extension(base)

// duplicate_name makes "report (2).txt" for n = 2.
fn duplicate_name(path: str, n: i32) -> str:
    base = pathlib.basename(path)
    if base == "":
        return ""
    return pathlib.stem(base) + " (" + str(n) + ")" + pathlib.extension(base)

// exists_in checks whether a comma-separated name list has this exact name.
fn exists_in(list_csv: str, name: str) -> bool:
    s = list_csv + ","
    start = 0
    for i in 0..len(s):
        if char_at(s, i) == ",":
            if trim(substr(s, start, i - start)) == name:
                return true
            start = i + 1
    return false

// disk_usage_text writes a byte count in B, KB, MB, or GB.
fn disk_usage_text(size: i64) -> str:
    if size < 0:
        return ""
    if size < 1024:
        return "{size} B"
    kb = size / 1024
    if kb < 1024:
        return "{kb} KB"
    mb = kb / 1024
    if mb < 1024:
        return "{mb} MB"
    gb = mb / 1024
    return "{gb} GB"

fn is_empty_list(list_csv: str) -> bool:
    return trim(list_csv) == ""

// shutil - file copying, moving, and name helpers
// Ported subset of Python's shutil module: path naming helpers plus real
// file copy, move, touch, and size calls through the v8 built-ins.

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

// copy_file copies a text file to a new path. It gives false when src is
// missing, is a folder, or dst cannot be written.
fn copy_file(src: str, dst: str) -> bool:
    if file_size(src) < 0:
        return false
    return write_file(dst, read_file(src))

// copy_if_exists copies only when src is a file; a missing src is skipped.
fn copy_if_exists(src: str, dst: str) -> bool:
    if !file_exists(src):
        return true
    return copy_file(src, dst)

// move_file copies then removes src. Moving a file to the same path is true.
fn move_file(src: str, dst: str) -> bool:
    if src == dst:
        return file_exists(src)
    if !copy_file(src, dst):
        return false
    return remove_file(src)

// touch_file creates an empty file when it is missing. Existing files are
// left unchanged and give true; a folder gives false.
fn touch_file(path: str) -> bool:
    if file_exists(path):
        return file_size(path) >= 0
    return write_file(path, "")

fn file_bytes(path: str) -> i64:
    return file_size(path)

fn is_file(path: str) -> bool:
    return file_size(path) >= 0

fn read_or_default(path: str, fallback: str) -> str:
    if !file_exists(path) || file_size(path) < 0:
        return fallback
    return read_file(path)

fn line_count(path: str) -> i32:
    if file_size(path) < 0:
        return -1
    text = read_file(path)
    if len(text) == 0:
        return 0
    count = 1
    for i in 0..len(text):
        if char_at(text, i) == "\n":
            count += 1
    if char_at(text, len(text) - 1) == "\n":
        count -= 1
    return count

fn write_text(path: str, text: str) -> bool:
    return write_file(path, text)

fn append_text(path: str, text: str) -> bool:
    return append_file(path, text)

fn copy_into_folder(src: str, folder: str) -> bool:
    base = pathlib.basename(src)
    if base == "":
        return false
    return copy_file(src, path_join(folder, base))

fn backup_file(path: str, suffix: str) -> bool:
    if trim(suffix) == "":
        suffix = ".bak"
    return copy_file(path, path + suffix)

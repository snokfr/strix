// pyrsistent - persistent vector helpers on comma-separated text
// Ported subset of Python's pyrsistent library.

fn list_len(data: str) -> i32:
    if data == "":
        return 0
    count = 1
    for i in 0..len(data):
        if char_at(data, i) == ",":
            count += 1
    return count

fn list_get(data: str, index: i32) -> str:
    if index < 0:
        return ""
    pos = 0
    rest = data
    while rest != "":
        at = index_of(rest, ",")
        piece = rest
        if at >= 0:
            piece = substr(rest, 0, at)
            rest = substr(rest, at + 1, len(rest) - at - 1)
        else:
            rest = ""
        if pos == index:
            return piece
        pos += 1
    return ""

fn list_append(data: str, item: str) -> str:
    if data == "":
        return item
    return data + "," + item

fn list_set(data: str, index: i32, item: str) -> str:
    if index < 0 || index >= list_len(data):
        return data
    out = ""
    pos = 0
    rest = data
    while rest != "":
        at = index_of(rest, ",")
        piece = rest
        if at >= 0:
            piece = substr(rest, 0, at)
            rest = substr(rest, at + 1, len(rest) - at - 1)
        else:
            rest = ""
        if out != "":
            out += ","
        if pos == index:
            out += item
        else:
            out += piece
        pos += 1
    return out

fn list_without(data: str, index: i32) -> str:
    if index < 0 || index >= list_len(data):
        return data
    out = ""
    pos = 0
    rest = data
    while rest != "":
        at = index_of(rest, ",")
        piece = rest
        if at >= 0:
            piece = substr(rest, 0, at)
            rest = substr(rest, at + 1, len(rest) - at - 1)
        else:
            rest = ""
        if pos != index:
            if out != "":
                out += ","
            out += piece
        pos += 1
    return out

fn list_reverse(data: str) -> str:
    out = ""
    rest = data
    while rest != "":
        at = index_of(rest, ",")
        piece = rest
        if at >= 0:
            piece = substr(rest, 0, at)
            rest = substr(rest, at + 1, len(rest) - at - 1)
        else:
            rest = ""
        if out == "":
            out = piece
        else:
            out = piece + "," + out
    return out

fn pvector_hash(data: str) -> i64:
    h = i64(17)
    mod = i64(2147483647)
    for i in 0..len(data):
        h = (h * i64(31) + i64(ord(char_at(data, i)))) % mod
    return h

// list_slice returns `count` comma-separated items starting at `start`.
fn list_slice(data: str, start: i32, count: i32) -> str:
    n = list_len(data)
    if n == 0 || count <= 0 || start >= n:
        return ""
    s = start
    if s < 0:
        s = 0
    out = ""
    i = s
    end = s + count
    while i < end && i < n:
        if out != "":
            out += ","
        out += list_get(data, i)
        i += 1
    return out

// list_insert adds an item at an index clamped to 0..len.
fn list_insert(data: str, index: i32, item: str) -> str:
    n = list_len(data)
    idx = index
    if idx < 0:
        idx = 0
    if idx > n:
        idx = n
    out = ""
    for i in 0..n + 1:
        if i == idx:
            if out != "":
                out += ","
            out += item
        if i < n:
            if out != "":
                out += ","
            out += list_get(data, i)
    return out

// list_contains is true when an item appears in the comma list.
fn list_contains(data: str, item: str) -> bool:
    for i in 0..list_len(data):
        if list_get(data, i) == item:
            return true
    return false

// list_index_of gives the first position of an item, or -1.
fn list_index_of(data: str, item: str) -> i32:
    for i in 0..list_len(data):
        if list_get(data, i) == item:
            return i
    return -1

// list_count_item counts occurrences of an item in the comma list.
fn list_count_item(data: str, item: str) -> i32:
    count = 0
    for i in 0..list_len(data):
        if list_get(data, i) == item:
            count += 1
    return count

// list_upper_all uppercases every item in the comma list.
fn list_upper_all(data: str) -> str:
    if data == "":
        return ""
    out = ""
    for i in 0..list_len(data):
        if i > 0:
            out += ","
        out += upper(list_get(data, i))
    return out

// list_dedupe removes repeated items, keeping the first occurrence order.
fn list_dedupe(data: str) -> str:
    if data == "":
        return ""
    out = ""
    seen = ""
    for i in 0..list_len(data):
        item = list_get(data, i)
        key = "," + item + ","
        if index_of(seen, key) < 0:
            if out != "":
                out += ","
            out += item
            seen += key
    return out

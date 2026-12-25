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

// ordered_set - ordered sets stored as comma-separated items
// Ported subset of Python's ordered-set library.

fn has_item(data: str, item: str) -> bool:
    rest = data
    if rest == "":
        return false
    while rest != "":
        at = index_of(rest, ",")
        piece = rest
        if at >= 0:
            piece = substr(rest, 0, at)
            rest = substr(rest, at + 1, len(rest) - at - 1)
        else:
            rest = ""
        if piece == item:
            return true
    return false

fn add_item(data: str, item: str) -> str:
    if has_item(data, item):
        return data
    if data == "":
        return item
    return data + "," + item

fn remove_item(data: str, item: str) -> str:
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
        if piece == item:
            continue
        if out != "":
            out += ","
        out += piece
    return out

fn size(data: str) -> i32:
    if data == "":
        return 0
    count = 1
    for i in 0..len(data):
        if char_at(data, i) == ",":
            count += 1
    return count

fn index_of_item(data: str, item: str) -> i32:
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
        if piece == item:
            return pos
        pos += 1
    return -1

fn at_index(data: str, index: i32) -> str:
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

fn union(a: str, b: str) -> str:
    out = a
    rest = b
    while rest != "":
        at = index_of(rest, ",")
        piece = rest
        if at >= 0:
            piece = substr(rest, 0, at)
            rest = substr(rest, at + 1, len(rest) - at - 1)
        else:
            rest = ""
        out = add_item(out, piece)
    return out

fn intersection(a: str, b: str) -> str:
    out = ""
    rest = a
    while rest != "":
        at = index_of(rest, ",")
        piece = rest
        if at >= 0:
            piece = substr(rest, 0, at)
            rest = substr(rest, at + 1, len(rest) - at - 1)
        else:
            rest = ""
        if has_item(b, piece):
            out = add_item(out, piece)
    return out

fn difference(a: str, b: str) -> str:
    out = ""
    rest = a
    while rest != "":
        at = index_of(rest, ",")
        piece = rest
        if at >= 0:
            piece = substr(rest, 0, at)
            rest = substr(rest, at + 1, len(rest) - at - 1)
        else:
            rest = ""
        if !has_item(b, piece):
            out = add_item(out, piece)
    return out

fn symmetric_difference(a: str, b: str) -> str:
    out = ""
    rest = a
    while rest != "":
        at = index_of(rest, ",")
        piece = rest
        if at >= 0:
            piece = substr(rest, 0, at)
            rest = substr(rest, at + 1, len(rest) - at - 1)
        else:
            rest = ""
        if !has_item(b, piece):
            out = add_item(out, piece)
    rest = b
    while rest != "":
        at = index_of(rest, ",")
        piece = rest
        if at >= 0:
            piece = substr(rest, 0, at)
            rest = substr(rest, at + 1, len(rest) - at - 1)
        else:
            rest = ""
        if !has_item(a, piece):
            out = add_item(out, piece)
    return out

fn is_subset(a: str, b: str) -> bool:
    rest = a
    while rest != "":
        at = index_of(rest, ",")
        piece = rest
        if at >= 0:
            piece = substr(rest, 0, at)
            rest = substr(rest, at + 1, len(rest) - at - 1)
        else:
            rest = ""
        if !has_item(b, piece):
            return false
    return true

fn is_superset(a: str, b: str) -> bool:
    return is_subset(b, a)

fn disjoint(a: str, b: str) -> bool:
    rest = a
    while rest != "":
        at = index_of(rest, ",")
        piece = rest
        if at >= 0:
            piece = substr(rest, 0, at)
            rest = substr(rest, at + 1, len(rest) - at - 1)
        else:
            rest = ""
        if has_item(b, piece):
            return false
    return true

fn equals(a: str, b: str) -> bool:
    if size(a) != size(b):
        return false
    rest = a
    while rest != "":
        at = index_of(rest, ",")
        piece = rest
        if at >= 0:
            piece = substr(rest, 0, at)
            rest = substr(rest, at + 1, len(rest) - at - 1)
        else:
            rest = ""
        if !has_item(b, piece):
            return false
    return true

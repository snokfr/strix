// multidict - multi-value string maps stored as "key=value,key=value"
// Ported subset of Python's multidict library.

fn has_key(data: str, key: str) -> bool:
    rest = trim(data)
    while rest != "":
        comma = index_of(rest, ",")
        entry = rest
        if comma >= 0:
            entry = substr(rest, 0, comma)
            rest = substr(rest, comma + 1, len(rest) - comma - 1)
        else:
            rest = ""
        eq = index_of(entry, "=")
        if eq >= 0 && substr(entry, 0, eq) == key:
            return true
    return false

fn all_values(data: str, key: str) -> str:
    out = ""
    rest = trim(data)
    while rest != "":
        comma = index_of(rest, ",")
        entry = rest
        if comma >= 0:
            entry = substr(rest, 0, comma)
            rest = substr(rest, comma + 1, len(rest) - comma - 1)
        else:
            rest = ""
        eq = index_of(entry, "=")
        if eq < 0:
            continue
        if substr(entry, 0, eq) == key:
            if out != "":
                out += ","
            out += substr(entry, eq + 1, len(entry) - eq - 1)
    return out

fn count_values(data: str, key: str) -> i32:
    count = 0
    rest = trim(data)
    while rest != "":
        comma = index_of(rest, ",")
        entry = rest
        if comma >= 0:
            entry = substr(rest, 0, comma)
            rest = substr(rest, comma + 1, len(rest) - comma - 1)
        else:
            rest = ""
        eq = index_of(entry, "=")
        if eq >= 0 && substr(entry, 0, eq) == key:
            count += 1
    return count

fn add_pair(data: str, key: str, value: str) -> str:
    entry = key + "=" + value
    if trim(data) == "":
        return entry
    return trim(data) + "," + entry

fn remove_key(data: str, key: str) -> str:
    out = ""
    rest = trim(data)
    while rest != "":
        comma = index_of(rest, ",")
        entry = rest
        if comma >= 0:
            entry = substr(rest, 0, comma)
            rest = substr(rest, comma + 1, len(rest) - comma - 1)
        else:
            rest = ""
        eq = index_of(entry, "=")
        if eq < 0:
            continue
        if substr(entry, 0, eq) == key:
            continue
        if out != "":
            out += ","
        out += entry
    return out

fn keys(data: str) -> str:
    out = ""
    rest = trim(data)
    while rest != "":
        comma = index_of(rest, ",")
        entry = rest
        if comma >= 0:
            entry = substr(rest, 0, comma)
            rest = substr(rest, comma + 1, len(rest) - comma - 1)
        else:
            rest = ""
        eq = index_of(entry, "=")
        if eq < 0:
            continue
        k = substr(entry, 0, eq)
        found = false
        probe = out
        while probe != "":
            c2 = index_of(probe, ",")
            piece = probe
            if c2 >= 0:
                piece = substr(probe, 0, c2)
                probe = substr(probe, c2 + 1, len(probe) - c2 - 1)
            else:
                probe = ""
            if piece == k:
                found = true
        if !found:
            if out != "":
                out += ","
            out += k
    return out

fn key_count(data: str) -> i32:
    ks = keys(data)
    if ks == "":
        return 0
    count = 1
    for i in 0..len(ks):
        if char_at(ks, i) == ",":
            count += 1
    return count

fn first_value(data: str, key: str) -> str:
    rest = trim(data)
    while rest != "":
        comma = index_of(rest, ",")
        entry = rest
        if comma >= 0:
            entry = substr(rest, 0, comma)
            rest = substr(rest, comma + 1, len(rest) - comma - 1)
        else:
            rest = ""
        eq = index_of(entry, "=")
        if eq >= 0 && substr(entry, 0, eq) == key:
            return substr(entry, eq + 1, len(entry) - eq - 1)
    return ""

fn last_value(data: str, key: str) -> str:
    out = ""
    rest = trim(data)
    while rest != "":
        comma = index_of(rest, ",")
        entry = rest
        if comma >= 0:
            entry = substr(rest, 0, comma)
            rest = substr(rest, comma + 1, len(rest) - comma - 1)
        else:
            rest = ""
        eq = index_of(entry, "=")
        if eq >= 0 && substr(entry, 0, eq) == key:
            out = substr(entry, eq + 1, len(entry) - eq - 1)
    return out

fn value_at(data: str, key: str, index: i32) -> str:
    if index < 0:
        return ""
    seen = 0
    rest = trim(data)
    while rest != "":
        comma = index_of(rest, ",")
        entry = rest
        if comma >= 0:
            entry = substr(rest, 0, comma)
            rest = substr(rest, comma + 1, len(rest) - comma - 1)
        else:
            rest = ""
        eq = index_of(entry, "=")
        if eq >= 0 && substr(entry, 0, eq) == key:
            if seen == index:
                return substr(entry, eq + 1, len(entry) - eq - 1)
            seen += 1
    return ""

fn has_value(data: str, key: str, value: str) -> bool:
    rest = trim(data)
    while rest != "":
        comma = index_of(rest, ",")
        entry = rest
        if comma >= 0:
            entry = substr(rest, 0, comma)
            rest = substr(rest, comma + 1, len(rest) - comma - 1)
        else:
            rest = ""
        eq = index_of(entry, "=")
        if eq >= 0 && substr(entry, 0, eq) == key && substr(entry, eq + 1, len(entry) - eq - 1) == value:
            return true
    return false

fn count_pairs(data: str) -> i32:
    total = 0
    rest = trim(data)
    while rest != "":
        comma = index_of(rest, ",")
        entry = rest
        if comma >= 0:
            entry = substr(rest, 0, comma)
            rest = substr(rest, comma + 1, len(rest) - comma - 1)
        else:
            rest = ""
        if index_of(entry, "=") >= 0:
            total += 1
    return total

fn set_value(data: str, key: str, value: str) -> str:
    if key == "":
        return data
    out = ""
    replaced = false
    rest = trim(data)
    while rest != "":
        comma = index_of(rest, ",")
        entry = rest
        if comma >= 0:
            entry = substr(rest, 0, comma)
            rest = substr(rest, comma + 1, len(rest) - comma - 1)
        else:
            rest = ""
        eq = index_of(entry, "=")
        if eq < 0:
            continue
        k = substr(entry, 0, eq)
        v = substr(entry, eq + 1, len(entry) - eq - 1)
        if k == key:
            if replaced:
                continue
            v = value
            replaced = true
        if out != "":
            out += ","
        out += k + "=" + v
    if !replaced:
        if out != "":
            out += ","
        out += key + "=" + value
    return out

fn rename_key(data: str, old_key: str, new_key: str) -> str:
    if old_key == "" || new_key == "" || old_key == new_key:
        return data
    out = ""
    rest = trim(data)
    while rest != "":
        comma = index_of(rest, ",")
        entry = rest
        if comma >= 0:
            entry = substr(rest, 0, comma)
            rest = substr(rest, comma + 1, len(rest) - comma - 1)
        else:
            rest = ""
        eq = index_of(entry, "=")
        if eq < 0:
            continue
        k = substr(entry, 0, eq)
        v = substr(entry, eq + 1, len(entry) - eq - 1)
        if k == old_key:
            k = new_key
        if out != "":
            out += ","
        out += k + "=" + v
    return out

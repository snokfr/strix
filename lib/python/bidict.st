// bidict - two-way string maps stored as "key=value,key=value"
// Ported subset of Python's bidict library.

fn get(data: str, key: str) -> str:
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
        if k == key:
            return substr(entry, eq + 1, len(entry) - eq - 1)
    return ""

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
        if eq < 0:
            continue
        if substr(entry, 0, eq) == key:
            return true
    return false

fn has_value(data: str, value: str) -> bool:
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
        if substr(entry, eq + 1, len(entry) - eq - 1) == value:
            return true
    return false

fn inverse(data: str) -> str:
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
        if out != "":
            out += ","
        out += v + "=" + k
    return out

fn size(data: str) -> i32:
    count = 0
    rest = trim(data)
    while rest != "":
        comma = index_of(rest, ",")
        entry = rest
        if comma >= 0:
            rest = substr(rest, comma + 1, len(rest) - comma - 1)
        else:
            rest = ""
        if index_of(entry, "=") >= 0:
            count += 1
    return count

fn keys(data: str) -> str:
    out = ""
    rest = trim(data)
    while rest != "":
        comma = index_of(rest, ",")
        entry = rest
        if comma >= 0:
            rest = substr(rest, comma + 1, len(rest) - comma - 1)
        else:
            rest = ""
        eq = index_of(entry, "=")
        if eq < 0:
            continue
        if out != "":
            out += ","
        out += substr(entry, 0, eq)
    return out

fn values(data: str) -> str:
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
        if out != "":
            out += ","
        out += substr(entry, eq + 1, len(entry) - eq - 1)
    return out

fn put(data: str, key: str, value: str) -> str:
    out = ""
    found = false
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
        if k == key:
            entry = key + "=" + value
            found = true
        if out != "":
            out += ","
        out += entry
    if !found:
        if out != "":
            out += ","
        out += key + "=" + value
    return out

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

fn remove_value(data: str, value: str) -> str:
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
        if substr(entry, eq + 1, len(entry) - eq - 1) == value:
            continue
        if out != "":
            out += ","
        out += entry
    return out

fn lookup_key(data: str, value: str) -> str:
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
        if substr(entry, eq + 1, len(entry) - eq - 1) == value:
            return substr(entry, 0, eq)
    return ""

fn rename_key(data: str, old_key: str, new_key: str) -> str:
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

fn contains_pair(data: str, key: str, value: str) -> bool:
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
        if substr(entry, 0, eq) == key && substr(entry, eq + 1, len(entry) - eq - 1) == value:
            return true
    return false

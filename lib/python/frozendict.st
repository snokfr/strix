// frozendict - immutable string maps stored as "key=value,key=value"
// Ported subset of Python's frozendict library.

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
        if eq >= 0 && substr(entry, 0, eq) == key:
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
        if eq >= 0 && substr(entry, 0, eq) == key:
            return true
    return false

fn has_pair(data: str, key: str, value: str) -> bool:
    return get(data, key) == value && has_key(data, key)

fn put_new(data: str, key: str, value: str) -> str:
    if has_key(data, key):
        return trim(data)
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
        if eq >= 0 && substr(entry, 0, eq) == key:
            continue
        if out != "":
            out += ","
        out += entry
    return out

fn merge(a: str, b: str) -> str:
    result = trim(a)
    rest = trim(b)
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
        result = remove_key(result, k)
        result = put_new(result, k, v)
    return result

fn hash_code(data: str) -> i64:
    h = i64(7)
    mod = i64(2147483647)
    for i in 0..len(data):
        h = (h * i64(31) + i64(ord(char_at(data, i)))) % mod
    return h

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
            entry = substr(rest, 0, comma)
            rest = substr(rest, comma + 1, len(rest) - comma - 1)
        else:
            rest = ""
        eq = index_of(entry, "=")
        if eq > 0:
            if out != "":
                out = out + ","
            out = out + substr(entry, 0, eq)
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
        if eq >= 0:
            if out != "":
                out = out + ","
            out = out + substr(entry, eq + 1, len(entry) - eq - 1)
    return out

fn set_key(data: str, key: str, value: str) -> str:
    return put_new(remove_key(data, key), key, value)

fn rename_key(data: str, old_key: str, new_key: str) -> str:
    if old_key == new_key || !has_key(data, old_key):
        return trim(data)
    value = get(data, old_key)
    return put_new(remove_key(data, old_key), new_key, value)

fn equals(a: str, b: str) -> bool:
    if size(a) != size(b):
        return false
    rest = trim(a)
    while rest != "":
        comma = index_of(rest, ",")
        entry = rest
        if comma >= 0:
            entry = substr(rest, 0, comma)
            rest = substr(rest, comma + 1, len(rest) - comma - 1)
        else:
            rest = ""
        eq = index_of(entry, "=")
        if eq > 0:
            k = substr(entry, 0, eq)
            v = substr(entry, eq + 1, len(entry) - eq - 1)
            if !has_pair(b, k, v):
                return false
    return true

fn is_subset(a: str, b: str) -> bool:
    rest = trim(a)
    while rest != "":
        comma = index_of(rest, ",")
        entry = rest
        if comma >= 0:
            entry = substr(rest, 0, comma)
            rest = substr(rest, comma + 1, len(rest) - comma - 1)
        else:
            rest = ""
        eq = index_of(entry, "=")
        if eq > 0:
            k = substr(entry, 0, eq)
            v = substr(entry, eq + 1, len(entry) - eq - 1)
            if !has_pair(b, k, v):
                return false
    return true

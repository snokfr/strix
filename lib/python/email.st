// email - email address text helpers
// Ported subset of Python's email package.

fn at_index(s: str) -> i32:
    found = -1
    for i in 0..len(s):
        if char_at(s, i) == "@":
            if found >= 0:
                return -2
            found = i
    return found

fn has_space(s: str) -> bool:
    for i in 0..len(s):
        c = char_at(s, i)
        if c == " " || c == "\t" || c == "\n" || c == "\r":
            return true
    return false

// local_of gives the part before "@".
fn local_of(address: str) -> str:
    i = at_index(address)
    if i <= 0:
        return ""
    return substr(address, 0, i)

// domain_of gives the part after "@".
fn domain_of(address: str) -> str:
    i = at_index(address)
    if i <= 0 || i >= len(address) - 1:
        return ""
    return substr(address, i + 1, len(address) - i - 1)

fn is_valid(address: str) -> bool:
    if len(address) < 5 || len(address) > 254 || has_space(address):
        return false
    i = at_index(address)
    if i <= 0 || i >= len(address) - 3:
        return false
    local = substr(address, 0, i)
    domain = substr(address, i + 1, len(address) - i - 1)
    if starts_with(local, ".") || ends_with(local, ".") || contains(local, ".."):
        return false
    if index_of(domain, ".") < 0:
        return false
    if starts_with(domain, ".") || ends_with(domain, ".") || contains(domain, ".."):
        return false
    if starts_with(domain, "-") || ends_with(domain, "-"):
        return false
    return true

fn normalize(address: str) -> str:
    return lower(trim(address))

// mailbox formats a display name and an address like `Ada <ada@example.com>`.
fn mailbox(name: str, address: str) -> str:
    if name == "":
        return address
    return name + " <" + address + ">"

// email_validator - detailed email address validation text helpers
// Ported subset of Python's email_validator package.

// validate gives "" for a valid address, or a short reason why it is not.
fn validate(address: str) -> str:
    if address == "":
        return "address is empty"
    for i in 0..len(address):
        c = char_at(address, i)
        if c == " " || c == "\t" || c == "\n" || c == "\r":
            return "spaces are not allowed"
    at = index_of(address, "@")
    if at < 0:
        return "missing @"
    if at == 0:
        return "missing local part"
    if at == len(address) - 1:
        return "missing domain"
    rest = substr(address, at + 1, len(address) - at - 1)
    if index_of(rest, "@") >= 0:
        return "more than one @"
    local = substr(address, 0, at)
    if starts_with(local, ".") || ends_with(local, ".") || contains(local, ".."):
        return "bad local part"
    if index_of(rest, ".") < 0:
        return "domain needs a dot"
    if starts_with(rest, ".") || ends_with(rest, ".") || contains(rest, ".."):
        return "bad domain"
    if starts_with(rest, "-") || ends_with(rest, "-"):
        return "bad domain"
    return ""

fn is_valid(address: str) -> bool:
    return validate(address) == ""

// split_at gives "local|domain", or "" when there is no single @.
fn split_at(address: str) -> str:
    at = index_of(address, "@")
    if at <= 0 || at >= len(address) - 1:
        return ""
    rest = substr(address, at + 1, len(address) - at - 1)
    if index_of(rest, "@") >= 0:
        return ""
    return substr(address, 0, at) + "|" + rest

fn normalize_valid(address: str) -> str:
    clean = trim(address)
    if !is_valid(clean):
        return ""
    return lower(clean)

fn is_disposable(domain: str) -> bool:
    d = lower(trim(domain))
    if d == "mailinator.com" || d == "tempmail.com":
        return true
    if d == "10minutemail.com" || d == "guerrillamail.com":
        return true
    return d == "yopmail.com"

fn is_role(address: str) -> bool:
    at = index_of(address, "@")
    if at <= 0:
        return false
    local = lower(substr(address, 0, at))
    if local == "admin" || local == "info" || local == "support":
        return true
    if local == "sales" || local == "noreply" || local == "postmaster":
        return true
    return local == "webmaster"

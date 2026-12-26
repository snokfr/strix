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

fn local_part(address: str) -> str:
    at = index_of(address, "@")
    if at <= 0:
        return ""
    return substr(address, 0, at)

fn domain_part(address: str) -> str:
    at = index_of(address, "@")
    if at < 0 || at >= len(address) - 1:
        return ""
    return substr(address, at + 1, len(address) - at - 1)

fn top_level_domain(domain: str) -> str:
    d = lower(trim(domain))
    dot = len(d) - 1 - index_of(reverse(d), ".")
    if dot <= 0 || dot >= len(d) - 1:
        return ""
    return substr(d, dot + 1, len(d) - dot - 1)

fn is_free_email(domain: str) -> bool:
    d = lower(trim(domain))
    if d == "gmail.com" || d == "yahoo.com" || d == "hotmail.com":
        return true
    if d == "outlook.com" || d == "icloud.com" || d == "proton.me":
        return true
    return false

fn has_plus_tag(address: str) -> bool:
    local = local_part(address)
    return index_of(local, "+") > 0

fn mask_email(address: str) -> str:
    if !is_valid(address):
        return ""
    local = local_part(address)
    dom = domain_part(address)
    return char_at(local, 0) + "***@" + dom

fn domain_label_count(domain: str) -> i32:
    d = trim(domain)
    if d == "":
        return 0
    count = 1
    for i in 0..len(d):
        if char_at(d, i) == ".":
            count += 1
    return count

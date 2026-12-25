// phonenumbers - phone number text helpers (simple, offline)
// Ported subset of Python's phonenumbers package.

fn digits_only(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        o = ord(c)
        if o >= 48 && o <= 57:
            out = out + c
    return out

fn us_digits(s: str) -> str:
    d = digits_only(s)
    if len(d) == 11 && starts_with(d, "1"):
        return substr(d, 1, 10)
    return d

// is_valid_us checks a 10-digit US number (optional leading 1).
fn is_valid_us(s: str) -> bool:
    d = us_digits(s)
    if len(d) != 10:
        return false
    area = ord(char_at(d, 0)) - 48
    if area < 2 || area > 9:
        return false
    office = ord(char_at(d, 3)) - 48
    if office < 2 || office > 9:
        return false
    return true

// format_national turns "4155552671" into "(415) 555-2671".
fn format_national(s: str) -> str:
    if !is_valid_us(s):
        return ""
    d = us_digits(s)
    return "(" + substr(d, 0, 3) + ") " + substr(d, 3, 3) + "-" + substr(d, 6, 4)

// format_international turns "4155552671" into "+1 415 555 2671".
fn format_international(s: str) -> str:
    if !is_valid_us(s):
        return ""
    d = us_digits(s)
    return "+1 " + substr(d, 0, 3) + " " + substr(d, 3, 3) + " " + substr(d, 6, 4)

fn is_uk_mobile(s: str) -> bool:
    d = digits_only(s)
    if len(d) == 12 && starts_with(d, "447"):
        return true
    return len(d) == 11 && starts_with(d, "07")

// country_code reads the dialing code from text like "+44 20 7946 0958".
fn country_code(s: str) -> str:
    t = trim(s)
    if starts_with(t, "+1"):
        return "1"
    if starts_with(t, "+44"):
        return "44"
    if starts_with(t, "+91"):
        return "91"
    if starts_with(t, "+33"):
        return "33"
    if starts_with(t, "+49"):
        return "49"
    if starts_with(t, "+81"):
        return "81"
    return ""

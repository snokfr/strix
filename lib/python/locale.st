// locale - number grouping and decimal separators for common locales
// Ported subset of Python's locale library.

fn decimal_separator(loc: str) -> str:
    l = lower(trim(loc))
    if l == "de" || l == "fr" || l == "es" || l == "it" || l == "nl" || l == "pt":
        return ","
    if l == "ru" || l == "pl" || l == "sv" || l == "no" || l == "da" || l == "fi" || l == "tr":
        return ","
    if l == "id" || l == "vi" || l == "ro" || l == "hu" || l == "cs" || l == "sk":
        return ","
    return "."

fn thousands_separator(loc: str) -> str:
    if decimal_separator(loc) == ",":
        return "."
    return ","

fn group_with(n: i64, sep: str) -> str:
    neg = false
    v = n
    if v < 0:
        neg = true
        v = -v
    digits = str(v)
    out = ""
    count = 0
    i = len(digits) - 1
    while i >= 0:
        if count > 0 && count % 3 == 0:
            out = sep + out
        out = char_at(digits, i) + out
        count += 1
        i -= 1
    if neg:
        return "-" + out
    return out

fn format_localized(n: i64, loc: str) -> str:
    return group_with(n, thousands_separator(loc))

fn localized_decimal(integer: i64, fraction: i32, loc: str) -> str:
    f = fraction
    if f < 0:
        f = -f
    f = f % 100
    ft = str(f)
    if f < 10:
        ft = "0" + ft
    return group_with(integer, thousands_separator(loc)) + decimal_separator(loc) + ft

fn format_currency_localized(amount: i64, sym: str, loc: str) -> str:
    if amount < 0:
        return "-" + format_localized(-amount, loc) + " " + sym
    return format_localized(amount, loc) + " " + sym

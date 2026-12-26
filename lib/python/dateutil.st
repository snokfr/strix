// dateutil - flexible date text helpers
// Ported subset of Python's dateutil package.

use datetime

fn pad2(n: i32) -> str:
    if n < 10:
        return "0" + str(n)
    return str(n)

fn days_in_month(year: i32, month: i32) -> i32:
    if month < 1 || month > 12:
        return 0
    if month == 2:
        if datetime.leap(year):
            return 29
        return 28
    if month == 4 || month == 6 || month == 9 || month == 11:
        return 30
    return 31

fn is_valid_date(y: i32, m: i32, d: i32) -> bool:
    if m < 1 || m > 12 || d < 1:
        return false
    if m == 2:
        if datetime.leap(y):
            return d <= 29
        return d <= 28
    return d <= days_in_month(y, m)

fn format_date(y: i32, m: i32, d: i32) -> str:
    return "{datetime.pad4(y)}-{pad2(m)}-{pad2(d)}"

// normalize_date accepts YYYY-MM-DD, YYYY/MM/DD, and YYYY.MM.DD and
// gives back YYYY-MM-DD. It gives "" for text it cannot read.
fn normalize_date(s: str) -> str:
    if len(s) != 10:
        return ""
    sep = char_at(s, 4)
    if sep != "-" && sep != "/" && sep != ".":
        return ""
    if char_at(s, 7) != sep:
        return ""
    y = parse_int(substr(s, 0, 4))
    m = parse_int(substr(s, 5, 2))
    d = parse_int(substr(s, 8, 2))
    if !is_valid_date(y, m, d):
        return ""
    return format_date(y, m, d)

// add_months adds whole months to a date and clamps the day to month end.
fn add_months(date: str, n: i32) -> str:
    iso = normalize_date(date)
    if iso == "":
        return ""
    y = parse_int(substr(iso, 0, 4))
    m = parse_int(substr(iso, 5, 2))
    d = parse_int(substr(iso, 8, 2))
    total = y * 12 + (m - 1) + n
    ny = total / 12
    nm = total % 12 + 1
    if total < 0 && total % 12 != 0:
        ny -= 1
        nm = total % 12 + 13
    last = days_in_month(ny, nm)
    if d > last:
        d = last
    return format_date(ny, nm, d)

fn relative_days(date: str, from_date: str) -> i32:
    a = normalize_date(date)
    b = normalize_date(from_date)
    if a == "" || b == "":
        return 0
    return datetime.days_between(b, a)

fn weekday_of(date: str) -> str:
    iso = normalize_date(date)
    if iso == "":
        return ""
    return datetime.weekday_name(iso)

fn add_days(date: str, n: i32) -> str:
    iso = normalize_date(date)
    if iso == "":
        return ""
    y = parse_int(substr(iso, 0, 4))
    m = parse_int(substr(iso, 5, 2))
    d = parse_int(substr(iso, 8, 2))
    delta = 1
    left = n
    if n < 0:
        delta = -1
        left = -n
    while left > 0:
        d += delta
        if d < 1:
            m -= 1
            if m < 1:
                m = 12
                y -= 1
            d = days_in_month(y, m)
        elif d > days_in_month(y, m):
            d = 1
            m += 1
            if m > 12:
                m = 1
                y += 1
        left -= 1
    return format_date(y, m, d)

fn date_compact(date: str) -> str:
    iso = normalize_date(date)
    if iso == "":
        return ""
    return substr(iso, 0, 4) + substr(iso, 5, 2) + substr(iso, 8, 2)

fn parse_compact_date(s: str) -> str:
    t = trim(s)
    if len(t) != 8:
        return ""
    for i in 0..8:
        o = ord(char_at(t, i))
        if o < 48 || o > 57:
            return ""
    return normalize_date(substr(t, 0, 4) + "-" + substr(t, 4, 2) + "-" + substr(t, 6, 2))

fn start_of_month(date: str) -> str:
    iso = normalize_date(date)
    if iso == "":
        return ""
    return format_date(parse_int(substr(iso, 0, 4)), parse_int(substr(iso, 5, 2)), 1)

fn end_of_month(date: str) -> str:
    iso = normalize_date(date)
    if iso == "":
        return ""
    y = parse_int(substr(iso, 0, 4))
    m = parse_int(substr(iso, 5, 2))
    return format_date(y, m, days_in_month(y, m))

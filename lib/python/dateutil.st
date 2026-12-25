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

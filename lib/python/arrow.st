// arrow - friendly date text, shifting, and spans
// Ported subset of Python's arrow package.

use datetime
use dateutil

fn month_short(m: i32) -> str:
    if m == 1:
        return "Jan"
    if m == 2:
        return "Feb"
    if m == 3:
        return "Mar"
    if m == 4:
        return "Apr"
    if m == 5:
        return "May"
    if m == 6:
        return "Jun"
    if m == 7:
        return "Jul"
    if m == 8:
        return "Aug"
    if m == 9:
        return "Sep"
    if m == 10:
        return "Oct"
    if m == 11:
        return "Nov"
    if m == 12:
        return "Dec"
    return ""

// humanize_days describes a day count as past or future text.
fn humanize_days(days: i32) -> str:
    if days == 0:
        return "just now"
    if days == 1:
        return "in 1 day"
    if days == -1:
        return "1 day ago"
    if days > 1:
        return "in " + str(days) + " days"
    return str(-days) + " days ago"

fn shift_days(date: str, n: i32) -> str:
    iso = dateutil.normalize_date(date)
    if iso == "":
        return ""
    return datetime.add_days(iso, n)

fn shift_months(date: str, n: i32) -> str:
    return dateutil.add_months(date, n)

// span_days gives the number of days from start to end.
fn span_days(start: str, end: str) -> i32:
    return dateutil.relative_days(end, start)

fn is_weekend(date: str) -> bool:
    iso = dateutil.normalize_date(date)
    if iso == "":
        return false
    name = datetime.weekday_name(iso)
    return name == "Saturday" || name == "Sunday"

// format_nice turns "2024-03-05" into "5 Mar 2024".
fn format_nice(date: str) -> str:
    iso = dateutil.normalize_date(date)
    if iso == "":
        return ""
    y = parse_int(substr(iso, 0, 4))
    m = parse_int(substr(iso, 5, 2))
    d = parse_int(substr(iso, 8, 2))
    return "{d} {month_short(m)} {y}"

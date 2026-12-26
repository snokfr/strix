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

fn month_long(m: i32) -> str:
    if m == 1:
        return "January"
    if m == 2:
        return "February"
    if m == 3:
        return "March"
    if m == 4:
        return "April"
    if m == 5:
        return "May"
    if m == 6:
        return "June"
    if m == 7:
        return "July"
    if m == 8:
        return "August"
    if m == 9:
        return "September"
    if m == 10:
        return "October"
    if m == 11:
        return "November"
    if m == 12:
        return "December"
    return ""

fn _leap_year(y: i32) -> bool:
    if y % 400 == 0:
        return true
    if y % 100 == 0:
        return false
    return y % 4 == 0

fn _month_days(y: i32, m: i32) -> i32:
    if m < 1 || m > 12:
        return 0
    if m == 2:
        if _leap_year(y):
            return 29
        return 28
    if m == 4 || m == 6 || m == 9 || m == 11:
        return 30
    return 31

fn _pad_num(n: i32, width: i32) -> str:
    s = str(n)
    while len(s) < width:
        s = "0" + s
    return s

fn quarter_of(date: str) -> i32:
    iso = dateutil.normalize_date(date)
    if iso == "":
        return 0
    m = parse_int(substr(iso, 5, 2))
    return (m - 1) / 3 + 1

fn day_of_year(date: str) -> i32:
    iso = dateutil.normalize_date(date)
    if iso == "":
        return 0
    y = parse_int(substr(iso, 0, 4))
    m = parse_int(substr(iso, 5, 2))
    d = parse_int(substr(iso, 8, 2))
    total = d
    for mm in 1..m:
        total += _month_days(y, mm)
    return total

fn start_of_month(date: str) -> str:
    iso = dateutil.normalize_date(date)
    if iso == "":
        return ""
    return substr(iso, 0, 8) + "01"

fn end_of_month(date: str) -> str:
    iso = dateutil.normalize_date(date)
    if iso == "":
        return ""
    y = parse_int(substr(iso, 0, 4))
    m = parse_int(substr(iso, 5, 2))
    return substr(iso, 0, 8) + _pad_num(_month_days(y, m), 2)

fn weekday_short(date: str) -> str:
    iso = dateutil.normalize_date(date)
    if iso == "":
        return ""
    name = datetime.weekday_name(iso)
    if len(name) < 3:
        return name
    return substr(name, 0, 3)

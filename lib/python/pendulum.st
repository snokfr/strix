// pendulum - date seasons, ages, and simple period helpers
// Ported subset of Python's pendulum package.

use datetime

fn season(month: i32) -> str:
    if month == 12 || month == 1 || month == 2:
        return "winter"
    if month >= 3 && month <= 5:
        return "spring"
    if month >= 6 && month <= 8:
        return "summer"
    if month >= 9 && month <= 11:
        return "autumn"
    return ""

fn quarter(month: i32) -> i32:
    if month < 1 || month > 12:
        return 0
    return (month - 1) / 3 + 1

fn days_in_month(year: i32, month: i32) -> i32:
    if month == 2:
        if datetime.leap(year):
            return 29
        return 28
    if month == 4 || month == 6 || month == 9 || month == 11:
        return 30
    if month < 1 || month > 12:
        return 0
    return 31

// age_on gives the full years from birth to the date on.
fn age_on(birth: str, on: str) -> i32:
    bb = datetime.parse_date(birth)
    dd = datetime.parse_date(on)
    if bb < 0 || dd < 0:
        return -1
    by = parse_int(substr(birth, 0, 4))
    bm = parse_int(substr(birth, 5, 2))
    bd = parse_int(substr(birth, 8, 2))
    oy = parse_int(substr(on, 0, 4))
    om = parse_int(substr(on, 5, 2))
    od = parse_int(substr(on, 8, 2))
    years = oy - by
    if om < bm || (om == bm && od < bd):
        years -= 1
    return years

// add_years shifts a date by whole years and clamps 29 February.
fn add_years(date: str, n: i32) -> str:
    z = datetime.parse_date(date)
    if z < 0:
        return ""
    y = parse_int(substr(date, 0, 4)) + n
    m = parse_int(substr(date, 5, 2))
    d = parse_int(substr(date, 8, 2))
    last = days_in_month(y, m)
    if d > last:
        d = last
    return datetime.civil_from_days(datetime.days_from_civil(y, m, d))

fn is_leap_year(year: i32) -> bool:
    return datetime.leap(year)

// month_name gives the full English month name, or "" when out of range.
fn month_name(month: i32) -> str:
    if month < 1 || month > 12:
        return ""
    names = "January,February,March,April,May,June,July,August,September,October,November,December"
    return split_get(names, ",", month - 1)

// month_abbr gives the three-letter English month abbreviation.
fn month_abbr(month: i32) -> str:
    if month < 1 || month > 12:
        return ""
    names = "Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec"
    return split_get(names, ",", month - 1)

// weekday_of gives the English weekday name for a date, or "" on bad input.
fn weekday_of(date: str) -> str:
    return datetime.weekday_name(date)

// is_weekend is true for Saturday and Sunday dates.
fn is_weekend(date: str) -> bool:
    w = datetime.weekday_name(date)
    return w == "Saturday" || w == "Sunday"

// days_apart gives the signed days from date a to date b.
fn days_apart(a: str, b: str) -> i32:
    return datetime.days_between(a, b)

// add_months shifts a date by whole months and clamps the day to month end.
fn add_months(date: str, n: i32) -> str:
    z = datetime.parse_date(date)
    if z < 0:
        return ""
    y = parse_int(substr(date, 0, 4))
    m = parse_int(substr(date, 5, 2))
    d = parse_int(substr(date, 8, 2))
    total = i64(y) * 12 + i64(m - 1) + i64(n)
    q = total / 12
    r = total % 12
    if r < 0:
        r += 12
        q -= 1
    ny = i32(q)
    nm = i32(r) + 1
    last = days_in_month(ny, nm)
    if d > last:
        d = last
    return datetime.civil_from_days(datetime.days_from_civil(ny, nm, d))

// end_of_month gives the last calendar day of the date's month.
fn end_of_month(date: str) -> str:
    if datetime.parse_date(date) < 0:
        return ""
    y = parse_int(substr(date, 0, 4))
    m = parse_int(substr(date, 5, 2))
    last = days_in_month(y, m)
    return datetime.civil_from_days(datetime.days_from_civil(y, m, last))

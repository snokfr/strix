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

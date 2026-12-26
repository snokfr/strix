// convertdate - Gregorian calendar dates and Julian day numbers
// Ported subset of Python's convertdate library.

fn gregorian_to_jd(year: i32, month: i32, day: i32) -> i64:
    a = (14 - i64(month)) / 12
    y = i64(year) + 4800 - a
    m = i64(month) + 12 * a - 3
    return i64(day) + (153 * m + 2) / 5 + 365 * y + y / 4 - y / 100 + y / 400 - 32045

fn is_leap_year(year: i32) -> bool:
    if year % 400 == 0:
        return true
    if year % 100 == 0:
        return false
    return year % 4 == 0

fn days_in_month(year: i32, month: i32) -> i32:
    if month == 2:
        if is_leap_year(year):
            return 29
        return 28
    if month == 4 || month == 6 || month == 9 || month == 11:
        return 30
    if month >= 1 && month <= 12:
        return 31
    return 0

fn days_between(y1: i32, m1: i32, d1: i32, y2: i32, m2: i32, d2: i32) -> i64:
    return gregorian_to_jd(y2, m2, d2) - gregorian_to_jd(y1, m1, d1)

fn jd_to_year(jd: i64) -> i32:
    l = jd + 68569
    n = (4 * l) / 146097
    l = l - (146097 * n + 3) / 4
    i = (4000 * (l + 1)) / 1461001
    l = l - (1461 * i) / 4 + 31
    j = (80 * l) / 2447
    l = j / 11
    return i32(100 * (n - 49) + i + l)

fn jd_to_month(jd: i64) -> i32:
    l = jd + 68569
    n = (4 * l) / 146097
    l = l - (146097 * n + 3) / 4
    i = (4000 * (l + 1)) / 1461001
    l = l - (1461 * i) / 4 + 31
    j = (80 * l) / 2447
    l = j / 11
    return i32(j + 2 - 12 * l)

fn jd_to_day(jd: i64) -> i32:
    l = jd + 68569
    n = (4 * l) / 146097
    l = l - (146097 * n + 3) / 4
    i = (4000 * (l + 1)) / 1461001
    l = l - (1461 * i) / 4 + 31
    j = (80 * l) / 2447
    d = l - (2447 * j) / 80
    return i32(d)

fn _pad_num(n: i32, width: i32) -> str:
    neg = false
    v = n
    if v < 0:
        neg = true
        v = -v
    s = str(v)
    while len(s) < width:
        s = "0" + s
    if neg:
        s = "-" + s
    return s

fn is_valid_date(year: i32, month: i32, day: i32) -> bool:
    if month < 1 || month > 12 || day < 1:
        return false
    return day <= days_in_month(year, month)

fn jd_to_iso(jd: i64) -> str:
    y = jd_to_year(jd)
    m = jd_to_month(jd)
    d = jd_to_day(jd)
    return _pad_num(y, 4) + "-" + _pad_num(m, 2) + "-" + _pad_num(d, 2)

fn iso_to_jd(date: str) -> i64:
    t = trim(date)
    if len(t) != 10 || char_at(t, 4) != "-" || char_at(t, 7) != "-":
        return -1
    y = parse_int(substr(t, 0, 4))
    m = parse_int(substr(t, 5, 2))
    d = parse_int(substr(t, 8, 2))
    if !is_valid_date(y, m, d):
        return -1
    return gregorian_to_jd(y, m, d)

fn add_days_jd(jd: i64, days: i64) -> i64:
    return jd + days

// weekday_jd gives 0 for Sunday through 6 for Saturday, or -1 for jd < 0.
fn weekday_jd(jd: i64) -> i32:
    if jd < 0:
        return -1
    return i32((jd + 1) % 7)

fn weekday_name_jd(jd: i64) -> str:
    w = weekday_jd(jd)
    if w == 0:
        return "Sunday"
    if w == 1:
        return "Monday"
    if w == 2:
        return "Tuesday"
    if w == 3:
        return "Wednesday"
    if w == 4:
        return "Thursday"
    if w == 5:
        return "Friday"
    if w == 6:
        return "Saturday"
    return ""

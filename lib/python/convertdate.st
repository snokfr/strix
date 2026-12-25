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

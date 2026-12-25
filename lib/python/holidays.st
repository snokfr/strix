// holidays - Gregorian calendar and fixed holiday date math
// Ported subset of Python's holidays library.

fn is_leap_year(year: i32) -> bool:
    if year % 400 == 0:
        return true
    if year % 100 == 0:
        return false
    return year % 4 == 0

fn days_in_month(year: i32, month: i32) -> i32:
    switch month {
        case 1, 3, 5, 7, 8, 10, 12 {
            return 31
        }
        case 4, 6, 9, 11 {
            return 30
        }
        case 2 {
            if is_leap_year(year) {
                return 29
            }
            return 28
        }
    }
    return 0

fn weekday(year: i32, month: i32, day: i32) -> i32:
    if month < 1 || month > 12 || day < 1 || day > days_in_month(year, month) {
        return -1
    }
    y = year
    if month < 3 {
        y -= 1
    }
    t = 0
    switch month {
        case 1, 10 {
            t = 0
        }
        case 2, 3, 11 {
            t = 3
        }
        case 4, 7 {
            t = 6
        }
        case 5 {
            t = 1
        }
        case 6 {
            t = 4
        }
        case 8 {
            t = 2
        }
        case 9, 12 {
            t = 5
        }
    }
    w = (y + y / 4 - y / 100 + y / 400 + t + day) % 7
    if w < 0 {
        w += 7
    }
    return w

fn easter_month(year: i32) -> i32:
    a = year % 19
    b = year / 100
    c = year % 100
    d = b / 4
    e = b % 4
    f = (b + 8) / 25
    g = (b - f + 1) / 3
    h = (19 * a + b - d - g + 15) % 30
    i = c / 4
    k = c % 4
    l = (32 + 2 * e + 2 * i - h - k) % 7
    m = (a + 11 * h + 22 * l) / 451
    return (h + l - 7 * m + 114) / 31

fn easter_day(year: i32) -> i32:
    a = year % 19
    b = year / 100
    c = year % 100
    d = b / 4
    e = b % 4
    f = (b + 8) / 25
    g = (b - f + 1) / 3
    h = (19 * a + b - d - g + 15) % 30
    i = c / 4
    k = c % 4
    l = (32 + 2 * e + 2 * i - h - k) % 7
    m = (a + 11 * h + 22 * l) / 451
    return ((h + l - 7 * m + 114) % 31) + 1

fn nth_weekday(year: i32, month: i32, wanted: i32, n: i32) -> i32:
    if n <= 0 || month < 1 || month > 12 {
        return 0
    }
    w = wanted % 7
    if w < 0 {
        w += 7
    }
    first = weekday(year, month, 1)
    if first < 0 {
        return 0
    }
    delta = (w - first) % 7
    if delta < 0 {
        delta += 7
    }
    day = 1 + delta + (n - 1) * 7
    if day > days_in_month(year, month) {
        return 0
    }
    return day

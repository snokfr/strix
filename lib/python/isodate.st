// isodate - ISO 8601 durations, date validation, and calendar helpers
// Ported subset of Python's isodate library.

fn is_digit_c(c: str) -> bool:
    o = ord(c)
    return o >= 48 && o <= 57

fn days_in_month(year: i32, month: i32) -> i32:
    if month < 1 || month > 12:
        return 0
    if month == 2:
        leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
        if leap:
            return 29
        return 28
    if month == 4 || month == 6 || month == 9 || month == 11:
        return 30
    return 31

fn is_valid_date(s: str) -> bool:
    if len(s) != 10:
        return false
    if char_at(s, 4) != "-" || char_at(s, 7) != "-":
        return false
    for i in 0..10:
        if i != 4 && i != 7 && !is_digit_c(char_at(s, i)):
            return false
    y = parse_int(substr(s, 0, 4))
    m = parse_int(substr(s, 5, 2))
    d = parse_int(substr(s, 8, 2))
    if y < 1 || y > 9999:
        return false
    dim = days_in_month(y, m)
    if dim == 0:
        return false
    return d >= 1 && d <= dim

fn parse_duration(s: str) -> i64:
    // Returns total seconds, or -1 for a bad duration.
    // Uses 365 days per year and 30 days per month (documented subset).
    if len(s) < 2 || char_at(s, 0) != "P":
        return -1
    num = i64(0)
    have_num = false
    total = i64(0)
    saw_part = false
    for k in 0..len(s):
        if k == 0:
            continue
        c = char_at(s, k)
        if is_digit_c(c):
            num = num * 10 + i64(ord(c) - 48)
            have_num = true
            continue
        if !have_num:
            if c == "T":
                continue
            return -1
        if c == "Y":
            total += num * 31536000
        elif c == "M":
            // Minutes after T, months before T.
            pos_t = index_of(s, "T")
            if pos_t >= 0 && k > pos_t:
                total += num * 60
            else:
                total += num * 2592000
        elif c == "W":
            total += num * 604800
        elif c == "D":
            total += num * 86400
        elif c == "H":
            total += num * 3600
        elif c == "S":
            total += num
        else:
            return -1
        num = 0
        have_num = false
        saw_part = true
    if have_num || !saw_part:
        return -1
    return total

fn format_duration(seconds: i64) -> str:
    if seconds < 0:
        return "-" + format_duration(-seconds)
    days = seconds / 86400
    rem = seconds % 86400
    hours = rem / 3600
    rem = rem % 3600
    mins = rem / 60
    secs = rem % 60
    out = "P"
    if days > 0:
        out += str(days) + "D"
    if hours > 0 || mins > 0 || secs > 0 || days == 0:
        out += "T"
        if hours > 0:
            out += str(hours) + "H"
        if mins > 0:
            out += str(mins) + "M"
        if secs > 0 || (hours == 0 && mins == 0):
            out += str(secs) + "S"
    return out

fn days_from_civil(year: i64, month: i64, day: i64) -> i64:
    y = year
    if month <= 2:
        y = y - 1
    era = y / 400
    if y < 0 && y % 400 != 0:
        era = era - 1
    yoe = y - era * 400
    m = month
    if m > 2:
        m = m - 3
    else:
        m = m + 9
    doy = (153 * m + 2) / 5 + day - 1
    doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
    return era * 146097 + doe - 719468

fn _pad(n: i32, width: i32) -> str:
    s = str(n)
    while len(s) < width:
        s = "0" + s
    return s

fn is_leap_year(year: i32) -> bool:
    if year % 400 == 0:
        return true
    if year % 100 == 0:
        return false
    return year % 4 == 0

fn days_in_year(year: i32) -> i32:
    if is_leap_year(year):
        return 366
    return 365

fn format_date(year: i32, month: i32, day: i32) -> str:
    dim = days_in_month(year, month)
    if dim == 0 || day < 1 || day > dim:
        return ""
    return _pad(year, 4) + "-" + _pad(month, 2) + "-" + _pad(day, 2)

fn parse_time(s: str) -> i32:
    if len(s) != 8:
        return -1
    if char_at(s, 2) != ":" || char_at(s, 5) != ":":
        return -1
    for i in 0..8:
        if i != 2 && i != 5 && !is_digit_c(char_at(s, i)):
            return -1
    h = parse_int(substr(s, 0, 2))
    m = parse_int(substr(s, 3, 2))
    sec = parse_int(substr(s, 6, 2))
    if h > 23 || m > 59 || sec > 59:
        return -1
    return h * 3600 + m * 60 + sec

fn format_time(seconds: i32) -> str:
    if seconds < 0 || seconds > 86399:
        return ""
    h = seconds / 3600
    rem = seconds % 3600
    m = rem / 60
    sec = rem % 60
    return _pad(h, 2) + ":" + _pad(m, 2) + ":" + _pad(sec, 2)

fn is_valid_time(s: str) -> bool:
    return parse_time(s) >= 0

fn iso_weekday(year: i32, month: i32, day: i32) -> i32:
    w = weekday(year, month, day)
    if w < 0:
        return -1
    return ((w + 6) % 7) + 1

fn format_datetime(date: str, time: str) -> str:
    if !is_valid_date(date) || parse_time(time) < 0:
        return ""
    return date + "T" + time

fn weekday(year: i32, month: i32, day: i32) -> i32:
    // 0 = Sunday, 1 = Monday, ..., 6 = Saturday. Returns -1 for a bad date.
    if month < 1 || month > 12:
        return -1
    dim = days_in_month(year, month)
    if dim == 0 || day < 1 || day > dim:
        return -1
    z = days_from_civil(i64(year), i64(month), i64(day)) + i64(4)
    w = z % 7
    if w < 0:
        w = w + 7
    return i32(w)

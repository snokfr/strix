// time - time-of-day and epoch text helpers
// Ported subset of Python's time module.

use datetime

fn leap(year: i32) -> bool:
    if year % 400 == 0:
        return true
    if year % 100 == 0:
        return false
    return year % 4 == 0

fn days_in_month(year: i32, month: i32) -> i32:
    if month < 1 || month > 12:
        return 0
    if month == 2:
        if leap(year):
            return 29
        return 28
    if month == 4 || month == 6 || month == 9 || month == 11:
        return 30
    return 31

fn pad2(n: i32) -> str:
    if n < 10:
        return "0" + str(n)
    return str(n)

// seconds_to_hms turns seconds after midnight into "HH:MM:SS".
fn seconds_to_hms(total: i32) -> str:
    s = total % 86400
    if s < 0:
        s += 86400
    h = s / 3600
    m = (s % 3600) / 60
    sec = s % 60
    return "{pad2(h)}:{pad2(m)}:{pad2(sec)}"

// hms_to_seconds reads "HH:MM:SS" and gives seconds after midnight.
fn hms_to_seconds(s: str) -> i32:
    if len(s) < 5:
        return -1
    a = char_at(s, len(s) - 3)
    if a != ":":
        return -1
    plus = index_of(s, ":")
    if plus <= 0:
        return -1
    h = parse_int(substr(s, 0, plus))
    rest = substr(s, plus + 1, len(s) - plus - 1)
    colon = index_of(rest, ":")
    if colon <= 0:
        return -1
    m = parse_int(substr(rest, 0, colon))
    sec = parse_int(substr(rest, colon + 1, len(rest) - colon - 1))
    if h < 0 || h > 23 || m < 0 || m > 59 || sec < 0 || sec > 59:
        return -1
    return h * 3600 + m * 60 + sec

// epoch_to_date turns Unix seconds into "YYYY-MM-DD" in UTC.
fn epoch_to_date(seconds: i64) -> str:
    days = seconds / 86400
    if seconds % 86400 != 0 && seconds < 0:
        days -= 1
    return datetime.civil_from_days(days)

// date_to_epoch turns "YYYY-MM-DD" into Unix seconds at 00:00 UTC.
fn date_to_epoch(date: str) -> i64:
    z = datetime.parse_date(date)
    if z < 0:
        return -1
    return z * 86400

// epoch_hms turns Unix seconds into "HH:MM:SS" in UTC.
fn epoch_hms(seconds: i64) -> str:
    rem = seconds % 86400
    if rem < 0:
        rem += 86400
    return seconds_to_hms(i32(rem))

fn days_in_year(year: i32) -> i32:
    if leap(year):
        return 366
    return 365

fn is_valid_date(year: i32, month: i32, day: i32) -> bool:
    if year < 1 || month < 1 || month > 12 || day < 1:
        return false
    return day <= days_in_month(year, month)

// weekday_index gives 0 for Monday through 6 for Sunday, or -1 if invalid.
fn weekday_index(year: i32, month: i32, day: i32) -> i32:
    if !is_valid_date(year, month, day):
        return -1
    y = year
    m = month
    if m < 3:
        m += 12
        y -= 1
    k = y % 100
    j = y / 100
    h = (day + (13 * (m + 1)) / 5 + k + k / 4 + j / 4 + 5 * j) % 7
    // h: 0 = Saturday, 1 = Sunday, 2 = Monday, ...
    return (h + 5) % 7

// seconds_between gives the forward time-of-day gap from start to end.
fn seconds_between(start: str, end: str) -> i32:
    a = hms_to_seconds(start)
    b = hms_to_seconds(end)
    if a < 0 || b < 0:
        return -1
    return (b - a + 86400) % 86400

fn add_hms_seconds(hms: str, delta: i32) -> str:
    total = hms_to_seconds(hms)
    if total < 0:
        return ""
    return seconds_to_hms(total + delta)

// format_12h turns "13:05:09" into "1:05:09 PM".
fn format_12h(hms: str) -> str:
    total = hms_to_seconds(hms)
    if total < 0:
        return ""
    h = total / 3600
    m = (total % 3600) / 60
    s = total % 60
    suffix = "AM"
    if h >= 12:
        suffix = "PM"
    h12 = h % 12
    if h12 == 0:
        h12 = 12
    return str(h12) + ":" + pad2(m) + ":" + pad2(s) + " " + suffix

// utc_offset_text formats an offset in minutes as "+HH:MM" or "-HH:MM".
fn utc_offset_text(minutes: i32) -> str:
    if minutes < -720 || minutes > 840:
        return ""
    sign = "+"
    v = minutes
    if minutes < 0:
        sign = "-"
        v = -minutes
    return sign + pad2(v / 60) + ":" + pad2(v % 60)

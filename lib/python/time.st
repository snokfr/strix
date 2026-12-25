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

// cpp_chrono - calendar checks and duration conversions
// Ported subset of C++ <chrono>.

fn leap_year(y: i32) -> bool:
    return (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

fn days_in_month(y: i32, m: i32) -> i32:
    if m < 1 || m > 12:
        return 0
    if m == 2:
        if leap_year(y):
            return 29
        return 28
    if m == 4 || m == 6 || m == 9 || m == 11:
        return 30
    return 31

fn day_of_year(y: i32, m: i32, d: i32) -> i32:
    if m < 1 || m > 12 || d < 1 || d > days_in_month(y, m):
        return 0
    total = d
    for mm in 1..m:
        total += days_in_month(y, mm)
    return total

fn hours_to_ms(h: i64) -> i64:
    return h * 3600000

fn seconds_to_ms(s: i64) -> i64:
    return s * 1000

fn ms_to_seconds(ms: i64) -> i32:
    return i32(ms / 1000)

fn minutes_to_ms(m: i64) -> i64:
    return m * i64(60000)

fn days_to_ms(d: i64) -> i64:
    return d * i64(86400000)

fn ms_to_minutes(ms: i64) -> i32:
    return i32(ms / i64(60000))

fn format_duration(ms: i64) -> str:
    sign = ""
    v = ms
    if v < 0:
        sign = "-"
        v = -v
    total = v / i64(1000)
    days = total / i64(86400)
    hours = (total % i64(86400)) / i64(3600)
    mins = (total % i64(3600)) / i64(60)
    secs = total % i64(60)
    out = ""
    if days > 0:
        out = out + str(days) + "d"
    if hours > 0:
        if len(out) > 0:
            out = out + " "
        out = out + str(hours) + "h"
    if mins > 0:
        if len(out) > 0:
            out = out + " "
        out = out + str(mins) + "m"
    if secs > 0 || len(out) == 0:
        if len(out) > 0:
            out = out + " "
        out = out + str(secs) + "s"
    return sign + out

// weekday returns 0 for Sunday through 6 for Saturday, or -1 for a bad date.
fn weekday(y: i32, m: i32, d: i32) -> i32:
    if y < 1 || m < 1 || m > 12 || d < 1 || d > days_in_month(y, m):
        return -1
    yy = y
    mm = m
    if mm < 3:
        mm += 12
        yy -= 1
    k = yy % 100
    j = yy / 100
    h = (d + (13 * (mm + 1)) / 5 + k + k / 4 + j / 4 + 5 * j) % 7
    return (h + 6) % 7

fn _chrono_serial(y: i32, m: i32, d: i32) -> i64:
    yy = i64(y - 1)
    days = yy * i64(365) + yy / i64(4) - yy / i64(100) + yy / i64(400)
    for mm in 1..m:
        days += i64(days_in_month(y, mm))
    return days + i64(d) - i64(1)

fn days_between(y1: i32, m1: i32, d1: i32, y2: i32, m2: i32, d2: i32) -> i64:
    if y1 < 1 || m1 < 1 || m1 > 12 || d1 < 1 || d1 > days_in_month(y1, m1):
        return 0
    if y2 < 1 || m2 < 1 || m2 > 12 || d2 < 1 || d2 > days_in_month(y2, m2):
        return 0
    return _chrono_serial(y2, m2, d2) - _chrono_serial(y1, m1, d1)

fn is_weekend(y: i32, m: i32, d: i32) -> bool:
    w = weekday(y, m, d)
    return w == 0 || w == 6

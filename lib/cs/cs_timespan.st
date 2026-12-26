// cs_timespan - time span arithmetic and formatting
// Ported subset of .NET TimeSpan.

fn total_seconds(days: i32, hours: i32, minutes: i32, seconds: i32) -> i32:
    return days * 86400 + hours * 3600 + minutes * 60 + seconds

fn total_minutes(days: i32, hours: i32, minutes: i32) -> i32:
    return days * 1440 + hours * 60 + minutes

fn seconds_of_day(hours: i32, minutes: i32, seconds: i32) -> i32:
    return hours * 3600 + minutes * 60 + seconds

fn two_digits(n: i32) -> str:
    if n < 10:
        return "0" + str(n)
    return str(n)

fn format_clock(seconds: i32) -> str:
    neg = false
    s = seconds
    if s < 0:
        neg = true
        s = -s
    h = s / 3600
    m = (s % 3600) / 60
    sec = s % 60
    out = two_digits(h) + ":" + two_digits(m) + ":" + two_digits(sec)
    if neg:
        out = "-" + out
    return out

fn format_days(seconds: i32) -> str:
    neg = false
    s = seconds
    if s < 0:
        neg = true
        s = -s
    days = s / 86400
    rest = s % 86400
    text = format_clock(rest)
    if days > 0:
        text = str(days) + "d " + text
    if neg:
        text = "-" + text
    return text

fn days_component(seconds: i32) -> i32:
    return seconds / 86400

fn hours_component(seconds: i32) -> i32:
    return (seconds / 3600) % 24

fn minutes_component(seconds: i32) -> i32:
    return (seconds / 60) % 60

fn seconds_component(seconds: i32) -> i32:
    return seconds % 60

fn clock_diff(h1: i32, m1: i32, s1: i32, h2: i32, m2: i32, s2: i32) -> i32:
    return seconds_of_day(h2, m2, s2) - seconds_of_day(h1, m1, s1)

fn is_negative(seconds: i32) -> bool:
    return seconds < 0

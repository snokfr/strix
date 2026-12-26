// parsedatetime - parse and format simple human time spans
// Ported subset of Python's parsedatetime library.

fn unit_multiplier(unit: str) -> i32:
    u = lower(trim(unit))
    if u == "s" || u == "sec" || u == "secs" || u == "second" || u == "seconds":
        return 1
    if u == "m" || u == "min" || u == "mins" || u == "minute" || u == "minutes":
        return 60
    if u == "h" || u == "hr" || u == "hrs" || u == "hour" || u == "hours":
        return 3600
    if u == "d" || u == "day" || u == "days":
        return 86400
    if u == "w" || u == "week" || u == "weeks":
        return 604800
    return 0

fn parse_duration_seconds(s: str) -> i32:
    total = 0
    pending = 0
    has_num = false
    cur = ""
    i = 0
    while i <= len(s):
        c = char_at(s, i)
        if c == " " || c == "\t" || c == "\n" || c == "":
            if cur != "":
                mult = unit_multiplier(cur)
                if mult > 0:
                    if has_num:
                        total += pending * mult
                        pending = 0
                        has_num = false
                else:
                    pending = parse_int(cur)
                    has_num = true
                    mult = 0
                cur = ""
        else:
            cur = cur + c
        i += 1
    if has_num:
        total += pending
    if total < 0:
        return 0
    return total

fn format_duration(seconds: i32) -> str:
    if seconds <= 0:
        return "0s"
    left = seconds
    out = ""
    days = left / 86400
    if days > 0:
        out = out + str(days) + "d"
        left = left % 86400
    hours = left / 3600
    if hours > 0:
        if out != "":
            out = out + " "
        out = out + str(hours) + "h"
        left = left % 3600
    minutes = left / 60
    if minutes > 0:
        if out != "":
            out = out + " "
        out = out + str(minutes) + "m"
        left = left % 60
    if left > 0:
        if out != "":
            out = out + " "
        out = out + str(left) + "s"
    return out

fn is_duration_text(s: str) -> bool:
    if trim(s) == "":
        return false
    cur = ""
    for i in 0..=len(s):
        c = char_at(s, i)
        if c == " " || c == "\t" || c == "":
            if cur != "" && unit_multiplier(cur) > 0:
                return true
            cur = ""
        else:
            cur = cur + c
    return false

fn duration_to_minutes(seconds: i32) -> f64:
    return f64(seconds) / 60.0

fn parse_duration_hours(s: str) -> f64:
    return f64(parse_duration_seconds(s)) / 3600.0

fn parse_duration_minutes(s: str) -> f64:
    return f64(parse_duration_seconds(s)) / 60.0

fn normalize_duration(s: str) -> str:
    return format_duration(parse_duration_seconds(s))

fn add_durations(a: str, b: str) -> i32:
    return parse_duration_seconds(a) + parse_duration_seconds(b)

fn subtract_durations(a: str, b: str) -> i32:
    return parse_duration_seconds(a) - parse_duration_seconds(b)

fn compare_durations(a: str, b: str) -> i32:
    x = parse_duration_seconds(a)
    y = parse_duration_seconds(b)
    if x < y:
        return -1
    if x > y:
        return 1
    return 0

fn duration_days(seconds: i32) -> i32:
    if seconds < 0:
        return 0
    return seconds / 86400

fn duration_hours_part(seconds: i32) -> i32:
    if seconds < 0:
        return 0
    return (seconds % 86400) / 3600

fn format_words(seconds: i32) -> str:
    if seconds <= 0:
        return "0 seconds"
    left = seconds
    out = ""
    d = left / 86400
    if d > 0:
        out = out + str(d) + " day"
        if d != 1:
            out = out + "s"
        left = left % 86400
    h = left / 3600
    if h > 0:
        if out != "":
            out = out + " "
        out = out + str(h) + " hour"
        if h != 1:
            out = out + "s"
        left = left % 3600
    m = left / 60
    if m > 0:
        if out != "":
            out = out + " "
        out = out + str(m) + " minute"
        if m != 1:
            out = out + "s"
        left = left % 60
    if left > 0:
        if out != "":
            out = out + " "
        out = out + str(left) + " second"
        if left != 1:
            out = out + "s"
    return out

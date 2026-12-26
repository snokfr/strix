// pytimeparse - parse and format short time spans
// Ported subset of Python's pytimeparse library.

fn unit_seconds(unit: str) -> i32:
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

fn parse_time_seconds(s: str) -> i32:
    t = trim(s)
    if t == "":
        return 0
    first = index_of(t, ":")
    if first >= 0:
        second = index_of(substr(t, first + 1, len(t) - first - 1), ":")
        if second < 0:
            return parse_int(substr(t, 0, first)) * 3600 + parse_int(substr(t, first + 1, len(t) - first - 1)) * 60
        second = first + 1 + second
        h = parse_int(substr(t, 0, first))
        m = parse_int(substr(t, first + 1, second - first - 1))
        sec = parse_int(substr(t, second + 1, len(t) - second - 1))
        return h * 3600 + m * 60 + sec
    total = 0
    num = 0
    has_num = false
    unit = ""
    i = 0
    while i < len(t):
        c = char_at(t, i)
        o = ord(c)
        if o >= 48 && o <= 57:
            if unit != "":
                total += num * unit_seconds(unit)
                num = 0
                has_num = false
                unit = ""
            num = num * 10 + (o - 48)
            has_num = true
        elif c == " " || c == "\t":
            if unit != "" && has_num:
                total += num * unit_seconds(unit)
                num = 0
                has_num = false
                unit = ""
        else:
            unit = unit + c
        i += 1
    if unit != "" && has_num:
        total += num * unit_seconds(unit)
    elif has_num:
        total += num
    return total

fn parse_minutes(s: str) -> f64:
    return f64(parse_time_seconds(s)) / 60.0

fn pad2(n: i32) -> str:
    if n < 10:
        return "0" + str(n)
    return str(n)

fn format_hms(seconds: i32) -> str:
    if seconds < 0:
        return "-" + format_hms(-seconds)
    h = seconds / 3600
    m = (seconds % 3600) / 60
    s = seconds % 60
    return pad2(h) + ":" + pad2(m) + ":" + pad2(s)

fn format_iso_duration(seconds: i32) -> str:
    if seconds < 0:
        return "-PT" + format_iso_duration(-seconds)
    if seconds == 0:
        return "PT0S"
    h = seconds / 3600
    m = (seconds % 3600) / 60
    s = seconds % 60
    out = "PT"
    if h > 0:
        out = out + str(h) + "H"
    if m > 0:
        out = out + str(m) + "M"
    if s > 0:
        out = out + str(s) + "S"
    return out

fn is_time_text(s: str) -> bool:
    t = trim(s)
    if t == "":
        return false
    if index_of(t, ":") >= 0:
        return true
    for i in 0..len(t):
        c = char_at(t, i)
        if c >= "0" && c <= "9":
            return true
    return false

fn parse_hours(s: str) -> f64:
    return f64(parse_time_seconds(s)) / 3600.0

fn parse_days(s: str) -> f64:
    return f64(parse_time_seconds(s)) / 86400.0

fn format_mmss(seconds: i32) -> str:
    if seconds < 0:
        return "-" + format_mmss(-seconds)
    return pad2(seconds / 60) + ":" + pad2(seconds % 60)

fn format_compact(seconds: i32) -> str:
    if seconds < 0:
        return "-" + format_compact(-seconds)
    if seconds == 0:
        return "0s"
    left = seconds
    out = ""
    d = left / 86400
    if d > 0:
        out = out + str(d) + "d"
        left = left % 86400
    h = left / 3600
    if h > 0:
        out = out + str(h) + "h"
        left = left % 3600
    m = left / 60
    if m > 0:
        out = out + str(m) + "m"
        left = left % 60
    if left > 0:
        out = out + str(left) + "s"
    return out

fn split_duration(seconds: i32) -> str:
    if seconds < 0:
        seconds = 0
    d = seconds / 86400
    h = (seconds % 86400) / 3600
    m = (seconds % 3600) / 60
    s = seconds % 60
    return str(d) + "," + str(h) + "," + str(m) + "," + str(s)

fn _clock_digits(s: str) -> bool:
    if len(s) == 0:
        return false
    for i in 0..len(s):
        c = char_at(s, i)
        if c < "0" || c > "9":
            return false
    return true

fn is_clock_text(s: str) -> bool:
    t = trim(s)
    if t == "" || t != s:
        return false
    colons = 0
    for i in 0..len(t):
        if char_at(t, i) == ":":
            colons += 1
    if colons < 1 || colons > 2:
        return false
    p1 = index_of(t, ":")
    head = substr(t, 0, p1)
    if !_clock_digits(head):
        return false
    rest = substr(t, p1 + 1, len(t) - p1 - 1)
    if colons == 1:
        if len(rest) != 2 || !_clock_digits(rest):
            return false
        return parse_int(rest) <= 59
    p2 = index_of(rest, ":")
    mid = substr(rest, 0, p2)
    tail = substr(rest, p2 + 1, len(rest) - p2 - 1)
    if len(mid) != 2 || len(tail) != 2:
        return false
    if !_clock_digits(mid) || !_clock_digits(tail):
        return false
    return parse_int(mid) <= 59 && parse_int(tail) <= 59

fn round_seconds(seconds: i32, unit: str) -> i32:
    u = unit_seconds(unit)
    if u <= 0:
        return seconds
    if seconds >= 0:
        return ((seconds + u / 2) / u) * u
    return -(((-seconds + u / 2) / u) * u)

// aniso8601 - parse ISO 8601 dates and durations
// Ported subset of Python's aniso8601 library.
// Durations use ISO conventions: 1 year = 365 days, 1 month = 30 days.

fn iso_year(s: str) -> i32:
    t = trim(s)
    return parse_int(substr(t, 0, 4))

fn iso_month(s: str) -> i32:
    t = trim(s)
    return parse_int(substr(t, 5, 2))

fn iso_day(s: str) -> i32:
    t = trim(s)
    return parse_int(substr(t, 8, 2))

fn valid_iso_date(s: str) -> bool:
    t = trim(s)
    if len(t) != 10:
        return false
    if char_at(t, 4) != "-" || char_at(t, 7) != "-":
        return false
    for i in 0..len(t):
        if i == 4 || i == 7:
            continue
        c = char_at(t, i)
        if c < "0" || c > "9":
            return false
    year = iso_year(t)
    month = iso_month(t)
    day = iso_day(t)
    if year < 1 || month < 1 || month > 12 || day < 1:
        return false
    limit = 31
    if month == 4 || month == 6 || month == 9 || month == 11:
        limit = 30
    elif month == 2:
        limit = 28
        if year % 400 == 0 || (year % 4 == 0 && year % 100 != 0):
            limit = 29
    return day <= limit

fn parse_duration(s: str) -> i64:
    t = upper(trim(s))
    if t == "" || char_at(t, 0) != "P":
        return 0
    total = i64(0)
    in_time = false
    i = 1
    while i < len(t):
        c = char_at(t, i)
        if c == "T":
            in_time = true
            i += 1
            continue
        value = i64(0)
        digits = 0
        while i < len(t):
            c = char_at(t, i)
            if c < "0" || c > "9":
                break
            value = value * i64(10) + i64(ord(c) - 48)
            digits += 1
            i += 1
        if digits == 0 || i >= len(t):
            return 0
        unit = char_at(t, i)
        i += 1
        if unit == "Y":
            total += value * i64(31536000)
        elif unit == "W":
            total += value * i64(604800)
        elif unit == "D":
            total += value * i64(86400)
        elif unit == "H":
            total += value * i64(3600)
        elif unit == "M" && in_time:
            total += value * i64(60)
        elif unit == "M":
            total += value * i64(2592000)
        elif unit == "S":
            total += value
        else:
            return 0
    return total

fn format_duration(seconds: i64) -> str:
    if seconds < 0:
        return "-PT" + format_duration(-seconds)
    if seconds == 0:
        return "PT0S"
    left = seconds
    out = "P"
    days = left / i64(86400)
    if days > 0:
        out = out + str(days) + "D"
        left = left % i64(86400)
    hours = left / i64(3600)
    mins = (left % i64(3600)) / i64(60)
    secs = left % i64(60)
    if hours > 0 || mins > 0 || secs > 0:
        out = out + "T"
        if hours > 0:
            out = out + str(hours) + "H"
        if mins > 0:
            out = out + str(mins) + "M"
        if secs > 0:
            out = out + str(secs) + "S"
    return out

fn date_to_iso(year: i32, month: i32, day: i32) -> str:
    ys = str(year)
    while len(ys) < 4:
        ys = "0" + ys
    ms = str(month)
    if month < 10:
        ms = "0" + ms
    ds = str(day)
    if day < 10:
        ds = "0" + ds
    return ys + "-" + ms + "-" + ds

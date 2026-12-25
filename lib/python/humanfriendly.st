// humanfriendly - parse and format sizes, timespans and numbers
// Ported subset of Python's humanfriendly library.

fn size_multiplier(unit: str) -> i64:
    u = upper(trim(unit))
    if u == "" || u == "B":
        return i64(1)
    if u == "K" || u == "KB":
        return i64(1000)
    if u == "M" || u == "MB":
        return i64(1000000)
    if u == "G" || u == "GB":
        return i64(1000000000)
    if u == "T" || u == "TB":
        return i64(1000000000000)
    if u == "KIB":
        return i64(1024)
    if u == "MIB":
        return i64(1048576)
    if u == "GIB":
        return i64(1073741824)
    if u == "TIB":
        return i64(1099511627776)
    return i64(0)

fn parse_size(s: str) -> i64:
    t = trim(s)
    i = 0
    num = i64(0)
    while i < len(t):
        c = char_at(t, i)
        if c < "0" || c > "9":
            break
        num = num * i64(10) + i64(ord(c) - 48)
        i += 1
    unit = trim(substr(t, i, len(t) - i))
    mult = size_multiplier(unit)
    if mult == 0:
        return -1
    return num * mult

fn format_size(bytes: i64) -> str:
    neg = false
    v = bytes
    if v < 0:
        neg = true
        v = -v
    sign = ""
    if neg:
        sign = "-"
    if v < i64(1000):
        return sign + str(v) + " B"
    unit = i64(1000)
    name = "KB"
    if v >= i64(1000000000000):
        unit = i64(1000000000000)
        name = "TB"
    elif v >= i64(1000000000):
        unit = i64(1000000000)
        name = "GB"
    elif v >= i64(1000000):
        unit = i64(1000000)
        name = "MB"
    whole = v / unit
    frac = (v % unit) * i64(10) / unit
    if frac == 0:
        return sign + str(whole) + " " + name
    return sign + str(whole) + "." + str(frac) + " " + name

fn format_timespan(seconds: i64) -> str:
    if seconds == 0:
        return "0 seconds"
    left = seconds
    if left < 0:
        return "-" + format_timespan(-left)
    out = ""
    days = left / i64(86400)
    if days > 0:
        if days == 1:
            out = "1 day"
        else:
            out = str(days) + " days"
        left = left % i64(86400)
    hours = left / i64(3600)
    if hours > 0:
        if out != "":
            out = out + " "
        if hours == 1:
            out = out + "1 hour"
        else:
            out = out + str(hours) + " hours"
        left = left % i64(3600)
    mins = left / i64(60)
    if mins > 0:
        if out != "":
            out = out + " "
        if mins == 1:
            out = out + "1 minute"
        else:
            out = out + str(mins) + " minutes"
        left = left % i64(60)
    if left > 0:
        if out != "":
            out = out + " "
        if left == 1:
            out = out + "1 second"
        else:
            out = out + str(left) + " seconds"
    return out

fn parse_boolean(s: str) -> bool:
    t = lower(trim(s))
    if t == "yes" || t == "y" || t == "true" || t == "1" || t == "on":
        return true
    if t == "no" || t == "n" || t == "false" || t == "0" || t == "off":
        return false
    return false

fn group_number(n: i64) -> str:
    neg = false
    v = n
    if v < 0:
        neg = true
        v = -v
    digits = str(v)
    out = ""
    count = 0
    i = len(digits) - 1
    while i >= 0:
        if count > 0 && count % 3 == 0:
            out = "," + out
        out = char_at(digits, i) + out
        count += 1
        i -= 1
    if neg:
        return "-" + out
    return out

fn format_number(n: i64) -> str:
    return group_number(n)

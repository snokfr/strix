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

fn _hf_unit_seconds(unit: str) -> i64:
    u = lower(trim(unit))
    if u == "s" || u == "sec" || u == "second" || u == "seconds":
        return i64(1)
    if u == "m" || u == "min" || u == "minute" || u == "minutes":
        return i64(60)
    if u == "h" || u == "hr" || u == "hour" || u == "hours":
        return i64(3600)
    if u == "d" || u == "day" || u == "days":
        return i64(86400)
    if u == "w" || u == "week" || u == "weeks":
        return i64(604800)
    return i64(-1)

fn parse_timespan(s: str) -> i64:
    t = lower(trim(s))
    if t == "":
        return -1
    i = 0
    total = i64(0)
    found = false
    while i < len(t):
        while i < len(t) && (char_at(t, i) == " " || char_at(t, i) == ","):
            i += 1
        if i >= len(t):
            break
        c = char_at(t, i)
        if c < "0" || c > "9":
            return -1
        num = i64(0)
        while i < len(t):
            c = char_at(t, i)
            if c < "0" || c > "9":
                break
            num = num * i64(10) + i64(ord(c) - 48)
            i += 1
        while i < len(t) && char_at(t, i) == " ":
            i += 1
        start = i
        while i < len(t):
            c = char_at(t, i)
            ok = (c >= "a" && c <= "z") || (c >= "A" && c <= "Z")
            if !ok:
                break
            i += 1
        unit = substr(t, start, i - start)
        if unit == "":
            return -1
        mult = _hf_unit_seconds(unit)
        if mult < 0:
            return -1
        total += num * mult
        found = true
    if !found:
        return -1
    return total

fn format_duration_short(seconds: i64) -> str:
    if seconds < 0:
        return "-" + format_duration_short(-seconds)
    if seconds == 0:
        return "0s"
    left = seconds
    out = ""
    days = left / i64(86400)
    if days > 0:
        out = str(days) + "d"
        left = left % i64(86400)
    hours = left / i64(3600)
    if hours > 0:
        if out != "":
            out = out + " "
        out = out + str(hours) + "h"
        left = left % i64(3600)
    mins = left / i64(60)
    if mins > 0:
        if out != "":
            out = out + " "
        out = out + str(mins) + "m"
        left = left % i64(60)
    if left > 0:
        if out != "":
            out = out + " "
        out = out + str(left) + "s"
    return out

fn parse_number(s: str) -> i64:
    t = trim(s)
    if t == "":
        return i64(0)
    neg = false
    i = 0
    if char_at(t, 0) == "-":
        neg = true
        i = 1
    elif char_at(t, 0) == "+":
        i = 1
    v = i64(0)
    digits = 0
    while i < len(t):
        c = char_at(t, i)
        if c == "," || c == "_" || c == " ":
            i += 1
            continue
        if c < "0" || c > "9":
            return i64(0)
        v = v * i64(10) + i64(ord(c) - 48)
        digits += 1
        i += 1
    if digits == 0:
        return i64(0)
    if neg:
        return -v
    return v

fn format_percent(value: f64) -> str:
    neg = value < 0.0
    v = value
    if neg:
        v = -v
    scaled = i64(floor(v * 1000.0 + 0.5))
    whole = scaled / 10
    frac = scaled % 10
    sign = ""
    if neg:
        sign = "-"
    if frac == 0:
        return sign + str(whole) + "%"
    return sign + str(whole) + "." + str(frac) + "%"

fn format_size_binary(bytes: i64) -> str:
    neg = bytes < 0
    v = bytes
    if neg:
        v = -v
    sign = ""
    if neg:
        sign = "-"
    if v < i64(1024):
        return sign + str(v) + " B"
    unit = i64(1024)
    name = "KiB"
    if v >= i64(1099511627776):
        unit = i64(1099511627776)
        name = "TiB"
    elif v >= i64(1073741824):
        unit = i64(1073741824)
        name = "GiB"
    elif v >= i64(1048576):
        unit = i64(1048576)
        name = "MiB"
    whole = v / unit
    frac = (v % unit) * i64(10) / unit
    if frac == 0:
        return sign + str(whole) + " " + name
    return sign + str(whole) + "." + str(frac) + " " + name

fn format_count(count: i64, singular: str, plural: str) -> str:
    if count == 1:
        return "1 " + singular
    return str(count) + " " + plural

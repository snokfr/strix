// pytz - time-zone names and UTC offsets
// Ported subset of Python's pytz package.

fn is_valid_zone(name: str) -> bool:
    if name == "UTC" || name == "US/Eastern" || name == "US/Central":
        return true
    if name == "US/Pacific" || name == "Europe/London" || name == "Europe/Paris":
        return true
    if name == "Asia/Tokyo" || name == "Asia/Kolkata" || name == "Australia/Sydney":
        return true
    return false

// offset_for gives the standard offset from UTC in minutes.
fn offset_for(name: str) -> i32:
    if name == "US/Eastern":
        return -300
    if name == "US/Central":
        return -360
    if name == "US/Pacific":
        return -480
    if name == "Europe/London":
        return 0
    if name == "Europe/Paris":
        return 60
    if name == "Asia/Tokyo":
        return 540
    if name == "Asia/Kolkata":
        return 330
    if name == "Australia/Sydney":
        return 600
    return 0

fn common_timezones() -> str:
    return "UTC,US/Eastern,US/Central,US/Pacific,Europe/London,Europe/Paris,Asia/Tokyo,Asia/Kolkata,Australia/Sydney"

fn pad2(n: i32) -> str:
    if n < 10:
        return "0" + str(n)
    return str(n)

// local_time converts UTC hour and minute to local "HH:MM" text.
fn local_time(hour: i32, minute: i32, name: str) -> str:
    if !is_valid_zone(name):
        return ""
    total = hour * 60 + minute + offset_for(name)
    v = total % 1440
    if v < 0:
        v += 1440
    return "{pad2(v / 60)}:{pad2(v % 60)}"

fn abbreviation(name: str) -> str:
    if name == "UTC":
        return "UTC"
    if name == "US/Eastern":
        return "EST"
    if name == "US/Central":
        return "CST"
    if name == "US/Pacific":
        return "PST"
    if name == "Europe/London":
        return "GMT"
    if name == "Europe/Paris":
        return "CET"
    if name == "Asia/Tokyo":
        return "JST"
    if name == "Asia/Kolkata":
        return "IST"
    if name == "Australia/Sydney":
        return "AEST"
    return ""

fn offset_text(name: str) -> str:
    if !is_valid_zone(name):
        return ""
    v = offset_for(name)
    sign = "+"
    if v < 0:
        sign = "-"
        v = -v
    return sign + pad2(v / 60) + ":" + pad2(v % 60)

fn format_offset(name: str) -> str:
    if !is_valid_zone(name):
        return ""
    return "UTC" + offset_text(name)

fn standard_offset_hours(name: str) -> f64:
    if !is_valid_zone(name):
        return 0.0
    return f64(offset_for(name)) / 60.0

fn zones_matching(prefix: str) -> str:
    all = common_timezones()
    n = split_count(all, ",")
    out = ""
    for i in 0..n:
        z = split_get(all, ",", i)
        if starts_with(z, prefix):
            if out != "":
                out = out + ","
            out = out + z
    return out

fn zones_by_offset(minutes: i32) -> str:
    all = common_timezones()
    n = split_count(all, ",")
    out = ""
    for i in 0..n:
        z = split_get(all, ",", i)
        if offset_for(z) == minutes:
            if out != "":
                out = out + ","
            out = out + z
    return out

fn zone_region(name: str) -> str:
    if name == "UTC":
        return "UTC"
    idx = index_of(name, "/")
    if idx < 0:
        return name
    return substr(name, 0, idx)

fn local_day_shift(hour: i32, minute: i32, name: str) -> i32:
    if !is_valid_zone(name):
        return 0
    total = hour * 60 + minute + offset_for(name)
    if total < 0:
        return -1
    if total >= 1440:
        return 1
    return 0

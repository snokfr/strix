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

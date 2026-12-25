// datetime - date arithmetic and ISO date text helpers
// Ported subset of Python's datetime module.

fn floor_div(a: i64, b: i64) -> i64:
    q = a / b
    neg_a = a < 0
    neg_b = b < 0
    if a % b != 0 && neg_a != neg_b:
        q -= 1
    return q

fn pad2(n: i32) -> str:
    if n < 10:
        return "0" + str(n)
    return str(n)

fn pad4(n: i32) -> str:
    if n < 10:
        return "000" + str(n)
    if n < 100:
        return "00" + str(n)
    if n < 1000:
        return "0" + str(n)
    return str(n)

fn leap(year: i32) -> bool:
    if year % 400 == 0:
        return true
    if year % 100 == 0:
        return false
    return year % 4 == 0

// days_from_civil returns the number of days since 1970-01-01.
fn days_from_civil(y: i32, m: i32, d: i32) -> i64:
    yy = i64(y)
    if m <= 2:
        yy -= 1
    era = floor_div(yy, 400)
    yoe = yy - era * 400
    mm = i64(m)
    mp = mm + 9
    if m > 2:
        mp = mm - 3
    doy = (153 * mp + 2) / 5 + i64(d) - 1
    doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
    return era * 146097 + doe - 719468

// civil_from_days turns days since 1970-01-01 into "YYYY-MM-DD".
fn civil_from_days(z: i64) -> str:
    z += 719468
    era = floor_div(z, 146097)
    doe = z - era * 146097
    yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
    y = yoe + era * 400
    doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
    mp = (5 * doy + 2) / 153
    d = doy - (153 * mp + 2) / 5 + 1
    m = mp - 9
    if mp < 10:
        m = mp + 3
    if m <= 2:
        y += 1
    return "{pad4(i32(y))}-{pad2(i32(m))}-{pad2(i32(d))}"

// parse_date reads "YYYY-MM-DD" and gives days since 1970-01-01.
fn parse_date(date: str) -> i64:
    if len(date) != 10:
        return -1
    if char_at(date, 4) != "-" || char_at(date, 7) != "-":
        return -1
    y = parse_int(substr(date, 0, 4))
    m = parse_int(substr(date, 5, 2))
    d = parse_int(substr(date, 8, 2))
    if m < 1 || m > 12 || d < 1 || d > 31:
        return -1
    return days_from_civil(y, m, d)

fn add_days(date: str, n: i32) -> str:
    z = parse_date(date)
    if z < 0:
        return ""
    return civil_from_days(z + i64(n))

fn days_between(a: str, b: str) -> i32:
    za = parse_date(a)
    zb = parse_date(b)
    if za < 0 || zb < 0:
        return 0
    return i32(zb - za)

// weekday_name gives "Monday" through "Sunday".
fn weekday_name(date: str) -> str:
    z = parse_date(date)
    if z < 0:
        return ""
    w = i32((z + 4) % 7)
    if w < 0:
        w += 7
    if w == 0:
        return "Sunday"
    if w == 1:
        return "Monday"
    if w == 2:
        return "Tuesday"
    if w == 3:
        return "Wednesday"
    if w == 4:
        return "Thursday"
    if w == 5:
        return "Friday"
    return "Saturday"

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

fn month_name(month: i32) -> str:
    if month < 1 || month > 12:
        return ""
    return split_get("January,February,March,April,May,June,July,August,September,October,November,December", ",", month - 1)

fn month_days(year: i32, month: i32) -> i32:
    if month < 1 || month > 12:
        return 0
    if month == 2:
        if leap(year):
            return 29
        return 28
    if month == 4 || month == 6 || month == 9 || month == 11:
        return 30
    return 31

fn day_of_year(date: str) -> i32:
    z = parse_date(date)
    if z < 0:
        return -1
    y = parse_int(substr(date, 0, 4))
    m = parse_int(substr(date, 5, 2))
    d = parse_int(substr(date, 8, 2))
    if d < 1 || d > month_days(y, m):
        return -1
    return i32(z - days_from_civil(y, 1, 1) + i64(1))

fn days_in_year(year: i32) -> i32:
    if leap(year):
        return 366
    return 365

fn add_months(date: str, months: i32) -> str:
    z = parse_date(date)
    if z < 0:
        return ""
    y = parse_int(substr(date, 0, 4))
    m = parse_int(substr(date, 5, 2))
    d = parse_int(substr(date, 8, 2))
    if d < 1 || d > month_days(y, m):
        return ""
    total: i64 = i64(y) * 12 + i64(m - 1) + i64(months)
    ny: i64 = total / 12
    rem: i64 = total % 12
    if rem < 0:
        rem += 12
        ny -= 1
    if ny < 1 || ny > 9999:
        return ""
    nm = i32(rem) + 1
    maxd = month_days(i32(ny), nm)
    if d > maxd:
        d = maxd
    return civil_from_days(days_from_civil(i32(ny), nm, d))

fn weekday_number(date: str) -> i32:
    z = parse_date(date)
    if z < 0:
        return -1
    w = i32((z + i64(4)) % 7)
    if w < 0:
        w += 7
    return w

fn is_weekend(date: str) -> bool:
    w = weekday_number(date)
    if w < 0:
        return false
    return w == 0 || w == 6

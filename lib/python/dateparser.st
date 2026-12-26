// dateparser - Parse common date formats and do simple date arithmetic
// Ported subset of Python's dateparser library.

fn month_number(name: str) -> i32:
    n = lower(trim(name))
    if n == "jan" || n == "january":
        return 1
    if n == "feb" || n == "february":
        return 2
    if n == "mar" || n == "march":
        return 3
    if n == "apr" || n == "april":
        return 4
    if n == "may":
        return 5
    if n == "jun" || n == "june":
        return 6
    if n == "jul" || n == "july":
        return 7
    if n == "aug" || n == "august":
        return 8
    if n == "sep" || n == "sept" || n == "september":
        return 9
    if n == "oct" || n == "october":
        return 10
    if n == "nov" || n == "november":
        return 11
    if n == "dec" || n == "december":
        return 12
    return 0

fn month_name(m: i32) -> str:
    if m == 1:
        return "January"
    if m == 2:
        return "February"
    if m == 3:
        return "March"
    if m == 4:
        return "April"
    if m == 5:
        return "May"
    if m == 6:
        return "June"
    if m == 7:
        return "July"
    if m == 8:
        return "August"
    if m == 9:
        return "September"
    if m == 10:
        return "October"
    if m == 11:
        return "November"
    if m == 12:
        return "December"
    return ""

fn is_leap_year(year: i32) -> bool:
    return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0

fn days_in_month(year: i32, month: i32) -> i32:
    if month < 1 || month > 12:
        return 0
    if month == 2:
        if is_leap_year(year):
            return 29
        return 28
    if month == 4 || month == 6 || month == 9 || month == 11:
        return 30
    return 31

fn pad2(n: i32) -> str:
    if n < 10:
        return "0" + str(n)
    return str(n)

fn pad4(n: i32) -> str:
    s = str(n)
    while len(s) < 4:
        s = "0" + s
    return s

fn make_iso(y: i32, m: i32, d: i32) -> str:
    if y < 1 || y > 9999 || m < 1 || m > 12:
        return ""
    dim = days_in_month(y, m)
    if d < 1 || d > dim:
        return ""
    return pad4(y) + "-" + pad2(m) + "-" + pad2(d)

fn three_parts(s: str, sep: str) -> str:
    // Returns a valid ISO date from "A<sep>B<sep>C" (year, month, day), or "".
    i1 = index_of(s, sep)
    if i1 <= 0:
        return ""
    rest = substr(s, i1 + len(sep), len(s) - i1 - len(sep))
    i2 = index_of(rest, sep)
    if i2 <= 0:
        return ""
    a = parse_int(substr(s, 0, i1))
    b = parse_int(substr(rest, 0, i2))
    c = parse_int(substr(rest, i2 + len(sep), len(rest) - i2 - len(sep)))
    return make_iso(a, b, c)

fn parse_date(s: str) -> str:
    // Supports YYYY-MM-DD, YYYY/MM/DD, DD-MM-YYYY, DD Mon YYYY, and
    // "Month DD, YYYY". Returns YYYY-MM-DD, or "" when the text is not a date.
    t = trim(s)
    if len(t) == 0:
        return ""
    if len(t) == 10 && char_at(t, 4) == "-" && char_at(t, 7) == "-":
        return three_parts(t, "-")
    if contains(t, "/"):
        return three_parts(t, "/")
    if contains(t, ","):
        comma = index_of(t, ",")
        left = trim(substr(t, 0, comma))
        year = parse_int(trim(substr(t, comma + 1, len(t) - comma - 1)))
        sp = index_of(left, " ")
        if sp <= 0:
            return ""
        mon = month_number(substr(left, 0, sp))
        day = parse_int(trim(substr(left, sp + 1, len(left) - sp - 1)))
        return make_iso(year, mon, day)
    if len(t) == 10 && char_at(t, 2) == "-" && char_at(t, 5) == "-":
        iso = three_parts(t, "-")
        // three_parts reads year first, so swap day and year by hand.
        if iso != "":
            return iso
        d = parse_int(substr(t, 0, 2))
        m = parse_int(substr(t, 3, 2))
        y = parse_int(substr(t, 6, 4))
        return make_iso(y, m, d)
    sp1 = index_of(t, " ")
    if sp1 > 0:
        rest = trim(substr(t, sp1 + 1, len(t) - sp1 - 1))
        sp2 = index_of(rest, " ")
        if sp2 > 0:
            a = substr(t, 0, sp1)
            b = substr(rest, 0, sp2)
            c = trim(substr(rest, sp2 + 1, len(rest) - sp2 - 1))
            ma = month_number(a)
            mb = month_number(b)
            if ma > 0:
                return make_iso(parse_int(c), ma, parse_int(b))
            if mb > 0:
                return make_iso(parse_int(c), mb, parse_int(a))
    return ""

fn days_from_civil(year: i64, month: i64, day: i64) -> i64:
    y = year
    if month <= 2:
        y = y - 1
    era = y / 400
    if y < 0 && y % 400 != 0:
        era = era - 1
    yoe = y - era * 400
    m = month
    if m > 2:
        m = m - 3
    else:
        m = m + 9
    doy = (153 * m + 2) / 5 + day - 1
    doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
    return era * 146097 + doe - 719468

fn date_serial(iso: str) -> i64:
    y = i64(parse_int(substr(iso, 0, 4)))
    m = i64(parse_int(substr(iso, 5, 2)))
    d = i64(parse_int(substr(iso, 8, 2)))
    return days_from_civil(y, m, d)

fn days_between(a: str, b: str) -> i64:
    ia = parse_date(a)
    ib = parse_date(b)
    if ia == "" || ib == "":
        return 0
    return date_serial(ib) - date_serial(ia)

fn is_valid_iso(s: str) -> bool:
    t = trim(s)
    if len(t) != 10:
        return false
    if char_at(t, 4) != "-" || char_at(t, 7) != "-":
        return false
    y = parse_int(substr(t, 0, 4))
    m = parse_int(substr(t, 5, 2))
    d = parse_int(substr(t, 8, 2))
    return make_iso(y, m, d) == t

fn day_of_year(iso: str) -> i32:
    if !is_valid_iso(iso):
        return 0
    y = parse_int(substr(iso, 0, 4))
    m = parse_int(substr(iso, 5, 2))
    d = parse_int(substr(iso, 8, 2))
    total = 0
    for mm in 1..m:
        total += days_in_month(y, mm)
    return total + d

fn weekday_iso(iso: str) -> i32:
    if !is_valid_iso(iso):
        return -1
    w = i32((date_serial(iso) + i64(4)) % i64(7))
    if w < 0:
        w += 7
    return w

fn add_days_iso(iso: str, days: i32) -> str:
    if !is_valid_iso(iso):
        return ""
    y = parse_int(substr(iso, 0, 4))
    m = parse_int(substr(iso, 5, 2))
    d = parse_int(substr(iso, 8, 2))
    n = days
    while n > 0:
        d += 1
        if d > days_in_month(y, m):
            d = 1
            m += 1
            if m > 12:
                m = 1
                y += 1
        n -= 1
    while n < 0:
        d -= 1
        if d < 1:
            m -= 1
            if m < 1:
                m = 12
                y -= 1
            d = days_in_month(y, m)
        n += 1
    return make_iso(y, m, d)

fn next_day(iso: str) -> str:
    return add_days_iso(iso, 1)

fn previous_day(iso: str) -> str:
    return add_days_iso(iso, -1)

fn quarter_of(iso: str) -> i32:
    if !is_valid_iso(iso):
        return 0
    m = parse_int(substr(iso, 5, 2))
    return (m - 1) / 3 + 1

fn format_numeric(iso: str, sep: str) -> str:
    if !is_valid_iso(iso):
        return ""
    return replace(iso, "-", sep)

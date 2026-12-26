// cs_datetime - calendar helpers
// Ported subset of .NET DateTime calendar methods.

fn is_leap_year(year: i32) -> bool:
    if year % 400 == 0:
        return true
    if year % 100 == 0:
        return false
    return year % 4 == 0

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

fn days_in_year(year: i32) -> i32:
    if is_leap_year(year):
        return 366
    return 365

fn day_of_year(year: i32, month: i32, day: i32) -> i32:
    if month < 1 || month > 12 || day < 1 || day > days_in_month(year, month):
        return 0
    total = 0
    m = 1
    while m < month:
        total += days_in_month(year, m)
        m += 1
    return total + day

fn weekday_name(weekday: i32) -> str:
    if weekday == 0:
        return "Sunday"
    if weekday == 1:
        return "Monday"
    if weekday == 2:
        return "Tuesday"
    if weekday == 3:
        return "Wednesday"
    if weekday == 4:
        return "Thursday"
    if weekday == 5:
        return "Friday"
    if weekday == 6:
        return "Saturday"
    return ""

fn month_name(month: i32) -> str:
    if month == 1:
        return "January"
    if month == 2:
        return "February"
    if month == 3:
        return "March"
    if month == 4:
        return "April"
    if month == 5:
        return "May"
    if month == 6:
        return "June"
    if month == 7:
        return "July"
    if month == 8:
        return "August"
    if month == 9:
        return "September"
    if month == 10:
        return "October"
    if month == 11:
        return "November"
    if month == 12:
        return "December"
    return ""

fn _jdn(year: i32, month: i32, day: i32) -> i64:
    a = (14 - month) / 12
    y2 = year + 4800 - a
    m2 = month + 12 * a - 3
    return i64(day) + i64((153 * m2 + 2) / 5) + i64(365 * y2) + i64(y2 / 4) - i64(y2 / 100) + i64(y2 / 400) - 32045

fn is_valid_date(year: i32, month: i32, day: i32) -> bool:
    if month < 1 || month > 12:
        return false
    if day < 1 || day > days_in_month(year, month):
        return false
    return true

fn days_between(year1: i32, month1: i32, day1: i32, year2: i32, month2: i32, day2: i32) -> i32:
    if !is_valid_date(year1, month1, day1) || !is_valid_date(year2, month2, day2):
        return 0
    return i32(_jdn(year2, month2, day2) - _jdn(year1, month1, day1))

fn iso_weekday(year: i32, month: i32, day: i32) -> i32:
    if !is_valid_date(year, month, day):
        return -1
    diff = _jdn(year, month, day) - _jdn(2024, 1, 1)
    w = diff % 7
    if w < 0:
        w += 7
    wd = (i32(w) + 1) % 7
    if wd == 0:
        return 7
    return wd

fn is_weekend(year: i32, month: i32, day: i32) -> bool:
    wd = iso_weekday(year, month, day)
    if wd < 0:
        return false
    return wd == 6 || wd == 7

fn quarter_of_month(month: i32) -> i32:
    if month < 1 || month > 12:
        return 0
    return (month - 1) / 3 + 1

fn month_short_name(month: i32) -> str:
    if month == 1:
        return "Jan"
    if month == 2:
        return "Feb"
    if month == 3:
        return "Mar"
    if month == 4:
        return "Apr"
    if month == 5:
        return "May"
    if month == 6:
        return "Jun"
    if month == 7:
        return "Jul"
    if month == 8:
        return "Aug"
    if month == 9:
        return "Sep"
    if month == 10:
        return "Oct"
    if month == 11:
        return "Nov"
    if month == 12:
        return "Dec"
    return ""

fn weekday_short_name(weekday: i32) -> str:
    if weekday == 0:
        return "Sun"
    if weekday == 1:
        return "Mon"
    if weekday == 2:
        return "Tue"
    if weekday == 3:
        return "Wed"
    if weekday == 4:
        return "Thu"
    if weekday == 5:
        return "Fri"
    if weekday == 6:
        return "Sat"
    return ""

fn _pad2(n: i32) -> str:
    if n < 10:
        return "0" + str(n)
    return str(n)

fn format_date(year: i32, month: i32, day: i32, style: str) -> str:
    if !is_valid_date(year, month, day):
        return ""
    s = lower(trim(style))
    if s == "iso":
        return str(year) + "-" + _pad2(month) + "-" + _pad2(day)
    if s == "us":
        return _pad2(month) + "/" + _pad2(day) + "/" + str(year)
    if s == "eu":
        return _pad2(day) + "/" + _pad2(month) + "/" + str(year)
    if s == "long":
        return month_name(month) + " " + str(day) + ", " + str(year)
    return ""

fn season_of_month(month: i32) -> str:
    if month < 1 || month > 12:
        return ""
    if month == 12 || month <= 2:
        return "Winter"
    if month <= 5:
        return "Spring"
    if month <= 8:
        return "Summer"
    return "Autumn"

// calendar - calendar arithmetic helpers
// Ported subset of Python's calendar library.

fn leap(year: i32) -> bool:
    if year % 400 == 0:
        return true
    if year % 100 == 0:
        return false
    return year % 4 == 0

fn days_in_month(year: i32, month: i32) -> i32:
    if month < 1 || month > 12:
        return 0
    if month == 2:
        if leap(year):
            return 29
        return 28
    if month == 4 || month == 6 || month == 9 || month == 11:
        return 30
    return 31

fn days_in_year(year: i32) -> i32:
    if leap(year):
        return 366
    return 365

// weekday: Monday is 0, Sunday is 6.
fn weekday(year: i32, month: i32, day: i32) -> i32:
    if month < 1 || month > 12 || day < 1 || day > days_in_month(year, month):
        return -1
    y = year
    if month < 3:
        y -= 1
    mm = month
    if month < 3:
        mm += 12
    k = y % 100
    j = y / 100
    h = (day + (13 * (mm + 1)) / 5 + k + k / 4 + j / 4 + 5 * j) % 7
    // h: 0 = Saturday, 1 = Sunday, 2 = Monday, ...
    return (h + 5) % 7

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

fn _comma_item(list: str, index: i32) -> str:
    cur = 0
    start = 0
    for i in 0..=len(list):
        if i == len(list) || char_at(list, i) == ",":
            if cur == index:
                return substr(list, start, i - start)
            cur += 1
            start = i + 1
    return ""

fn month_short(month: i32) -> str:
    if month < 1 || month > 12:
        return ""
    return _comma_item("Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec", month - 1)

fn weekday_name(d: i32) -> str:
    if d < 0 || d > 6:
        return ""
    return _comma_item("Monday,Tuesday,Wednesday,Thursday,Friday,Saturday,Sunday", d)

fn day_name(year: i32, month: i32, day: i32) -> str:
    w = weekday(year, month, day)
    if w < 0:
        return ""
    return weekday_name(w)

fn day_of_year(year: i32, month: i32, day: i32) -> i32:
    if month < 1 || month > 12 || day < 1 || day > days_in_month(year, month):
        return -1
    total = day
    for m in 1..month:
        total += days_in_month(year, m)
    return total

fn days_remaining(year: i32, month: i32, day: i32) -> i32:
    doy = day_of_year(year, month, day)
    if doy < 0:
        return -1
    return days_in_year(year) - doy

fn _pad_num(n: i32, width: i32) -> str:
    s = str(n)
    while len(s) < width:
        s = "0" + s
    return s

fn date_text(year: i32, month: i32, day: i32) -> str:
    if month < 1 || month > 12 || day < 1 || day > days_in_month(year, month):
        return ""
    return _pad_num(year, 4) + "-" + _pad_num(month, 2) + "-" + _pad_num(day, 2)

fn quarter(month: i32) -> i32:
    if month < 1 || month > 12:
        return 0
    return (month - 1) / 3 + 1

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

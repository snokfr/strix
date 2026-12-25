// business_calendar - weekday business-day counting and stepping helpers
// Ported subset of Python's business_calendar library.

fn weekday_from_date(year: i32, month: i32, day: i32) -> i32:
    if month < 1 || month > 12 {
        return -1
    }
    y = year
    if month < 3 {
        y -= 1
    }
    t = 0
    switch month {
        case 1, 10 {
            t = 0
        }
        case 2, 3, 11 {
            t = 3
        }
        case 4, 7 {
            t = 6
        }
        case 5 {
            t = 1
        }
        case 6 {
            t = 4
        }
        case 8 {
            t = 2
        }
        case 9, 12 {
            t = 5
        }
    }
    w = (y + y / 4 - y / 100 + y / 400 + t + day) % 7
    if w < 0 {
        w += 7
    }
    return w

fn is_business_day(year: i32, month: i32, day: i32) -> bool:
    w = weekday_from_date(year, month, day)
    return w >= 1 && w <= 5

fn normalize_weekday(w: i32) -> i32:
    r = w % 7
    if r < 0 {
        r += 7
    }
    return r

fn add_business_days(weekday: i32, days: i32) -> i32:
    w = normalize_weekday(weekday)
    if days == 0 {
        return w
    }
    move = 1
    left = days
    if days < 0 {
        move = -1
        left = -days
    }
    while left > 0 {
        w = normalize_weekday(w + move)
        if w >= 1 && w <= 5 {
            left -= 1
        }
    }
    return w

fn business_days_between(start_weekday: i32, days: i32) -> i32:
    if days <= 0 {
        return 0
    }
    w = normalize_weekday(start_weekday)
    count = 0
    for i in 0..days {
        d = (w + i) % 7
        if d >= 1 && d <= 5 {
            count += 1
        }
    }
    return count

fn next_business_weekday(weekday: i32) -> i32:
    w = normalize_weekday(weekday)
    for i in 0..7 {
        w = (w + 1) % 7
        if w >= 1 && w <= 5 {
            return w
        }
    }
    return w

fn previous_business_weekday(weekday: i32) -> i32:
    w = normalize_weekday(weekday)
    for i in 0..7 {
        w = normalize_weekday(w - 1)
        if w >= 1 && w <= 5 {
            return w
        }
    }
    return w

fn business_days_in_year(year: i32) -> i32:
    total = 365
    if year % 400 == 0 {
        total = 366
    } elif year % 100 == 0 {
        total = 365
    } elif year % 4 == 0 {
        total = 366
    }
    w = weekday_from_date(year, 1, 1)
    count = (total / 7) * 5
    extra = total % 7
    for i in 0..extra {
        d = (w + i) % 7
        if d >= 1 && d <= 5 {
            count += 1
        }
    }
    return count

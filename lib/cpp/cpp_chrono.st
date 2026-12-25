// cpp_chrono - calendar checks and duration conversions
// Ported subset of C++ <chrono>.

fn leap_year(y: i32) -> bool:
    return (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

fn days_in_month(y: i32, m: i32) -> i32:
    if m < 1 || m > 12:
        return 0
    if m == 2:
        if leap_year(y):
            return 29
        return 28
    if m == 4 || m == 6 || m == 9 || m == 11:
        return 30
    return 31

fn day_of_year(y: i32, m: i32, d: i32) -> i32:
    if m < 1 || m > 12 || d < 1 || d > days_in_month(y, m):
        return 0
    total = d
    for mm in 1..m:
        total += days_in_month(y, mm)
    return total

fn hours_to_ms(h: i64) -> i64:
    return h * 3600000

fn seconds_to_ms(s: i64) -> i64:
    return s * 1000

fn ms_to_seconds(ms: i64) -> i32:
    return i32(ms / 1000)

// cs_decimal - money rounding helpers
// Ported subset of .NET System.Decimal money arithmetic.

fn round_to_cents(value: f64) -> i64:
    if value >= 0.0:
        return i64(floor(value * 100.0 + 0.5))
    return -i64(floor(-value * 100.0 + 0.5))

fn dollars_to_cents(dollars: f64) -> i64:
    return round_to_cents(dollars)

fn cents_to_dollars(cents: i64) -> f64:
    return f64(cents) / 100.0

fn percent_of(cents: i64, percent: i32) -> i64:
    raw = cents * i64(percent)
    if raw >= 0:
        return (raw + 50) / 100
    return -((-raw + 50) / 100)

fn apply_percent(cents: i64, percent: i32) -> i64:
    return cents + percent_of(cents, percent)

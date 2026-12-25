// decimal - money and fixed-place decimal helpers
// Ported subset of Python's decimal library.

fn round_places(x: f64, places: i32) -> f64:
    if places <= 0:
        return round(x)
    factor = 1.0
    for i in 0..places:
        factor = factor * 10.0
    return round(x * factor) / factor

fn to_cents(amount: f64) -> i64:
    return i64(round(amount * 100.0))

fn from_cents(cents: i64) -> f64:
    return f64(cents) / 100.0

fn add_cents(a: i64, b: i64) -> i64:
    return a + b

fn percent_of(amount: f64, rate: f64) -> f64:
    return amount * rate / 100.0

fn apply_discount(amount: f64, percent: f64) -> f64:
    return amount - percent_of(amount, percent)

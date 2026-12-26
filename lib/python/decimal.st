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

fn sub_cents(a: i64, b: i64) -> i64:
    return a - b

fn tax_cents(cents: i64, rate_percent: f64) -> i64:
    return i64(round(f64(cents) * rate_percent / 100.0))

fn with_tax_cents(cents: i64, rate_percent: f64) -> i64:
    return cents + tax_cents(cents, rate_percent)

fn cents_to_text(cents: i64) -> str:
    neg = false
    v: i64 = cents
    if v < 0:
        neg = true
        v = -v
    whole = v / 100
    frac = v % 100
    digits = "0123456789"
    f = char_at(digits, i32(frac / 10)) + char_at(digits, i32(frac % 10))
    s = str(whole) + "." + f
    if neg:
        return "-" + s
    return s

fn scale_cents(cents: i64, numerator: i64, denominator: i64) -> i64:
    if denominator == 0:
        return 0
    return i64(round(f64(cents) * f64(numerator) / f64(denominator)))

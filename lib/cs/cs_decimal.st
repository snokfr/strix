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

fn add_money(a: i64, b: i64) -> i64:
    return a + b

fn sub_money(a: i64, b: i64) -> i64:
    return a - b

fn compare_money(a: i64, b: i64) -> i32:
    if a < b:
        return -1
    if a > b:
        return 1
    return 0

fn multiply_money(cents: i64, factor: f64) -> i64:
    return round_to_cents(cents_to_dollars(cents) * factor)

fn split_money(cents: i64, parts: i32) -> str:
    if parts <= 0:
        return ""
    base = cents / i64(parts)
    rem = cents % i64(parts)
    out = ""
    for i in 0..parts:
        share = base
        if rem > 0 && i64(i) < rem:
            share += 1
        elif rem < 0 && i64(i) < 0 - rem:
            share -= 1
        if i > 0:
            out = out + ","
        out = out + str(share)
    return out

fn format_money(cents: i64) -> str:
    return format_currency(cents, "$")

fn format_currency(cents: i64, symbol: str) -> str:
    sym = symbol
    if sym == "":
        sym = "$"
    neg = cents < 0
    x = cents
    if neg:
        x = -x
    dollars = x / 100
    c = i32(x % 100)
    frac = str(c)
    if c < 10:
        frac = "0" + frac
    sign = ""
    if neg:
        sign = "-"
    return sign + sym + str(dollars) + "." + frac

fn tax_amount(cents: i64, rate_percent: f64) -> i64:
    return round_to_cents(cents_to_dollars(cents) * rate_percent / 100.0)

fn discount_price(cents: i64, percent: i32) -> i64:
    return apply_percent(cents, -percent)

fn apply_percent(cents: i64, percent: i32) -> i64:
    return cents + percent_of(cents, percent)

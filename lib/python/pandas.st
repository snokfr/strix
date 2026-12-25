// pandas - column statistics helpers for single values
// Ported subset of the pandas package.

fn mean_growth(a: f64, b: f64) -> f64:
    if a == 0.0:
        return 0.0
    return (b - a) / a

fn percentage_change(a: f64, b: f64) -> f64:
    return mean_growth(a, b) * 100.0

fn weighted_mean2(a: f64, b: f64, wa: f64, wb: f64) -> f64:
    total = wa + wb
    if total == 0.0:
        return 0.0
    return (a * wa + b * wb) / total

fn rolling_mean3(a: f64, b: f64, c: f64) -> f64:
    return (a + b + c) / 3.0

fn rank_value(value: f64, lo: f64, hi: f64) -> f64:
    if hi <= lo:
        return 0.0
    if value <= lo:
        return 0.0
    if value >= hi:
        return 1.0
    return (value - lo) / (hi - lo)

fn is_na_marker(text: str) -> bool:
    t = lower(trim(text))
    return t == "" || t == "na" || t == "nan" || t == "null" || t == "none" || t == "-" || t == "n/a"

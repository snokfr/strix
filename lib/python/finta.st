// finta - momentum, range and channel indicators
// Ported subset of Python's finta library.

fn sma(price_sum: f64, count: i32) -> f64:
    if count <= 0:
        return 0.0
    return price_sum / f64(count)

fn ema(previous: f64, price: f64, period: i32) -> f64:
    if period <= 0:
        return price
    k = 2.0 / (f64(period) + 1.0)
    return price * k + previous * (1.0 - k)

fn roc(price: f64, price_ago: f64) -> f64:
    if price_ago == 0.0:
        return 0.0
    return (price - price_ago) / price_ago * 100.0

fn rsi(avg_gain: f64, avg_loss: f64) -> f64:
    if avg_loss == 0.0:
        if avg_gain == 0.0:
            return 50.0
        return 100.0
    rs = avg_gain / avg_loss
    return 100.0 - 100.0 / (1.0 + rs)

fn true_range(high: f64, low: f64, prev_close: f64) -> f64:
    a = high - low
    b = abs(high - prev_close)
    c = abs(low - prev_close)
    return max(a, max(b, c))

fn typical_price(high: f64, low: f64, close: f64) -> f64:
    return (high + low + close) / 3.0

fn bollinger_band(middle: f64, std_dev: f64, mult: f64, is_upper: bool) -> f64:
    if is_upper:
        return middle + std_dev * mult
    return middle - std_dev * mult

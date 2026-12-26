// ta - moving averages and momentum helpers
// Ported subset of Python's ta library.

fn sma(sum: f64, n: i32) -> f64:
    if n <= 0:
        return 0.0
    return sum / f64(n)

fn ema(prev: f64, price: f64, period: i32) -> f64:
    if period <= 0:
        return price
    alpha = 2.0 / (f64(period) + 1.0)
    return prev + alpha * (price - prev)

fn macd(fast_ema: f64, slow_ema: f64) -> f64:
    return fast_ema - slow_ema

fn momentum(price: f64, price_n_ago: f64) -> f64:
    return price - price_n_ago

fn roc(price: f64, price_n_ago: f64) -> f64:
    if price_n_ago == 0.0:
        return 0.0
    return (price - price_n_ago) / price_n_ago * 100.0

fn rsi(avg_gain: f64, avg_loss: f64) -> f64:
    if avg_loss == 0.0:
        if avg_gain == 0.0:
            return 50.0
        return 100.0
    return 100.0 - 100.0 / (1.0 + avg_gain / avg_loss)

fn stoch(close: f64, low: f64, high: f64) -> f64:
    if high == low:
        return 50.0
    return (close - low) / (high - low) * 100.0

fn atr(tr_sum: f64, period: i32) -> f64:
    if period <= 0:
        return 0.0
    return tr_sum / f64(period)

fn dema(ema1: f64, ema2: f64) -> f64:
    return 2.0 * ema1 - ema2

fn tema(ema1: f64, ema2: f64, ema3: f64) -> f64:
    return 3.0 * ema1 - 3.0 * ema2 + ema3

fn cci(tp: f64, sma_tp: f64, mean_dev: f64) -> f64:
    if mean_dev == 0.0:
        return 0.0
    return (tp - sma_tp) / (0.015 * mean_dev)

fn volatility_percent(high: f64, low: f64, close: f64) -> f64:
    if close == 0.0:
        return 0.0
    return (high - low) / close * 100.0

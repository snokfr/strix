// mibian - Black-Scholes option prices and deltas
// Ported subset of Python's mibian library.
// The normal CDF uses the Abramowitz-Stegun 7.1.26 approximation.

fn norm_cdf(x: f64) -> f64:
    a = abs(x)
    t = 1.0 / (1.0 + 0.2316419 * a)
    poly = 0.319381530 + t * (-0.356563782 + t * (1.781477937 + t * (-1.821255978 + t * 1.330274429)))
    pdf = exp(-0.5 * a * a) / sqrt(2.0 * 3.141592653589793)
    tail = pdf * t * poly
    if x >= 0.0:
        return 1.0 - tail
    return tail

fn d1(spot: f64, strike: f64, rate: f64, vol: f64, years: f64) -> f64:
    if spot <= 0.0 || strike <= 0.0 || vol <= 0.0 || years <= 0.0:
        return 0.0
    a = log(spot / strike) + (rate + 0.5 * vol * vol) * years
    return a / (vol * sqrt(years))

fn call_price(spot: f64, strike: f64, rate: f64, vol: f64, years: f64) -> f64:
    if years <= 0.0:
        d = spot - strike
        if d > 0.0:
            return d
        return 0.0
    x = d1(spot, strike, rate, vol, years)
    y = x - vol * sqrt(years)
    return spot * norm_cdf(x) - strike * exp(-rate * years) * norm_cdf(y)

fn put_price(spot: f64, strike: f64, rate: f64, vol: f64, years: f64) -> f64:
    if years <= 0.0:
        d = strike - spot
        if d > 0.0:
            return d
        return 0.0
    x = d1(spot, strike, rate, vol, years)
    y = x - vol * sqrt(years)
    return strike * exp(-rate * years) * norm_cdf(-y) - spot * norm_cdf(-x)

fn call_delta(spot: f64, strike: f64, rate: f64, vol: f64, years: f64) -> f64:
    if years <= 0.0 || vol <= 0.0:
        if spot > strike:
            return 1.0
        return 0.0
    return norm_cdf(d1(spot, strike, rate, vol, years))

fn put_delta(spot: f64, strike: f64, rate: f64, vol: f64, years: f64) -> f64:
    if years <= 0.0 || vol <= 0.0:
        if spot < strike:
            return -1.0
        return 0.0
    return norm_cdf(d1(spot, strike, rate, vol, years)) - 1.0

fn _norm_pdf(x: f64) -> f64:
    return exp(-0.5 * x * x) / sqrt(2.0 * 3.141592653589793)

fn intrinsic_call(spot: f64, strike: f64) -> f64:
    d = spot - strike
    if d > 0.0:
        return d
    return 0.0

fn intrinsic_put(spot: f64, strike: f64) -> f64:
    d = strike - spot
    if d > 0.0:
        return d
    return 0.0

fn put_call_parity_call(put_price: f64, spot: f64, strike: f64, rate: f64, years: f64) -> f64:
    return put_price + spot - strike * exp(-rate * years)

fn put_call_parity_put(call_price: f64, spot: f64, strike: f64, rate: f64, years: f64) -> f64:
    return call_price - spot + strike * exp(-rate * years)

fn call_gamma(spot: f64, strike: f64, rate: f64, vol: f64, years: f64) -> f64:
    if spot <= 0.0 || strike <= 0.0 || vol <= 0.0 || years <= 0.0:
        return 0.0
    x = d1(spot, strike, rate, vol, years)
    return _norm_pdf(x) / (spot * vol * sqrt(years))

fn call_vega(spot: f64, strike: f64, rate: f64, vol: f64, years: f64) -> f64:
    if spot <= 0.0 || strike <= 0.0 || vol <= 0.0 || years <= 0.0:
        return 0.0
    x = d1(spot, strike, rate, vol, years)
    return spot * _norm_pdf(x) * sqrt(years)

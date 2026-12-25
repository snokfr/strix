// numpy_financial - time value of money formulas
// Ported subset of the numpy_financial package.

fn fv(rate: f64, nper: i32, pmt: f64, pvval: f64) -> f64:
    if rate == 0.0:
        return pvval + pmt * f64(nper)
    growth = pow(1.0 + rate, f64(nper))
    return pvval * growth + pmt * (growth - 1.0) / rate

fn pv(rate: f64, nper: i32, pmt: f64, fvval: f64) -> f64:
    if rate == 0.0:
        return -(fvval + pmt * f64(nper))
    growth = pow(1.0 + rate, f64(nper))
    return -(fvval + pmt * (growth - 1.0) / rate) / growth

fn pmt(rate: f64, nper: i32, pvval: f64) -> f64:
    if nper <= 0:
        return 0.0
    if rate == 0.0:
        return -pvval / f64(nper)
    return -pvval * rate / (1.0 - pow(1.0 + rate, -f64(nper)))

fn nper(rate: f64, payment: f64, pvval: f64) -> f64:
    if payment == 0.0:
        return 0.0
    if rate == 0.0:
        return -pvval / payment
    ratio = (payment - rate * pvval) / payment
    if ratio <= 0.0:
        return 0.0
    return log(ratio) / log(1.0 + rate)

fn compound_interest(principal: f64, rate: f64, periods: i32) -> f64:
    return principal * pow(1.0 + rate, f64(periods))

fn effective_rate(annual_rate: f64, compounds: i32) -> f64:
    if compounds <= 0:
        return 0.0
    c = f64(compounds)
    return pow(1.0 + annual_rate / c, c) - 1.0

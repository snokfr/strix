// pyfinance - return, growth and risk measures for simple investments
// Ported subset of Python's pyfinance library.

fn simple_return(start_value: f64, end_value: f64) -> f64:
    if start_value == 0.0:
        return 0.0
    return (end_value - start_value) / start_value

fn log_return(start_value: f64, end_value: f64) -> f64:
    if start_value <= 0.0 || end_value <= 0.0:
        return 0.0
    return log(end_value / start_value)

fn cagr(start_value: f64, end_value: f64, years: f64) -> f64:
    if start_value <= 0.0 || years <= 0.0:
        return 0.0
    ratio = end_value / start_value
    if ratio <= 0.0:
        return 0.0
    return pow(ratio, 1.0 / years) - 1.0

fn real_return(nominal: f64, inflation: f64) -> f64:
    den = 1.0 + inflation
    if den == 0.0:
        return 0.0
    return (1.0 + nominal) / den - 1.0

fn risk_premium(asset_return: f64, risk_free: f64) -> f64:
    return asset_return - risk_free

fn sharpe_ratio(mean_return: f64, risk_free: f64, std_dev: f64) -> f64:
    if std_dev == 0.0:
        return 0.0
    return (mean_return - risk_free) / std_dev

fn compound_value(principal: f64, rate: f64, periods: i32) -> f64:
    if periods < 0:
        return principal
    return principal * pow(1.0 + rate, f64(periods))

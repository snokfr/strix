// empyrical - common performance and drawdown metrics
// Ported subset of Python's empyrical library.

fn total_return(initial: f64, final: f64) -> f64:
    if initial == 0.0:
        return 0.0
    return (final - initial) / initial

fn annual_return(total: f64, periods_per_year: i32) -> f64:
    if periods_per_year <= 0:
        return 0.0
    return pow(1.0 + total, f64(periods_per_year)) - 1.0

fn annual_volatility(period_volatility: f64, periods_per_year: i32) -> f64:
    if periods_per_year <= 0:
        return 0.0
    return period_volatility * sqrt(f64(periods_per_year))

fn sharpe_ratio(mean_return: f64, risk_free: f64, volatility: f64) -> f64:
    if volatility == 0.0:
        return 0.0
    return (mean_return - risk_free) / volatility

fn sortino_ratio(mean_return: f64, target: f64, downside_vol: f64) -> f64:
    if downside_vol == 0.0:
        return 0.0
    return (mean_return - target) / downside_vol

fn max_drawdown(peak: f64, trough: f64) -> f64:
    if peak <= 0.0:
        return 0.0
    return (trough - peak) / peak

fn calmar_ratio(annual: f64, max_dd: f64) -> f64:
    if max_dd == 0.0:
        return 0.0
    if max_dd < 0.0:
        max_dd = -max_dd
    return annual / max_dd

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

// omega_ratio compares return above a threshold with the shortfall below it.
fn omega_ratio(gain: f64, loss: f64, threshold: f64) -> f64:
    denom = abs(loss - threshold)
    if denom == 0.0:
        return 0.0
    return (gain - threshold) / denom

fn information_ratio(active_return: f64, tracking_error: f64) -> f64:
    if tracking_error == 0.0:
        return 0.0
    return active_return / tracking_error

fn treynor_ratio(portfolio_return: f64, risk_free: f64, beta_value: f64) -> f64:
    if beta_value == 0.0:
        return 0.0
    return (portfolio_return - risk_free) / beta_value

fn alpha(portfolio_return: f64, benchmark_return: f64, beta_value: f64, risk_free: f64) -> f64:
    return portfolio_return - (risk_free + beta_value * (benchmark_return - risk_free))

fn beta(covariance: f64, benchmark_variance: f64) -> f64:
    if benchmark_variance == 0.0:
        return 0.0
    return covariance / benchmark_variance

fn cagr(initial: f64, final: f64, years: f64) -> f64:
    if initial <= 0.0 || final <= 0.0 || years <= 0.0:
        return 0.0
    return pow(final / initial, 1.0 / years) - 1.0

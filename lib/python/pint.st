// pint - common unit conversions
// Ported subset of the pint package.

fn c_to_f(c: f64) -> f64:
    return c * 9.0 / 5.0 + 32.0

fn f_to_c(f: f64) -> f64:
    return (f - 32.0) * 5.0 / 9.0

fn km_to_miles(km: f64) -> f64:
    return km * 0.621371

fn miles_to_km(mi: f64) -> f64:
    return mi / 0.621371

fn kg_to_pounds(kg: f64) -> f64:
    return kg * 2.2046226218

fn pounds_to_kg(lb: f64) -> f64:
    return lb / 2.2046226218

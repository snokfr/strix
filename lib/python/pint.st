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

fn meters_to_feet(m: f64) -> f64:
    return m / 0.3048

fn feet_to_meters(ft: f64) -> f64:
    return ft * 0.3048

fn liters_to_gallons(l: f64) -> f64:
    return l / 3.785411784

fn gallons_to_liters(g: f64) -> f64:
    return g * 3.785411784

fn c_to_k(c: f64) -> f64:
    return c + 273.15

fn k_to_c(k: f64) -> f64:
    return k - 273.15

fn mps_to_kph(mps: f64) -> f64:
    return mps * 3.6

fn kph_to_mps(kph: f64) -> f64:
    return kph / 3.6

fn grams_to_ounces(g: f64) -> f64:
    return g / 28.349523125

fn ounces_to_grams(oz: f64) -> f64:
    return oz * 28.349523125

fn normalize_angle(deg: f64) -> f64:
    return deg - floor(deg / 360.0) * 360.0

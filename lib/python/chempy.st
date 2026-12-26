// chempy - molar mass, solution and ideal gas calculations
// Ported subset of Python's chempy library.

fn add_mass(total: f64, count: i32, atom_mass: f64) -> f64:
    if count <= 0:
        return total
    return total + f64(count) * atom_mass

fn moles(mass: f64, molar_mass: f64) -> f64:
    if molar_mass <= 0.0:
        return 0.0
    return mass / molar_mass

fn mass(moles_value: f64, molar_mass: f64) -> f64:
    if moles_value <= 0.0 || molar_mass <= 0.0:
        return 0.0
    return moles_value * molar_mass

fn concentration(moles_value: f64, volume_liters: f64) -> f64:
    if volume_liters <= 0.0:
        return 0.0
    return moles_value / volume_liters

fn dilution(c1: f64, v1: f64, v2: f64) -> f64:
    if v2 <= 0.0:
        return 0.0
    return c1 * v1 / v2

fn ideal_gas_pressure(moles_value: f64, kelvin: f64, liters: f64) -> f64:
    // R = 0.082057 L*atm/(mol*K)
    if liters <= 0.0:
        return 0.0
    return moles_value * 0.082057 * kelvin / liters

fn ideal_gas_volume(moles_value: f64, kelvin: f64, atm: f64) -> f64:
    if atm <= 0.0:
        return 0.0
    return moles_value * 0.082057 * kelvin / atm

fn dilution_volume(c1: f64, v1: f64, c2: f64) -> f64:
    if c2 <= 0.0:
        return 0.0
    return c1 * v1 / c2

fn ph_from_h(h: f64) -> f64:
    if h <= 0.0:
        return 0.0
    return 0.0 - log10(h)

fn h_from_ph(ph: f64) -> f64:
    return pow(10.0, 0.0 - ph)

fn percent_yield(actual: f64, theoretical: f64) -> f64:
    if theoretical <= 0.0:
        return 0.0
    return actual * 100.0 / theoretical

fn boyle_pressure(p1: f64, v1: f64, v2: f64) -> f64:
    if v2 <= 0.0:
        return 0.0
    return p1 * v1 / v2

fn charles_volume(v1: f64, t1: f64, t2: f64) -> f64:
    if t1 <= 0.0:
        return 0.0
    return v1 * t2 / t1

fn celsius_to_kelvin(c: f64) -> f64:
    return c + 273.15

fn kelvin_to_celsius(k: f64) -> f64:
    return k - 273.15

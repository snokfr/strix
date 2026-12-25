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

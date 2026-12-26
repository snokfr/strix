// quantities - common length, mass, temperature, and volume conversions
// Ported subset of Python's quantities library.

fn km_to_miles(x: f64) -> f64:
    return x * 0.621371192237334

fn miles_to_km(x: f64) -> f64:
    return x * 1.609344

fn kg_to_pounds(x: f64) -> f64:
    return x * 2.2046226218487757

fn pounds_to_kg(x: f64) -> f64:
    return x * 0.45359237

fn celsius_to_fahrenheit(x: f64) -> f64:
    return x * 9.0 / 5.0 + 32.0

fn fahrenheit_to_celsius(x: f64) -> f64:
    return (x - 32.0) * 5.0 / 9.0

fn liters_to_gallons(x: f64) -> f64:
    return x * 0.2641720523581484

fn meters_to_feet(x: f64) -> f64:
    return x * 3.280839895013123

fn feet_to_meters(x: f64) -> f64:
    return x * 0.3048

fn grams_to_ounces(x: f64) -> f64:
    return x * 0.03527396194958041

fn ounces_to_grams(x: f64) -> f64:
    return x * 28.349523125

fn kg_to_grams(x: f64) -> f64:
    return x * 1000.0

fn grams_to_kg(x: f64) -> f64:
    return x / 1000.0

fn celsius_to_kelvin(x: f64) -> f64:
    return x + 273.15

fn kelvin_to_celsius(x: f64) -> f64:
    return x - 273.15

fn liters_to_milliliters(x: f64) -> f64:
    return x * 1000.0

fn milliliters_to_liters(x: f64) -> f64:
    return x / 1000.0

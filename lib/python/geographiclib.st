// geographiclib - WGS84 constants and distance unit helpers
// Ported subset of Python's geographiclib library.
use geopy

fn equatorial_radius_km() -> f64:
    return 6378.137

fn polar_radius_km() -> f64:
    return 6356.752314245

fn flattening() -> f64:
    return 0.0033528106647474805

fn distance_km(lat1: f64, lon1: f64, lat2: f64, lon2: f64) -> f64:
    return geopy.haversine_km(lat1, lon1, lat2, lon2)

fn km_to_miles(km: f64) -> f64:
    return km * 0.621371192237334

fn miles_to_km(miles: f64) -> f64:
    return miles * 1.609344

fn meters_to_feet(meters: f64) -> f64:
    return meters * 3.280839895013123

fn feet_to_meters(feet: f64) -> f64:
    return feet * 0.3048

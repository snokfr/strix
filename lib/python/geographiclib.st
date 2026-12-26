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

fn km_to_nautical_miles(km: f64) -> f64:
    return km / 1.852

fn nautical_miles_to_km(nm: f64) -> f64:
    return nm * 1.852

fn meters_to_km(meters: f64) -> f64:
    return meters / 1000.0

fn km_to_meters(km: f64) -> f64:
    return km * 1000.0

fn is_valid_latitude(lat: f64) -> bool:
    return lat >= -90.0 && lat <= 90.0

fn is_valid_longitude(lon: f64) -> bool:
    return lon >= -180.0 && lon <= 180.0

fn bearing_deg(lat1: f64, lon1: f64, lat2: f64, lon2: f64) -> f64:
    p1 = radians(lat1)
    p2 = radians(lat2)
    dl = radians(lon2 - lon1)
    y = sin(dl) * cos(p2)
    x = cos(p1) * sin(p2) - sin(p1) * cos(p2) * cos(dl)
    b = degrees(atan2(y, x))
    while b < 0.0:
        b = b + 360.0
    while b >= 360.0:
        b = b - 360.0
    return b

fn destination_lat(lat: f64, lon: f64, bearing: f64, distance_km: f64) -> f64:
    p1 = radians(lat)
    br = radians(bearing)
    ang = distance_km / 6378.137
    p2 = asin(sin(p1) * cos(ang) + cos(p1) * sin(ang) * cos(br))
    return degrees(p2)

fn destination_lon(lat: f64, lon: f64, bearing: f64, distance_km: f64) -> f64:
    p1 = radians(lat)
    l1 = radians(lon)
    br = radians(bearing)
    ang = distance_km / 6378.137
    p2 = asin(sin(p1) * cos(ang) + cos(p1) * sin(ang) * cos(br))
    dl = atan2(sin(br) * sin(ang) * cos(p1), cos(ang) - sin(p1) * sin(p2))
    l2 = degrees(l1 + dl)
    while l2 > 180.0:
        l2 = l2 - 360.0
    while l2 < -180.0:
        l2 = l2 + 360.0
    return l2

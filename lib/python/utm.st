// utm - UTM zone, latitude band, and EPSG code helpers
// Ported subset of Python's utm library.

fn zone_letter(lat: f64) -> str:
    if lat < -80.0 || lat > 84.0 {
        return ""
    }
    bands = "CDEFGHJKLMNPQRSTUVWX"
    idx = i32(floor((lat + 80.0) / 8.0))
    if idx < 0 {
        idx = 0
    }
    if idx > 19 {
        idx = 19
    }
    return char_at(bands, idx)

fn zone_for_longitude(lon: f64) -> i32:
    if lon < -180.0 || lon > 180.0 {
        return 0
    }
    z = i32(floor((lon + 180.0) / 6.0)) + 1
    if z > 60 {
        z = 60
    }
    if z < 1 {
        z = 1
    }
    return z

fn central_meridian(zone: i32) -> f64:
    if zone < 1 || zone > 60 {
        return 0.0
    }
    return f64((zone - 1) * 6 - 180 + 3)

fn hemisphere(lat: f64) -> str:
    if lat >= 0.0 {
        return "N"
    }
    return "S"

fn valid_utm(lat: f64, lon: f64) -> bool:
    if lat < -80.0 || lat > 84.0 {
        return false
    }
    return lon >= -180.0 && lon <= 180.0

fn zone_designator(lat: f64, lon: f64) -> str:
    if !valid_utm(lat, lon) {
        return ""
    }
    z = zone_for_longitude(lon)
    return str(z) + zone_letter(lat)

fn epsg_code(zone: i32, north: bool) -> i32:
    if zone < 1 || zone > 60 {
        return 0
    }
    if north {
        return 32600 + zone
    }
    return 32700 + zone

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

fn valid_zone(zone: i32) -> bool:
    return zone >= 1 && zone <= 60

fn valid_band(band: str) -> bool:
    if len(band) != 1:
        return false
    return index_of("CDEFGHJKLMNPQRSTUVWX", upper(band)) >= 0

fn band_index(lat: f64) -> i32:
    if lat < -80.0 || lat > 84.0:
        return -1
    idx = i32(floor((lat + 80.0) / 8.0))
    if idx < 0:
        idx = 0
    if idx > 19:
        idx = 19
    return idx

fn band_min_lat(band: str) -> f64:
    idx = index_of("CDEFGHJKLMNPQRSTUVWX", upper(band))
    if idx < 0:
        return 0.0
    return f64(idx * 8 - 80)

fn band_max_lat(band: str) -> f64:
    idx = index_of("CDEFGHJKLMNPQRSTUVWX", upper(band))
    if idx < 0:
        return 0.0
    if idx == 19:
        return 84.0
    return f64(idx * 8 - 72)

fn zone_from_epsg(code: i32) -> i32:
    if code >= 32601 && code <= 32660:
        return code - 32600
    if code >= 32701 && code <= 32760:
        return code - 32700
    return 0

fn is_north_epsg(code: i32) -> bool:
    return code >= 32601 && code <= 32660

fn epsg_for(lat: f64, lon: f64) -> i32:
    if !valid_utm(lat, lon):
        return 0
    z = zone_for_longitude(lon)
    return epsg_code(z, lat >= 0.0)

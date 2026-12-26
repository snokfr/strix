// geopy - latitude/longitude distance and bearing helpers
// Ported subset of Python's geopy library (spherical Earth model).

fn deg_to_rad(deg: f64) -> f64:
    return deg * 0.017453292519943295

fn rad_to_deg(rad: f64) -> f64:
    return rad * 57.29577951308232

fn atan_approx(x: f64) -> f64:
    if x < 0.0 {
        return -atan_approx(-x)
    }
    if x > 1.0 {
        return 1.5707963267948966 - atan_approx(1.0 / x)
    }
    if x > 0.414213562373095 {
        return 0.7853981633974483 + atan_approx((x - 1.0) / (x + 1.0))
    }
    x2 = x * x
    term = x
    sum = x
    n = 1
    while n < 14 {
        term = -term * x2
        sum = sum + term / f64(2 * n + 1)
        n += 1
    }
    return sum

fn atan2_approx(y: f64, x: f64) -> f64:
    if x > 0.0 {
        return atan_approx(y / x)
    }
    if x < 0.0 {
        if y >= 0.0 {
            return atan_approx(y / x) + 3.141592653589793
        }
        return atan_approx(y / x) - 3.141592653589793
    }
    if y > 0.0 {
        return 1.5707963267948966
    }
    if y < 0.0 {
        return -1.5707963267948966
    }
    return 0.0

fn asin_approx(x: f64) -> f64:
    if x >= 1.0 {
        return 1.5707963267948966
    }
    if x <= -1.0 {
        return -1.5707963267948966
    }
    return atan2_approx(x, sqrt(1.0 - x * x))

fn haversine_km(lat1: f64, lon1: f64, lat2: f64, lon2: f64) -> f64:
    radius = 6371.0088
    p1 = deg_to_rad(lat1)
    p2 = deg_to_rad(lat2)
    dp = deg_to_rad(lat2 - lat1)
    dl = deg_to_rad(lon2 - lon1)
    s1 = sin(dp / 2.0)
    s2 = sin(dl / 2.0)
    a = s1 * s1 + cos(p1) * cos(p2) * s2 * s2
    if a > 1.0 {
        a = 1.0
    }
    if a < 0.0 {
        a = 0.0
    }
    return radius * 2.0 * asin_approx(sqrt(a))

fn haversine_miles(lat1: f64, lon1: f64, lat2: f64, lon2: f64) -> f64:
    return haversine_km(lat1, lon1, lat2, lon2) * 0.621371192237334

fn initial_bearing(lat1: f64, lon1: f64, lat2: f64, lon2: f64) -> f64:
    p1 = deg_to_rad(lat1)
    p2 = deg_to_rad(lat2)
    dl = deg_to_rad(lon2 - lon1)
    y = sin(dl) * cos(p2)
    x = cos(p1) * sin(p2) - sin(p1) * cos(p2) * cos(dl)
    b = rad_to_deg(atan2_approx(y, x))
    if b < 0.0 {
        b += 360.0
    }
    return b

fn destination_lat(lat: f64, lon: f64, bearing_deg: f64, distance_km: f64) -> f64:
    radius = 6371.0088
    d = distance_km / radius
    br = deg_to_rad(bearing_deg)
    p1 = deg_to_rad(lat)
    p2 = asin_approx(sin(p1) * cos(d) + cos(p1) * sin(d) * cos(br))
    return rad_to_deg(p2)

fn destination_lon(lat: f64, lon: f64, bearing_deg: f64, distance_km: f64) -> f64:
    radius = 6371.0088
    d = distance_km / radius
    br = deg_to_rad(bearing_deg)
    p1 = deg_to_rad(lat)
    l1 = deg_to_rad(lon)
    p2 = asin_approx(sin(p1) * cos(d) + cos(p1) * sin(d) * cos(br))
    num = sin(br) * sin(d) * cos(p1)
    den = cos(d) - sin(p1) * sin(p2)
    l2 = l1 + atan2_approx(num, den)
    return rad_to_deg(l2)

fn haversine_meters(lat1: f64, lon1: f64, lat2: f64, lon2: f64) -> f64:
    return haversine_km(lat1, lon1, lat2, lon2) * 1000.0

fn haversine_nautical_miles(lat1: f64, lon1: f64, lat2: f64, lon2: f64) -> f64:
    return haversine_km(lat1, lon1, lat2, lon2) / 1.852

fn midpoint_lat(lat1: f64, lon1: f64, lat2: f64, lon2: f64) -> f64:
    p1 = deg_to_rad(lat1)
    p2 = deg_to_rad(lat2)
    dl = deg_to_rad(lon2 - lon1)
    bx = cos(p2) * cos(dl)
    by = cos(p2) * sin(dl)
    xden = cos(p1) + bx
    return rad_to_deg(atan2_approx(sin(p1) + sin(p2), sqrt(xden * xden + by * by)))

fn midpoint_lon(lat1: f64, lon1: f64, lat2: f64, lon2: f64) -> f64:
    p1 = deg_to_rad(lat1)
    p2 = deg_to_rad(lat2)
    dl = deg_to_rad(lon2 - lon1)
    bx = cos(p2) * cos(dl)
    by = cos(p2) * sin(dl)
    l1 = deg_to_rad(lon1)
    return rad_to_deg(l1 + atan2_approx(by, cos(p1) + bx))

fn bearing_difference(a: f64, b: f64) -> f64:
    d = abs(a - b)
    while d > 360.0:
        d = d - 360.0
    if d > 180.0:
        d = 360.0 - d
    return d

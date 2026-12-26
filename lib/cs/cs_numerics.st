// cs_numerics - small vector helpers
// Ported subset of .NET System.Numerics.Vector2 and Vector3 math.

fn dot2(x1: f64, y1: f64, x2: f64, y2: f64) -> f64:
    return x1 * x2 + y1 * y2

fn dot3(x1: f64, y1: f64, z1: f64, x2: f64, y2: f64, z2: f64) -> f64:
    return x1 * x2 + y1 * y2 + z1 * z2

fn length2(x: f64, y: f64) -> f64:
    return sqrt(x * x + y * y)

fn length3(x: f64, y: f64, z: f64) -> f64:
    return sqrt(x * x + y * y + z * z)

fn determinant2(a: f64, b: f64, c: f64, d: f64) -> f64:
    return a * d - b * c

fn distance2(x1: f64, y1: f64, x2: f64, y2: f64) -> f64:
    dx = x1 - x2
    dy = y1 - y2
    return sqrt(dx * dx + dy * dy)

fn distance3(x1: f64, y1: f64, z1: f64, x2: f64, y2: f64, z2: f64) -> f64:
    dx = x1 - x2
    dy = y1 - y2
    dz = z1 - z2
    return sqrt(dx * dx + dy * dy + dz * dz)

fn determinant3(a: f64, b: f64, c: f64, d: f64, e: f64, f: f64, g: f64, h: f64, i: f64) -> f64:
    return a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g)

fn normalize_x(x: f64, y: f64) -> f64:
    l = length2(x, y)
    if l == 0.0:
        return 0.0
    return x / l

fn normalize_y(x: f64, y: f64) -> f64:
    l = length2(x, y)
    if l == 0.0:
        return 0.0
    return y / l

fn angle_between2(x1: f64, y1: f64, x2: f64, y2: f64) -> f64:
    l1 = length2(x1, y1)
    l2 = length2(x2, y2)
    if l1 == 0.0 || l2 == 0.0:
        return 0.0
    c = dot2(x1, y1, x2, y2) / (l1 * l2)
    if c > 1.0:
        c = 1.0
    if c < -1.0:
        c = -1.0
    return acos(c)

fn lerp(a: f64, b: f64, t: f64) -> f64:
    return a + (b - a) * t

fn cross_x(y1: f64, z1: f64, y2: f64, z2: f64) -> f64:
    return y1 * z2 - z1 * y2

fn cross_y(x1: f64, z1: f64, x2: f64, z2: f64) -> f64:
    return z1 * x2 - x1 * z2

fn cross_z(x1: f64, y1: f64, x2: f64, y2: f64) -> f64:
    return x1 * y2 - y1 * x2

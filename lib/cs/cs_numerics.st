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

// cs_math - basic numeric helpers
// Ported subset of .NET Math.

fn sign(x: i32) -> i32:
    if x < 0:
        return -1
    if x > 0:
        return 1
    return 0

fn clamp(value: i32, low: i32, high: i32) -> i32:
    if value < low:
        return low
    if value > high:
        return high
    return value

fn max3(a: i32, b: i32, c: i32) -> i32:
    m = a
    if b > m:
        m = b
    if c > m:
        m = c
    return m

fn min3(a: i32, b: i32, c: i32) -> i32:
    m = a
    if b < m:
        m = b
    if c < m:
        m = c
    return m

fn is_power_of_two(n: i32) -> bool:
    if n <= 0:
        return false
    return (n & (n - 1)) == 0

fn big_pow(base: i64, exp: i32) -> i64:
    result: i64 = 1
    i = 0
    while i < exp:
        result = result * base
        i += 1
    return result

fn degrees_to_radians(x: f64) -> f64:
    return x * 3.141592653589793 / 180.0

fn radians_to_degrees(x: f64) -> f64:
    return x * 180.0 / 3.141592653589793

fn floor_div(a: i32, b: i32) -> i32:
    if b == 0:
        return 0
    q = a / b
    r = a % b
    if r != 0 && ((r < 0 && b > 0) || (r > 0 && b < 0)):
        q -= 1
    return q

fn mod_positive(a: i32, m: i32) -> i32:
    if m <= 0:
        return 0
    r = a % m
    if r < 0:
        r += m
    return r

fn clamp_decimal(value: f64, low: f64, high: f64) -> f64:
    if value < low:
        return low
    if value > high:
        return high
    return value

fn round_to(value: f64, digits: i32) -> f64:
    d = digits
    if d < 0:
        d = 0
    if d > 9:
        d = 9
    factor = 1.0
    for i in 0..d:
        factor = factor * 10.0
    return round(value * factor) / factor

fn gcd_i32(a: i32, b: i32) -> i32:
    x = a
    y = b
    if x < 0:
        x = -x
    if y < 0:
        y = -y
    while y != 0:
        t = y
        y = x % y
        x = t
    return x

fn lcm_i32(a: i32, b: i32) -> i32:
    if a == 0 || b == 0:
        return 0
    g = gcd_i32(a, b)
    if g == 0:
        return 0
    v = i64(a / g) * i64(b)
    if v < 0:
        v = -v
    return i32(v)

fn decimal_sign(x: f64) -> i32:
    if x > 0.0:
        return 1
    if x < 0.0:
        return -1
    return 0

fn average3(a: f64, b: f64, c: f64) -> f64:
    return (a + b + c) / 3.0

fn percent_change(old: f64, new: f64) -> f64:
    if old == 0.0:
        return 0.0
    return (new - old) / old * 100.0

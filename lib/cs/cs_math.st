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

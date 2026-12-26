// cpp_limits - numeric limits and range checks
// Ported subset of C++ <limits>.

fn int_max() -> i32:
    return 2147483647

fn int_min() -> i32:
    return 0 - 2147483647 - 1

fn i64_max() -> i64:
    return 9223372036854775807

fn i64_min() -> i64:
    return (0 - 9223372036854775807) - 1

fn double_epsilon() -> f64:
    return 0.0000000000000002220446049250313

fn is_in_i32_range(v: i64) -> bool:
    return v >= -2147483648 && v <= 2147483647

fn short_max() -> i32:
    return 32767

fn short_min() -> i32:
    return -32768

fn byte_max() -> i32:
    return 255

fn signed_char_max() -> i32:
    return 127

fn signed_char_min() -> i32:
    return -128

fn float_epsilon() -> f64:
    return 0.00000011920928955078125

fn is_valid_byte(v: i32) -> bool:
    return v >= 0 && v <= 255

fn clamp_i32(v: i64) -> i32:
    if v < (i64(0) - i64(2147483647) - i64(1)):
        return 0 - 2147483647 - 1
    if v > i64(2147483647):
        return 2147483647
    return i32(v)

fn clamp_percent(v: i32) -> i32:
    if v < 0:
        return 0
    if v > 100:
        return 100
    return v

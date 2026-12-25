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

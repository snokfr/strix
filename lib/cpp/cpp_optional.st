// cpp_optional - values that may be missing
// Ported subset of C++ <optional>.

fn or_default_int(value: i32, has_value: bool, fallback: i32) -> i32:
    if has_value:
        return value
    return fallback

fn or_default_text(value: str, has_value: bool, fallback: str) -> str:
    if has_value:
        return value
    return fallback

fn has_text(s: str) -> bool:
    return len(s) > 0

fn pick_value(has_a: bool, a: i32, b: i32) -> i32:
    if has_a:
        return a
    return b

fn coalesce3(has_a: bool, a: i32, has_b: bool, b: i32, c: i32) -> i32:
    if has_a:
        return a
    if has_b:
        return b
    return c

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

// or_default_decimal returns value when present, else fallback.
fn or_default_decimal(value: f64, has_value: bool, fallback: f64) -> f64:
    if has_value:
        return value
    return fallback

// or_default_long returns a 64-bit value when present, else fallback.
fn or_default_long(value: i64, has_value: bool, fallback: i64) -> i64:
    if has_value:
        return value
    return fallback

// or_default_bool returns a boolean value when present, else fallback.
fn or_default_bool(value: bool, has_value: bool, fallback: bool) -> bool:
    if has_value:
        return value
    return fallback

// coalesce3_text returns the first present text value, else c.
fn coalesce3_text(has_a: bool, a: str, has_b: bool, b: str, c: str) -> str:
    if has_a:
        return a
    if has_b:
        return b
    return c

// coalesce3_decimal returns the first present decimal value, else c.
fn coalesce3_decimal(has_a: bool, a: f64, has_b: bool, b: f64, c: f64) -> f64:
    if has_a:
        return a
    if has_b:
        return b
    return c

// pack_optional_int encodes an optional integer as "value:N" or "empty".
fn pack_optional_int(value: i32, has_value: bool) -> str:
    if !has_value:
        return "empty"
    return "value:" + str(value)

// unpack_optional_int decodes "value:N" and gives 0 for empty or bad text.
fn unpack_optional_int(text: str) -> i32:
    if !starts_with(text, "value:"):
        return 0
    return parse_int(substr(text, 6, len(text) - 6))

// has_packed_value is true when text has the "value:" optional marker.
fn has_packed_value(text: str) -> bool:
    return starts_with(text, "value:")

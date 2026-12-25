// cpp_variant - helpers for a value that is a number or text
// Ported subset of C++ <variant>.

fn convert_to_text(is_text: bool, n: i32, s: str) -> str:
    if is_text:
        return s
    return str(n)

fn convert_to_int(is_text: bool, n: i32, s: str) -> i32:
    if is_text:
        return parse_int(s)
    return n

fn variant_is_number(is_text: bool) -> bool:
    return !is_text

fn variant_score(is_text: bool, n: i32, s: str) -> i32:
    if is_text:
        return len(s)
    return n

fn variant_text(is_text: bool, n: i32, s: str) -> str:
    if is_text:
        return "text:" + s
    return "number:" + str(n)

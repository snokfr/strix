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

fn variant_is_text(is_text: bool) -> bool:
    return is_text

fn variant_kind(is_text: bool) -> str:
    if is_text:
        return "text"
    return "number"

fn variant_decimal(is_text: bool, n: i32, s: str) -> f64:
    if is_text:
        return parse_float(s)
    return f64(n)

fn variant_is_zero(is_text: bool, n: i32, s: str) -> bool:
    if is_text:
        t = trim(s)
        if t == "" || t == "0" || t == "0.0":
            return true
        return false
    return n == 0

fn variant_join(is_text_a: bool, n_a: i32, s_a: str, is_text_b: bool, n_b: i32, s_b: str) -> str:
    return convert_to_text(is_text_a, n_a, s_a) + "|" + convert_to_text(is_text_b, n_b, s_b)

fn variant_max(is_text_a: bool, n_a: i32, s_a: str, is_text_b: bool, n_b: i32, s_b: str) -> str:
    if is_text_a && is_text_b:
        if s_a >= s_b:
            return s_a
        return s_b
    if !is_text_a && !is_text_b:
        if n_a >= n_b:
            return str(n_a)
        return str(n_b)
    va = n_a
    vb = n_b
    if is_text_a:
        va = parse_int(s_a)
    if is_text_b:
        vb = parse_int(s_b)
    if va >= vb:
        return convert_to_text(is_text_a, n_a, s_a)
    return convert_to_text(is_text_b, n_b, s_b)

// cpp_exception - error codes and error text
// Ported subset of C++ <exception>.

fn error_text(code: i32, msg: str) -> str:
    if code == 0:
        return "ok: " + msg
    return "error " + str(code) + ": " + msg

fn is_ok(code: i32) -> bool:
    return code == 0

fn describe_code(code: i32) -> str:
    if code == 0:
        return "ok"
    if code == 1:
        return "invalid argument"
    if code == 2:
        return "out of range"
    if code == 3:
        return "not found"
    if code == 4:
        return "not enough memory"
    return "unknown error"

fn guard_index(i: i32, n: i32) -> bool:
    return i >= 0 && i < n

fn first_error(code1: i32, msg1: str, code2: i32, msg2: str) -> str:
    if code1 != 0:
        return error_text(code1, msg1)
    if code2 != 0:
        return error_text(code2, msg2)
    return ""

fn status_word(ok: bool) -> str:
    if ok:
        return "ok"
    return "error"

fn error_code_from_text(text: str) -> i32:
    t = trim(text)
    if starts_with(t, "ok:"):
        return 0
    if !starts_with(t, "error "):
        return -1
    rest = substr(t, 6, len(t) - 6)
    colon = index_of(rest, ":")
    if colon <= 0:
        return -1
    return parse_int(trim(substr(rest, 0, colon)))

fn error_count(codes: str) -> i32:
    if trim(codes) == "":
        return 0
    n = split_count(codes, ",")
    total = 0
    for i in 0..n:
        if parse_int(trim(split_get(codes, ",", i))) != 0:
            total += 1
    return total

fn first_nonzero(codes: str) -> i32:
    if trim(codes) == "":
        return 0
    n = split_count(codes, ",")
    for i in 0..n:
        code = parse_int(trim(split_get(codes, ",", i)))
        if code != 0:
            return code
    return 0

fn all_ok(codes: str) -> bool:
    if trim(codes) == "":
        return true
    n = split_count(codes, ",")
    for i in 0..n:
        if parse_int(trim(split_get(codes, ",", i))) != 0:
            return false
    return true

fn describe_codes(codes: str) -> str:
    if trim(codes) == "":
        return ""
    n = split_count(codes, ",")
    out = ""
    for i in 0..n:
        code = parse_int(trim(split_get(codes, ",", i)))
        if out != "":
            out = out + "; "
        out = out + describe_code(code)
    return out

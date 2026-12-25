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

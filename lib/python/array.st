// array - typecode facts for Python's array module
// Ported subset of Python's array module.

fn typecode_size(code: str) -> i32:
    if code == "b" || code == "B" || code == "c":
        return 1
    if code == "h" || code == "H":
        return 2
    if code == "i" || code == "I" || code == "l" || code == "L" || code == "f":
        return 4
    if code == "q" || code == "Q" || code == "d":
        return 8
    return 0

fn valid_typecode(code: str) -> bool:
    return typecode_size(code) > 0

fn bytes_needed(code: str, count: i32) -> i32:
    if count < 0:
        return -1
    size = typecode_size(code)
    if size == 0:
        return -1
    if count > 2147483647 / size:
        return -1
    return size * count

fn code_name(code: str) -> str:
    if code == "b":
        return "signed char"
    if code == "B":
        return "unsigned char"
    if code == "c":
        return "character"
    if code == "h":
        return "signed short"
    if code == "H":
        return "unsigned short"
    if code == "i":
        return "signed int"
    if code == "I":
        return "unsigned int"
    if code == "l":
        return "signed long"
    if code == "L":
        return "unsigned long"
    if code == "f":
        return "float"
    if code == "d":
        return "double"
    if code == "q":
        return "signed long long"
    if code == "Q":
        return "unsigned long long"
    return "unknown"

fn wrap_index(index: i32, length: i32) -> i32:
    if length <= 0:
        return -1
    idx = index
    if idx < 0:
        idx += length
    if idx < 0 || idx >= length:
        return -1
    return idx

fn typecode_group(code: str) -> str:
    if code == "b" || code == "h" || code == "i" || code == "l" || code == "q":
        return "signed"
    if code == "B" || code == "H" || code == "I" || code == "L" || code == "Q":
        return "unsigned"
    if code == "c":
        return "char"
    if code == "f" || code == "d":
        return "float"
    return "unknown"

fn is_signed_code(code: str) -> bool:
    return code == "b" || code == "h" || code == "i" || code == "l" || code == "q"

fn is_unsigned_code(code: str) -> bool:
    return code == "B" || code == "H" || code == "I" || code == "L" || code == "Q"

fn is_float_code(code: str) -> bool:
    return code == "f" || code == "d"

fn typecode_bits(code: str) -> i32:
    size = typecode_size(code)
    if size <= 0:
        return 0
    return size * 8

// cs_convert - number base conversions
// Ported subset of .NET Convert.

fn base_digit_char(d: i32) -> str:
    if d < 0 || d > 15:
        return ""
    return char_at("0123456789ABCDEF", d)

fn digit_of_char(ch: str) -> i32:
    c = ord(ch)
    if c >= 48 && c <= 57:
        return c - 48
    if c >= 65 && c <= 70:
        return c - 55
    if c >= 97 && c <= 102:
        return c - 87
    return -1

fn to_base(n: i32, base: i32) -> str:
    if base < 2 || base > 16:
        return ""
    if n == 0:
        return "0"
    value: i64 = i64(n)
    neg = false
    if value < 0:
        neg = true
        value = -value
    b: i64 = i64(base)
    out = ""
    while value > 0:
        d = i32(value % b)
        out = base_digit_char(d) + out
        value = value / b
    if neg:
        out = "-" + out
    return out

fn from_base(s: str, base: i32) -> i32:
    if base < 2 || base > 16:
        return 0
    i = 0
    neg = false
    if len(s) > 0 && char_at(s, 0) == "-":
        neg = true
        i = 1
    total: i64 = 0
    b: i64 = i64(base)
    while i < len(s):
        d = digit_of_char(char_at(s, i))
        if d < 0 || d >= base:
            break
        total = total * b + i64(d)
        i += 1
    if neg:
        total = -total
    return i32(total)

fn to_hex(n: i32) -> str:
    return to_base(n, 16)

fn to_binary(n: i32) -> str:
    return to_base(n, 2)

fn hex_to_int(s: str) -> i32:
    return from_base(s, 16)

fn to_octal(n: i32) -> str:
    return to_base(n, 8)

fn octal_to_int(s: str) -> i32:
    return from_base(s, 8)

fn binary_to_int(s: str) -> i32:
    return from_base(s, 2)

fn base_chars_valid(s: str, base: i32) -> bool:
    if base < 2 || base > 16:
        return false
    if len(s) == 0:
        return false
    start = 0
    if char_at(s, 0) == "-":
        start = 1
    if start >= len(s):
        return false
    for i in start..len(s):
        d = digit_of_char(char_at(s, i))
        if d < 0 || d >= base:
            return false
    return true

fn parse_base(s: str, base: i32, fallback: i32) -> i32:
    if !base_chars_valid(s, base):
        return fallback
    return from_base(s, base)

fn to_base_fixed(n: i32, base: i32, width: i32) -> str:
    s = to_base(n, base)
    if s == "" || width <= 0 || len(s) >= width:
        return s
    if char_at(s, 0) == "-":
        digits = substr(s, 1, len(s) - 1)
        target = width - 1
        if target <= 0:
            return s
        while len(digits) < target:
            digits = "0" + digits
        return "-" + digits
    while len(s) < width:
        s = "0" + s
    return s

fn digit_count(n: i32, base: i32) -> i32:
    if base < 2 || base > 16:
        return 0
    if n == 0:
        return 1
    x = i64(n)
    if x < 0:
        x = -x
    count = 0
    while x > 0:
        count += 1
        x = x / i64(base)
    return count

fn digit_sum_base(n: i32, base: i32) -> i32:
    if base < 2 || base > 16:
        return -1
    x = i64(n)
    if x < 0:
        x = -x
    total = 0
    while x > 0:
        total += i32(x % i64(base))
        x = x / i64(base)
    return total

fn bool_text(b: bool) -> str:
    if b:
        return "True"
    return "False"

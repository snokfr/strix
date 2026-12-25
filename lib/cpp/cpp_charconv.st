// cpp_charconv - number and text conversion in bases 2 to 36
// Ported subset of C++ <charconv>.

fn digit_val(ch: str) -> i32:
    if len(ch) == 0:
        return -1
    c = ord(char_at(ch, 0))
    if c >= 48 && c <= 57:
        return c - 48
    if c >= 65 && c <= 90:
        return c - 55
    if c >= 97 && c <= 122:
        return c - 87
    return -1

fn int_to_base(n: i64, base: i32) -> str:
    if base < 2 || base > 36:
        return ""
    digits = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    if n == 0:
        return "0"
    v = n
    neg = false
    if v < 0:
        neg = true
        v = -v
    out = ""
    while v > 0:
        d = i32(v % i64(base))
        out = out + char_at(digits, d)
        v = v / i64(base)
    if neg:
        out = out + "-"
    return reverse(out)

fn base_to_int(s: str, base: i32) -> i64:
    if base < 2 || base > 36:
        return 0
    text = trim(s)
    if len(text) == 0:
        return 0
    neg = false
    start = 0
    if char_at(text, 0) == "-":
        neg = true
        start = 1
    elif char_at(text, 0) == "+":
        start = 1
    total = i64(0)
    for i in start..len(text):
        d = digit_val(char_at(text, i))
        if d < 0 || d >= base:
            break
        total = total * i64(base) + i64(d)
    if neg:
        total = -total
    return total

fn parse_i64(s: str) -> i64:
    return base_to_int(s, 10)

fn is_number(s: str) -> bool:
    text = trim(s)
    if len(text) == 0:
        return false
    start = 0
    if char_at(text, 0) == "-" || char_at(text, 0) == "+":
        start = 1
    if start >= len(text):
        return false
    for i in start..len(text):
        c = ord(char_at(text, i))
        if c < 48 || c > 57:
            return false
    return true

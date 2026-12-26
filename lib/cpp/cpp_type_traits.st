// cpp_type_traits - value classification predicates
// Ported subset of C++ <type_traits>.

fn fits_in_i32(n: i64) -> bool:
    return n >= -2147483648 && n <= 2147483647

fn is_power_of_two(n: i64) -> bool:
    if n <= 0:
        return false
    return (n & (n - 1)) == 0

fn is_even(n: i64) -> bool:
    return (n % 2) == 0

fn is_odd(n: i64) -> bool:
    return (n % 2) != 0

fn is_negative(n: i64) -> bool:
    return n < 0

fn is_number_text(s: str) -> bool:
    text = trim(s)
    if len(text) == 0:
        return false
    start = 0
    if char_at(text, 0) == "-" || char_at(text, 0) == "+":
        start = 1
    if start >= len(text):
        return false
    seen_digit = false
    seen_dot = false
    for i in start..len(text):
        ch = char_at(text, i)
        if ch == ".":
            if seen_dot:
                return false
            seen_dot = true
        else:
            c = ord(ch)
            if c < 48 || c > 57:
                return false
            seen_digit = true
    return seen_digit

fn fits_in_i16(n: i64) -> bool:
    return n >= -32768 && n <= 32767

fn fits_in_u32(n: i64) -> bool:
    return n >= 0 && n <= 4294967295

fn is_unsigned_text(s: str) -> bool:
    text = trim(s)
    if len(text) == 0:
        return false
    for i in 0..len(text):
        c = char_at(text, i)
        if c < "0" || c > "9":
            return false
    return true

fn is_hex_text(s: str) -> bool:
    text = trim(s)
    if starts_with(text, "0x") || starts_with(text, "0X"):
        text = substr(text, 2, len(text) - 2)
    if len(text) == 0:
        return false
    for i in 0..len(text):
        c = lower(char_at(text, i))
        ok = (c >= "0" && c <= "9") || (c >= "a" && c <= "f")
        if !ok:
            return false
    return true

fn is_binary_text(s: str) -> bool:
    text = trim(s)
    if starts_with(text, "0b") || starts_with(text, "0B"):
        text = substr(text, 2, len(text) - 2)
    if len(text) == 0:
        return false
    for i in 0..len(text):
        c = char_at(text, i)
        if c != "0" && c != "1":
            return false
    return true

fn is_whitespace_text(s: str) -> bool:
    if len(s) == 0:
        return false
    for i in 0..len(s):
        c = char_at(s, i)
        if c != " " && c != "\t" && c != "\n" && c != "\r":
            return false
    return true

fn is_perfect_square(n: i64) -> bool:
    if n < 0:
        return false
    r = i64(sqrt(f64(n)))
    if r * r == n:
        return true
    r = r + 1
    return r * r == n

fn is_prime(n: i64) -> bool:
    if n < 2:
        return false
    if n == 2:
        return true
    if n % 2 == 0:
        return false
    d: i64 = 3
    while d <= n / d:
        if n % d == 0:
            return false
        d += 2
    return true

fn is_positive(n: i64) -> bool:
    return n > 0

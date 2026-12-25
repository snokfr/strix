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

// cs_char - character checks and simple case changes
// Ported subset of .NET Char.

fn char_code(ch: str) -> i32:
    if len(ch) == 0:
        return 0
    return ord(ch)

fn char_is_digit(ch: str) -> bool:
    c = char_code(ch)
    return c >= 48 && c <= 57

fn char_is_letter(ch: str) -> bool:
    c = char_code(ch)
    return (c >= 65 && c <= 90) || (c >= 97 && c <= 122)

fn char_is_upper(ch: str) -> bool:
    c = char_code(ch)
    return c >= 65 && c <= 90

fn char_is_lower(ch: str) -> bool:
    c = char_code(ch)
    return c >= 97 && c <= 122

fn char_to_lower(ch: str) -> str:
    c = char_code(ch)
    if c >= 65 && c <= 90:
        return chr(c + 32)
    return ch

fn char_to_upper(ch: str) -> str:
    c = char_code(ch)
    if c >= 97 && c <= 122:
        return chr(c - 32)
    return ch

fn digit_value(ch: str) -> i32:
    c = char_code(ch)
    if c >= 48 && c <= 57:
        return c - 48
    return -1

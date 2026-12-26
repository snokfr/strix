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

fn char_is_whitespace(ch: str) -> bool:
    if len(ch) == 0:
        return false
    c = ord(ch)
    return c == 32 || (c >= 9 && c <= 13)

fn char_is_hex(ch: str) -> bool:
    if len(ch) == 0:
        return false
    c = ord(ch)
    return (c >= 48 && c <= 57) || (c >= 65 && c <= 70) || (c >= 97 && c <= 102)

fn hex_value(ch: str) -> i32:
    if len(ch) == 0:
        return -1
    c = ord(ch)
    if c >= 48 && c <= 57:
        return c - 48
    if c >= 65 && c <= 70:
        return c - 55
    if c >= 97 && c <= 102:
        return c - 87
    return -1

fn char_is_punctuation(ch: str) -> bool:
    if len(ch) == 0:
        return false
    c = ord(ch)
    if c < 33 || c > 126:
        return false
    if (c >= 48 && c <= 57) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122):
        return false
    return true

fn char_swap_case(ch: str) -> str:
    c = char_code(ch)
    if c >= 65 && c <= 90:
        return chr(c + 32)
    if c >= 97 && c <= 122:
        return chr(c - 32)
    return ch

fn char_is_control(ch: str) -> bool:
    if len(ch) == 0:
        return false
    c = ord(ch)
    return c < 32 || c == 127

// cpp_locale - character class checks
// Ported subset of C++ <locale>.

fn is_upper_char(c: str) -> bool:
    if len(c) == 0:
        return false
    code = ord(char_at(c, 0))
    return code >= 65 && code <= 90

fn is_lower_char(c: str) -> bool:
    if len(c) == 0:
        return false
    code = ord(char_at(c, 0))
    return code >= 97 && code <= 122

fn is_digit_char(c: str) -> bool:
    if len(c) == 0:
        return false
    code = ord(char_at(c, 0))
    return code >= 48 && code <= 57

fn is_space_char(c: str) -> bool:
    if len(c) == 0:
        return false
    code = ord(char_at(c, 0))
    return code == 32 || code == 9 || code == 10 || code == 13

fn is_vowel_char(c: str) -> bool:
    if len(c) == 0:
        return false
    l = lower(char_at(c, 0))
    return l == "a" || l == "e" || l == "i" || l == "o" || l == "u"

fn char_class(c: str) -> str:
    if is_upper_char(c):
        return "upper"
    if is_digit_char(c):
        return "digit"
    if is_space_char(c):
        return "space"
    if is_vowel_char(c):
        return "vowel"
    if is_lower_char(c):
        return "lower"
    return "other"

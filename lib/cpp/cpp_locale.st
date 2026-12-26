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

fn is_alpha_char(c: str) -> bool:
    return is_upper_char(c) || is_lower_char(c)

fn is_alnum_char(c: str) -> bool:
    return is_alpha_char(c) || is_digit_char(c)

fn is_punct_char(c: str) -> bool:
    if len(c) == 0:
        return false
    o = ord(char_at(c, 0))
    if o >= 33 && o <= 47:
        return true
    if o >= 58 && o <= 64:
        return true
    if o >= 91 && o <= 96:
        return true
    return o >= 123 && o <= 126

fn is_xdigit_char(c: str) -> bool:
    if len(c) == 0:
        return false
    o = ord(char_at(c, 0))
    if o >= 48 && o <= 57:
        return true
    if o >= 65 && o <= 70:
        return true
    return o >= 97 && o <= 102

fn is_blank_char(c: str) -> bool:
    if len(c) == 0:
        return false
    o = ord(char_at(c, 0))
    return o == 32 || o == 9

fn is_print_char(c: str) -> bool:
    if len(c) == 0:
        return false
    o = ord(char_at(c, 0))
    return o >= 32 && o <= 126

fn to_upper_char(c: str) -> str:
    if len(c) == 0:
        return ""
    return upper(char_at(c, 0))

fn to_lower_char(c: str) -> str:
    if len(c) == 0:
        return ""
    return lower(char_at(c, 0))

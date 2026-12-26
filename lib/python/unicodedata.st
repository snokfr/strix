// unicodedata - character classes and simple Latin-1 folding.
// Ported subset of Python's unicodedata module (ASCII and Latin-1 range).

fn is_letter(ch: str) -> bool:
    if len(ch) == 0:
        return false
    o = ord(ch)
    if (o >= 65 && o <= 90) || (o >= 97 && o <= 122):
        return true
    if (o >= 192 && o <= 214) || (o >= 216 && o <= 246) || (o >= 248 && o <= 255):
        return true
    return false

fn is_upper(ch: str) -> bool:
    if len(ch) == 0:
        return false
    o = ord(ch)
    return (o >= 65 && o <= 90) || (o >= 192 && o <= 214) || (o >= 216 && o <= 222)

fn is_lower(ch: str) -> bool:
    if len(ch) == 0:
        return false
    o = ord(ch)
    return (o >= 97 && o <= 122) || (o >= 223 && o <= 246) || (o >= 248 && o <= 255)

fn category(ch: str) -> str:
    if len(ch) == 0:
        return ""
    o = ord(ch)
    if is_upper(ch):
        return "Lu"
    if is_lower(ch):
        return "Ll"
    if o >= 48 && o <= 57:
        return "Nd"
    if ch == " ":
        return "Zs"
    if o < 32 || o == 127:
        return "Cc"
    if o >= 33 && o <= 47:
        return "Po"
    if o >= 58 && o <= 64:
        return "Po"
    if o >= 91 && o <= 96:
        return "Po"
    if o >= 123 && o <= 126:
        return "Po"
    return "So"

fn fold_ascii(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        o = ord(c)
        if o < 128:
            out = out + lower(c)
        elif o >= 192 && o <= 197:
            out = out + "a"
        elif o == 198:
            out = out + "ae"
        elif o == 199:
            out = out + "c"
        elif o == 208:
            out = out + "d"
        elif o >= 200 && o <= 203:
            out = out + "e"
        elif o >= 204 && o <= 207:
            out = out + "i"
        elif o == 209:
            out = out + "n"
        elif o >= 210 && o <= 214 || o == 216:
            out = out + "o"
        elif o >= 217 && o <= 220:
            out = out + "u"
        elif o == 221:
            out = out + "y"
        elif o == 223:
            out = out + "ss"
        elif o >= 224 && o <= 229:
            out = out + "a"
        elif o == 230:
            out = out + "ae"
        elif o == 231:
            out = out + "c"
        elif o == 240:
            out = out + "d"
        elif o >= 232 && o <= 235:
            out = out + "e"
        elif o >= 236 && o <= 239:
            out = out + "i"
        elif o == 241:
            out = out + "n"
        elif o >= 242 && o <= 246:
            out = out + "o"
        elif o == 248:
            out = out + "o"
        elif o >= 249 && o <= 252:
            out = out + "u"
        elif o == 253 || o == 255:
            out = out + "y"
        else:
            out = out + c
    return out

fn is_digit_char(ch: str) -> bool:
    if len(ch) != 1:
        return false
    o = ord(ch)
    return o >= 48 && o <= 57

fn is_space_char(ch: str) -> bool:
    if len(ch) != 1:
        return false
    o = ord(ch)
    return o == 32 || o == 9 || o == 10 || o == 13

fn is_punctuation_char(ch: str) -> bool:
    if len(ch) != 1:
        return false
    return category(ch) == "Po"

fn is_control_char(ch: str) -> bool:
    if len(ch) != 1:
        return false
    o = ord(ch)
    return o < 32 || o == 127

fn category_name(ch: str) -> str:
    c = category(ch)
    if c == "Lu":
        return "uppercase letter"
    if c == "Ll":
        return "lowercase letter"
    if c == "Nd":
        return "decimal digit"
    if c == "Zs":
        return "space separator"
    if c == "Cc":
        return "control"
    if c == "Po":
        return "punctuation"
    if c == "":
        return ""
    return "symbol"

// quopri - Encode and decode quoted-printable text
// Ported subset of Python's quopri module.

fn hex_digit(n: i32) -> str:
    hexs = "0123456789ABCDEF"
    if n < 0 || n > 15:
        return "0"
    return char_at(hexs, n)

fn hex_value(c: str) -> i32:
    o = ord(c)
    if o >= 48 && o <= 57:
        return o - 48
    if o >= 65 && o <= 70:
        return o - 55
    if o >= 97 && o <= 102:
        return o - 87
    return -1

fn encode(data: str) -> str:
    // Printable ASCII (33..126), space, tab, and newline stay as they are.
    // Other bytes and "=" become =XX. Soft line breaks are not added.
    out = ""
    for i in 0..len(data):
        c = char_at(data, i)
        o = ord(c)
        keep = (o >= 33 && o <= 126 && o != 61) || c == " " || c == "\t" || c == "\n"
        if keep:
            out += c
        else:
            out += "=" + hex_digit(o / 16) + hex_digit(o % 16)
    return out

fn decode(data: str) -> str:
    out = ""
    i = 0
    n = len(data)
    while i < n:
        c = char_at(data, i)
        if c == "=" && i + 1 < n && char_at(data, i + 1) == "\n":
            i += 2
            continue
        if c == "=" && i + 1 < n && char_at(data, i + 1) == "\r" && i + 2 < n && char_at(data, i + 2) == "\n":
            i += 3
            continue
        if c == "=" && i + 2 < n:
            hi = hex_value(char_at(data, i + 1))
            lo = hex_value(char_at(data, i + 2))
            if hi >= 0 && lo >= 0:
                out += chr(hi * 16 + lo)
                i += 3
                continue
        out += c
        i += 1
    return out

fn is_encoded(data: str) -> bool:
    // True when every non-ASCII byte is written as =XX and soft line breaks
    // are the only "=" sequences that are not hex.
    i = 0
    n = len(data)
    while i < n:
        c = char_at(data, i)
        o = ord(c)
        if c == "=":
            if i + 1 < n && char_at(data, i + 1) == "\n":
                i += 2
                continue
            if i + 2 >= n:
                return false
            if hex_value(char_at(data, i + 1)) < 0 || hex_value(char_at(data, i + 2)) < 0:
                return false
            i += 3
            continue
        if o > 126 || (o < 32 && c != "\n" && c != "\t" && c != "\r"):
            return false
        i += 1
    return true

fn quote_byte(code: i32) -> str:
    if code < 0 || code > 255:
        return ""
    return "=" + hex_digit(code / 16) + hex_digit(code % 16)

fn needs_encoding(data: str) -> bool:
    for i in 0..len(data):
        c = char_at(data, i)
        o = ord(c)
        keep = (o >= 33 && o <= 126 && o != 61) || c == " " || c == "\t" || c == "\n"
        if !keep:
            return true
    return false

fn encoded_length(data: str) -> i32:
    return len(encode(data))

fn decoded_length(data: str) -> i32:
    return len(decode(data))

fn is_quoted_byte(s: str) -> bool:
    if len(s) != 3 || char_at(s, 0) != "=":
        return false
    return hex_value(char_at(s, 1)) >= 0 && hex_value(char_at(s, 2)) >= 0

fn has_soft_break(data: str) -> bool:
    if index_of(data, "=" + chr(10)) >= 0:
        return true
    if index_of(data, "=" + chr(13) + chr(10)) >= 0:
        return true
    return false

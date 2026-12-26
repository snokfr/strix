// json - quote, validate, unescape, and read simple JSON text
// Ported subset of Python's json module: string escaping with \u00XX control
// forms, validation, kind checks, and typed extractors.

fn _hex2(n: i32) -> str:
    digits = "0123456789abcdef"
    if n < 0:
        n = 0
    if n > 255:
        n = 255
    return char_at(digits, n / 16) + char_at(digits, n % 16)

fn escape_string(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        o = ord(c)
        if c == "\"":
            out = out + "\\\""
        elif c == "\\":
            out = out + "\\\\"
        elif c == "\n":
            out = out + "\\n"
        elif c == "\t":
            out = out + "\\t"
        elif c == "\r":
            out = out + "\\r"
        elif o == 8:
            out = out + "\\b"
        elif o == 12:
            out = out + "\\f"
        elif o < 32:
            out = out + "\\u00" + _hex2(o)
        else:
            out = out + c
    return out

fn quote(s: str) -> str:
    return "\"" + escape_string(s) + "\""

fn _hex_digit(c: str) -> i32:
    o = ord(c)
    if o >= 48 && o <= 57:
        return o - 48
    if o >= 97 && o <= 102:
        return o - 87
    if o >= 65 && o <= 70:
        return o - 55
    return -1

// unescape_string turns JSON escape sequences back into bytes. \uXXXX
// codes become their UTF-8 bytes; a NUL code is dropped because Strix text
// cannot hold a NUL byte.
fn unescape_string(s: str) -> str:
    out = ""
    i = 0
    while i < len(s):
        c = char_at(s, i)
        if c == "\\" && i + 1 < len(s):
            n = char_at(s, i + 1)
            if n == "\"":
                out = out + "\""
                i += 2
            elif n == "\\":
                out = out + "\\"
                i += 2
            elif n == "/":
                out = out + "/"
                i += 2
            elif n == "b":
                out = out + chr(8)
                i += 2
            elif n == "f":
                out = out + chr(12)
                i += 2
            elif n == "n":
                out = out + "\n"
                i += 2
            elif n == "r":
                out = out + "\r"
                i += 2
            elif n == "t":
                out = out + "\t"
                i += 2
            elif n == "u" && i + 5 < len(s):
                h1 = _hex_digit(char_at(s, i + 2))
                h2 = _hex_digit(char_at(s, i + 3))
                h3 = _hex_digit(char_at(s, i + 4))
                h4 = _hex_digit(char_at(s, i + 5))
                if h1 >= 0 && h2 >= 0 && h3 >= 0 && h4 >= 0:
                    code = ((h1 * 16 + h2) * 16 + h3) * 16 + h4
                    if code >= 55296 && code <= 57343:
                        out = out + "?"
                    elif code == 0:
                        out = out + ""
                    elif code < 128:
                        out = out + chr(code)
                    elif code < 2048:
                        out = out + chr(192 + code / 64) + chr(128 + code % 64)
                    else:
                        out = out + chr(224 + code / 4096) + chr(128 + (code / 64) % 64) + chr(128 + code % 64)
                    i += 6
                else:
                    out = out + "u"
                    i += 2
            else:
                out = out + n
                i += 2
        else:
            out = out + c
            i += 1
    return out

fn _skip_ws(s: str, i: i32) -> i32:
    while i < len(s):
        c = char_at(s, i)
        if c == " " || c == "\t" || c == "\n" || c == "\r":
            i += 1
        else:
            break
    return i

fn _scan_string(s: str, i: i32) -> i32:
    i += 1
    while i < len(s):
        c = char_at(s, i)
        if c == "\\":
            i += 2
        elif c == "\"":
            return i + 1
        else:
            i += 1
    return -1

fn _scan_number(s: str, i: i32) -> i32:
    if i < len(s) && char_at(s, i) == "-":
        i += 1
    digits = 0
    while i < len(s) && char_at(s, i) >= "0" && char_at(s, i) <= "9":
        i += 1
        digits += 1
    if digits == 0:
        return -1
    if i < len(s) && char_at(s, i) == ".":
        i += 1
        digits = 0
        while i < len(s) && char_at(s, i) >= "0" && char_at(s, i) <= "9":
            i += 1
            digits += 1
        if digits == 0:
            return -1
    if i < len(s) && (char_at(s, i) == "e" || char_at(s, i) == "E"):
        i += 1
        if i < len(s) && (char_at(s, i) == "+" || char_at(s, i) == "-"):
            i += 1
        digits = 0
        while i < len(s) && char_at(s, i) >= "0" && char_at(s, i) <= "9":
            i += 1
            digits += 1
        if digits == 0:
            return -1
    return i

fn _scan_value(s: str, i: i32) -> i32:
    i = _skip_ws(s, i)
    if i >= len(s):
        return -1
    c = char_at(s, i)
    if c == "\"":
        return _scan_string(s, i)
    if c == "\{":
        i = _skip_ws(s, i + 1)
        if i < len(s) && char_at(s, i) == "\}":
            return i + 1
        while true:
            i = _skip_ws(s, i)
            if i >= len(s) || char_at(s, i) != "\"":
                return -1
            i = _scan_string(s, i)
            if i < 0:
                return -1
            i = _skip_ws(s, i)
            if i >= len(s) || char_at(s, i) != ":":
                return -1
            i = _scan_value(s, i + 1)
            if i < 0:
                return -1
            i = _skip_ws(s, i)
            if i >= len(s):
                return -1
            c2 = char_at(s, i)
            if c2 == ",":
                i += 1
                continue
            if c2 == "\}":
                return i + 1
            return -1
    if c == "[":
        i = _skip_ws(s, i + 1)
        if i < len(s) && char_at(s, i) == "]":
            return i + 1
        while true:
            i = _scan_value(s, i)
            if i < 0:
                return -1
            i = _skip_ws(s, i)
            if i >= len(s):
                return -1
            c2 = char_at(s, i)
            if c2 == ",":
                i += 1
                continue
            if c2 == "]":
                return i + 1
            return -1
    if substr(s, i, 4) == "true":
        return i + 4
    if substr(s, i, 5) == "false":
        return i + 5
    if substr(s, i, 4) == "null":
        return i + 4
    return _scan_number(s, i)

fn is_valid(s: str) -> bool:
    end = _scan_value(s, 0)
    if end < 0:
        return false
    return _skip_ws(s, end) == len(s)

fn kind(s: str) -> str:
    if !is_valid(s):
        return "invalid"
    i = _skip_ws(s, 0)
    c = char_at(s, i)
    if c == "\{":
        return "object"
    if c == "[":
        return "array"
    if c == "\"":
        return "string"
    if c == "t" || c == "f":
        return "boolean"
    if c == "n":
        return "null"
    return "number"

fn _value_start(doc: str, key: str) -> i32:
    needle = "\"" + key + "\""
    at = index_of(doc, needle)
    if at < 0:
        return -1
    i = _skip_ws(doc, at + len(needle))
    if i >= len(doc) || char_at(doc, i) != ":":
        return -1
    return _skip_ws(doc, i + 1)

// extract_string reads an object string field and unescapes its text.
fn extract_string(doc: str, key: str) -> str:
    i = _value_start(doc, key)
    if i < 0 || i >= len(doc) || char_at(doc, i) != "\"":
        return ""
    end = _scan_string(doc, i)
    if end < 0:
        return ""
    return unescape_string(substr(doc, i + 1, end - i - 2))

// extract_value gives the raw JSON text of a field value, like "42", "true",
// a quoted string, "[1,2]", or an object.
fn extract_value(doc: str, key: str) -> str:
    i = _value_start(doc, key)
    if i < 0:
        return ""
    end = _scan_value(doc, i)
    if end < 0:
        return ""
    return substr(doc, i, end - i)

fn extract_int(doc: str, key: str, fallback: i32) -> i32:
    i = _value_start(doc, key)
    if i < 0:
        return fallback
    end = _scan_number(doc, i)
    if end < 0:
        return fallback
    return parse_int(substr(doc, i, end - i))

fn extract_float(doc: str, key: str, fallback: f64) -> f64:
    i = _value_start(doc, key)
    if i < 0:
        return fallback
    end = _scan_number(doc, i)
    if end < 0:
        return fallback
    return parse_float(substr(doc, i, end - i))

fn extract_bool(doc: str, key: str, fallback: bool) -> bool:
    i = _value_start(doc, key)
    if i < 0:
        return fallback
    if substr(doc, i, 4) == "true":
        return true
    if substr(doc, i, 5) == "false":
        return false
    return fallback

// array_length gives the number of top-level array items, or -1 if doc is not
// a valid JSON array.
fn array_length(doc: str) -> i32:
    i = _skip_ws(doc, 0)
    if i >= len(doc) || char_at(doc, i) != "[":
        return -1
    i = _skip_ws(doc, i + 1)
    if i < len(doc) && char_at(doc, i) == "]":
        if _skip_ws(doc, i + 1) == len(doc):
            return 0
        return -1
    count = 0
    while i < len(doc):
        end = _scan_value(doc, i)
        if end < 0:
            return -1
        count += 1
        i = _skip_ws(doc, end)
        if i >= len(doc):
            return -1
        c = char_at(doc, i)
        if c == ",":
            i = _skip_ws(doc, i + 1)
            continue
        if c == "]":
            if _skip_ws(doc, i + 1) == len(doc):
                return count
            return -1
        return -1
    return -1

// array_item gives the raw JSON text of the index-th top-level array item.
// It gives "" for a malformed array, a negative index, or an index past the end.
fn array_item(doc: str, index: i32) -> str:
    i = _skip_ws(doc, 0)
    if i >= len(doc) || char_at(doc, i) != "[" || index < 0:
        return ""
    if array_length(doc) < 0:
        return ""
    i = _skip_ws(doc, i + 1)
    cur = 0
    while i < len(doc):
        c = char_at(doc, i)
        if c == "]":
            return ""
        end = _scan_value(doc, i)
        if end < 0:
            return ""
        if cur == index:
            return substr(doc, i, end - i)
        cur += 1
        i = _skip_ws(doc, end)
        if i < len(doc) && char_at(doc, i) == ",":
            i = _skip_ws(doc, i + 1)
        else:
            return ""
    return ""

// is_object is true for valid JSON object text.
fn is_object(doc: str) -> bool:
    return is_valid(doc) && kind(doc) == "object"

// is_array is true for valid JSON array text.
fn is_array(doc: str) -> bool:
    return array_length(doc) >= 0

// object_size gives the number of top-level fields in a valid object, or -1.
fn object_size(doc: str) -> i32:
    i = _skip_ws(doc, 0)
    if i >= len(doc) || char_at(doc, i) != chr(123):
        return -1
    if !is_valid(doc):
        return -1
    i = _skip_ws(doc, i + 1)
    if i < len(doc) && char_at(doc, i) == chr(125):
        return 0
    count = 0
    while i < len(doc):
        if char_at(doc, i) != "\"":
            return -1
        i = _scan_string(doc, i)
        if i < 0:
            return -1
        i = _skip_ws(doc, i)
        if i >= len(doc) || char_at(doc, i) != ":":
            return -1
        i = _skip_ws(doc, i + 1)
        end = _scan_value(doc, i)
        if end < 0:
            return -1
        count += 1
        i = _skip_ws(doc, end)
        if i < len(doc) && char_at(doc, i) == ",":
            i = _skip_ws(doc, i + 1)
            continue
        if i < len(doc) && char_at(doc, i) == chr(125):
            return count
        return -1
    return -1

// has_key tells whether a valid JSON object has the exact key.
fn has_key(doc: str, key: str) -> bool:
    if !is_object(doc):
        return false
    return _value_start(doc, key) >= 0

// array_string reads the index-th top-level array item as unescaped text.
// Non-string items give "".
fn array_string(doc: str, index: i32) -> str:
    raw = array_item(doc, index)
    if len(raw) < 2 || char_at(raw, 0) != "\"" || char_at(raw, len(raw) - 1) != "\"":
        return ""
    return unescape_string(substr(raw, 1, len(raw) - 2))

// minify removes whitespace outside JSON strings and returns compact text, or "".
fn minify(doc: str) -> str:
    if !is_valid(doc):
        return ""
    out = ""
    in_str = false
    escaped = false
    for i in 0..len(doc):
        c = char_at(doc, i)
        if in_str:
            out = out + c
            if escaped:
                escaped = false
            elif c == chr(92):
                escaped = true
            elif c == "\"":
                in_str = false
        elif c == "\"":
            in_str = true
            out = out + c
        elif c == " " || c == "\t" || c == "\n" || c == "\r":
            continue
        else:
            out = out + c
    return out

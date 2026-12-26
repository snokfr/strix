// cs_json - JSON text helpers
// Ported subset of .NET System.Text.Json writer helpers (scalar values).

fn json_escape(s: str) -> str:
    out = ""
    i = 0
    while i < len(s):
        c = char_at(s, i)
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
        else:
            out = out + c
        i += 1
    return out

fn json_string(s: str) -> str:
    return "\"" + json_escape(s) + "\""

fn json_bool(b: bool) -> str:
    if b:
        return "true"
    return "false"

fn json_number(n: i32) -> str:
    return str(n)

fn json_pair(key: str, value_json: str) -> str:
    return json_string(key) + ":" + value_json

fn is_json_null(text: str) -> bool:
    return trim(text) == "null"

fn _cj_hex2(code: i32) -> str:
    digits = "0123456789abcdef"
    return char_at(digits, (code >> 4) & 15) + char_at(digits, code & 15)

fn json_type(text: str) -> str:
    t = trim(text)
    if t == "":
        return "invalid"
    c = char_at(t, 0)
    if c == chr(123):
        return "object"
    if c == "[":
        return "array"
    if c == "\"":
        if len(t) >= 2 && char_at(t, len(t) - 1) == "\"":
            return "string"
        return "invalid"
    if t == "true" || t == "false":
        return "boolean"
    if t == "null":
        return "null"
    if c == "-" || (c >= "0" && c <= "9"):
        digits = 0
        ok = true
        for i in 0..len(t):
            ch = char_at(t, i)
            if ch >= "0" && ch <= "9":
                digits += 1
            elif ch == "-" || ch == "+" || ch == "." || ch == "e" || ch == "E":
                ok = true
            else:
                ok = false
        if ok && digits > 0:
            return "number"
    return "invalid"

fn json_is_string(text: str) -> bool:
    t = trim(text)
    if len(t) < 2:
        return false
    return char_at(t, 0) == "\"" && char_at(t, len(t) - 1) == "\""

fn json_escape_strict(s: str) -> str:
    bs = chr(92)
    dq = chr(34)
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        code = ord(c)
        if c == dq:
            out = out + bs + dq
        elif c == bs:
            out = out + bs + bs
        elif code == 10:
            out = out + bs + "n"
        elif code == 13:
            out = out + bs + "r"
        elif code == 9:
            out = out + bs + "t"
        elif code == 8:
            out = out + bs + "b"
        elif code == 12:
            out = out + bs + "f"
        elif code < 32:
            out = out + bs + "u00" + _cj_hex2(code)
        else:
            out = out + c
    return out

fn json_number_decimal(n: f64) -> str:
    return str(n)

fn json_array(items_json: str) -> str:
    if trim(items_json) == "":
        return "[]"
    out = "["
    start = 0
    for i in 0..len(items_json) + 1:
        if i == len(items_json) || char_at(items_json, i) == "|":
            item = trim(substr(items_json, start, i - start))
            if item != "":
                if out != "[":
                    out = out + ", "
                out = out + item
            start = i + 1
    return out + "]"

fn json_object(pairs: str) -> str:
    if trim(pairs) == "":
        return chr(123) + chr(125)
    out = ""
    start = 0
    for i in 0..len(pairs) + 1:
        if i == len(pairs) || char_at(pairs, i) == "|":
            entry = trim(substr(pairs, start, i - start))
            eq = index_of(entry, "=")
            if eq > 0:
                key = trim(substr(entry, 0, eq))
                value = trim(substr(entry, eq + 1, len(entry) - eq - 1))
                if out != "":
                    out = out + ","
                out = out + json_pair(key, value)
            start = i + 1
    return chr(123) + out + chr(125)

fn json_quote_all(cells: str) -> str:
    if trim(cells) == "":
        return "[]"
    out = "["
    start = 0
    for i in 0..len(cells) + 1:
        if i == len(cells) || char_at(cells, i) == "|":
            cell = substr(cells, start, i - start)
            if len(out) > 1:
                out = out + ", "
            out = out + json_string(cell)
            start = i + 1
    return out + "]"

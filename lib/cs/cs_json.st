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

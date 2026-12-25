// pyyaml - read and write simple key: value YAML lines.
// Ported subset of the PyYAML package.

fn get_value(doc: str, key: str) -> str:
    start = 0
    for i in 0..=len(doc):
        if i == len(doc) || char_at(doc, i) == "\n":
            line = trim(substr(doc, start, i - start))
            if starts_with(line, key + ":"):
                return trim(substr(line, len(key) + 1, len(line) - len(key) - 1))
            start = i + 1
    return ""

fn has_key(doc: str, key: str) -> bool:
    start = 0
    for i in 0..=len(doc):
        if i == len(doc) || char_at(doc, i) == "\n":
            line = trim(substr(doc, start, i - start))
            if starts_with(line, key + ":"):
                return true
            start = i + 1
    return false

fn scalar_to_bool(s: str) -> bool:
    t = lower(trim(s))
    return t == "true" || t == "yes" || t == "on" || t == "1"

fn quote_scalar(s: str) -> str:
    out = "'"
    for i in 0..len(s):
        c = char_at(s, i)
        if c == "'":
            out = out + "''"
        else:
            out = out + c
    return out + "'"

fn is_null(s: str) -> bool:
    t = trim(s)
    return t == "" || t == "null" || t == "Null" || t == "NULL" || t == "~"

fn to_number(s: str) -> f64:
    return parse_float(trim(s))

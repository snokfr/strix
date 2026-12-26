// types - type-tag helpers inspired by Python's types module
// Ported subset of Python's types module.

fn kind_of(tag: str) -> str:
    if tag == "i32" || tag == "i64" || tag == "f64" || tag == "int" || tag == "float":
        return "number"
    if tag == "str" || tag == "text":
        return "text"
    if tag == "bool" || tag == "logic":
        return "bool"
    if tag == "array" || tag == "list":
        return "collection"
    if tag == "struct":
        return "struct"
    return "unknown"

fn is_numeric(tag: str) -> bool:
    return kind_of(tag) == "number"

fn is_scalar(tag: str) -> bool:
    k = kind_of(tag)
    return k == "number" || k == "text" || k == "bool"

fn rank_of(tag: str) -> i32:
    k = kind_of(tag)
    if k == "number":
        return 3
    if k == "text":
        return 2
    if k == "bool":
        return 1
    if k == "collection":
        return 0
    if k == "struct":
        return 0
    return -1

fn describe(tag: str) -> str:
    return "{tag} is {kind_of(tag)}"

fn is_bool_tag(tag: str) -> bool:
    return tag == "bool" || tag == "logic"

fn is_text_tag(tag: str) -> bool:
    return tag == "str" || tag == "text"

fn is_collection_tag(tag: str) -> bool:
    return tag == "array" || tag == "list"

fn is_integer_tag(tag: str) -> bool:
    return tag == "i32" || tag == "i64" || tag == "int"

fn is_float_tag(tag: str) -> bool:
    return tag == "f64" || tag == "float"

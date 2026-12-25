// sys - version and size facts from Python's sys module
// Ported subset of Python's sys module.

fn version() -> str:
    return "3.12 (Strix port)"

fn api_version() -> i32:
    return 1013

fn byteorder() -> str:
    return "little"

fn max_int_bits() -> i32:
    return 31

fn float_digits() -> i32:
    return 15

fn implementation() -> str:
    return "strix"

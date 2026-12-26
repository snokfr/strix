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

fn max_size() -> i64:
    return 9223372036854775807

fn min_size() -> i64:
    return (0 - 9223372036854775807) - 1

fn i32_bits() -> i32:
    return 32

fn i64_bits() -> i32:
    return 64

fn i32_max() -> i32:
    return 2147483647

fn i32_min() -> i32:
    return 0 - 2147483647 - 1

fn char_bits() -> i32:
    return 8

fn executable_name() -> str:
    return "strixc"

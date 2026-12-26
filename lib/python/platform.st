// platform - platform facts from Python's platform module
// Ported subset of Python's platform module.

fn system() -> str:
    return "Strix"

fn release() -> str:
    return "3.0.0"

fn machine() -> str:
    return "portable-64"

fn processor() -> str:
    return "strixc"

fn architecture() -> str:
    return "64bit"

fn implementation() -> str:
    return "strix"

fn compiler() -> str:
    return "strixc 12.0.0"

fn machine_bits() -> i32:
    return 64

fn endianness() -> str:
    return "little"

fn os_family() -> str:
    return "StrixOS"

fn is_64bit() -> bool:
    return true

fn line() -> str:
    return "{system()} {release()} {machine()}"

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

fn line() -> str:
    return "{system()} {release()} {machine()}"

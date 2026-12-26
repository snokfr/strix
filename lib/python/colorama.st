// colorama - ANSI color strings (colorama-inspired subset, no printing)
// Ported subset of colorama.

fn paint(text: str, code_num: i32) -> str:
    esc = chr(27)
    return esc + "[" + str(code_num) + "m" + text + esc + "[0m"

fn red(text: str) -> str:
    return paint(text, 31)

fn green(text: str) -> str:
    return paint(text, 32)

fn blue(text: str) -> str:
    return paint(text, 34)

fn bold(text: str) -> str:
    return paint(text, 1)

fn yellow(text: str) -> str:
    return paint(text, 33)

fn magenta(text: str) -> str:
    return paint(text, 35)

fn cyan(text: str) -> str:
    return paint(text, 36)

fn white(text: str) -> str:
    return paint(text, 37)

fn dim(text: str) -> str:
    return paint(text, 2)

fn underline(text: str) -> str:
    return paint(text, 4)

fn reset() -> str:
    return chr(27) + "[0m"

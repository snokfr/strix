// termcolor - ANSI terminal colors for text
// Ported subset of Python's termcolor library.

fn color_index(name: str) -> i32:
    n = lower(name)
    if n == "black":
        return 0
    if n == "red":
        return 1
    if n == "green":
        return 2
    if n == "yellow":
        return 3
    if n == "blue":
        return 4
    if n == "magenta":
        return 5
    if n == "cyan":
        return 6
    if n == "white":
        return 7
    if n == "grey" || n == "gray":
        return 8
    return -1

fn color_code(name: str) -> i32:
    n = lower(name)
    bright = 0
    base = n
    if starts_with(n, "bright_"):
        bright = 60
        base = substr(n, 7, len(n) - 7)
    idx = color_index(base)
    if idx < 0:
        return -1
    if idx == 8:
        return 90
    return 30 + idx + bright

fn bg_color_code(name: str) -> i32:
    n = lower(name)
    bright = 0
    base = n
    if starts_with(n, "bright_"):
        bright = 60
        base = substr(n, 7, len(n) - 7)
    idx = color_index(base)
    if idx < 0:
        return -1
    if idx == 8:
        return 100
    return 40 + idx + bright

fn is_color_name(name: str) -> bool:
    return color_code(name) >= 0

fn wrap_ansi(text: str, code: i32) -> str:
    if code < 0:
        return text
    esc = chr(27)
    return esc + "[" + str(code) + "m" + text + esc + "[0m"

fn colored(text: str, color: str) -> str:
    return wrap_ansi(text, color_code(color))

fn on_color(text: str, color: str) -> str:
    return wrap_ansi(text, bg_color_code(color))

fn bold(text: str) -> str:
    return wrap_ansi(text, 1)

fn strip_ansi(s: str) -> str:
    esc = chr(27)
    out = ""
    i = 0
    while i < len(s):
        if char_at(s, i) == esc && i + 1 < len(s) && char_at(s, i + 1) == "[":
            j = i + 2
            while j < len(s) && char_at(s, j) != "m":
                j += 1
            i = j + 1
        else:
            out = out + char_at(s, i)
            i += 1
    return out

fn dim(text: str) -> str:
    return wrap_ansi(text, 2)

fn italic(text: str) -> str:
    return wrap_ansi(text, 3)

fn underline(text: str) -> str:
    return wrap_ansi(text, 4)

fn blink(text: str) -> str:
    return wrap_ansi(text, 5)

fn reverse_video(text: str) -> str:
    return wrap_ansi(text, 7)

fn strikethrough(text: str) -> str:
    return wrap_ansi(text, 9)

fn fg_256(text: str, n: i32) -> str:
    if n < 0 || n > 255:
        return text
    esc = chr(27)
    return esc + "[38;5;" + str(n) + "m" + text + esc + "[0m"

fn bg_256(text: str, n: i32) -> str:
    if n < 0 || n > 255:
        return text
    esc = chr(27)
    return esc + "[48;5;" + str(n) + "m" + text + esc + "[0m"

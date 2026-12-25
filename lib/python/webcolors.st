// webcolors - CSS color names, hex values, and RGB channel helpers
// Ported subset of Python's webcolors library.

fn hex_digit_value(c: str) -> i32:
    o = ord(c)
    if o >= 48 && o <= 57:
        return o - 48
    if o >= 65 && o <= 70:
        return o - 55
    if o >= 97 && o <= 102:
        return o - 87
    return -1

fn is_hex_color(s: str) -> bool:
    if len(s) != 4 && len(s) != 7:
        return false
    if char_at(s, 0) != "#":
        return false
    for i in 1..len(s):
        if hex_digit_value(char_at(s, i)) < 0:
            return false
    return true

fn normalize_hex(s: str) -> str:
    t = lower(trim(s))
    if len(t) == 4 && char_at(t, 0) == "#":
        return "#" + char_at(t, 1) + char_at(t, 1) + char_at(t, 2) + char_at(t, 2) + char_at(t, 3) + char_at(t, 3)
    if len(t) == 7 && char_at(t, 0) == "#" && is_hex_color(t):
        return t
    return ""

fn name_to_hex(name: str) -> str:
    n = lower(trim(name))
    if n == "black":
        return "#000000"
    if n == "white":
        return "#ffffff"
    if n == "red":
        return "#ff0000"
    if n == "lime":
        return "#00ff00"
    if n == "blue":
        return "#0000ff"
    if n == "yellow":
        return "#ffff00"
    if n == "cyan" || n == "aqua":
        return "#00ffff"
    if n == "magenta" || n == "fuchsia":
        return "#ff00ff"
    if n == "silver":
        return "#c0c0c0"
    if n == "gray" || n == "grey":
        return "#808080"
    if n == "maroon":
        return "#800000"
    if n == "olive":
        return "#808000"
    if n == "green":
        return "#008000"
    if n == "purple":
        return "#800080"
    if n == "teal":
        return "#008080"
    if n == "navy":
        return "#000080"
    if n == "orange":
        return "#ffa500"
    if n == "pink":
        return "#ffc0cb"
    if n == "brown":
        return "#a52a2a"
    if n == "gold":
        return "#ffd700"
    return ""

fn channel(s: str, which: i32) -> i32:
    h = normalize_hex(s)
    if h == "":
        return -1
    hi = hex_digit_value(char_at(h, 1 + which * 2))
    lo = hex_digit_value(char_at(h, 2 + which * 2))
    return hi * 16 + lo

fn hex_to_rgb_text(s: str) -> str:
    r = channel(s, 0)
    g = channel(s, 1)
    b = channel(s, 2)
    if r < 0:
        return ""
    return str(r) + "," + str(g) + "," + str(b)

fn hex_digit(n: i32) -> str:
    hexs = "0123456789abcdef"
    if n < 0:
        return "0"
    if n > 15:
        return "f"
    return char_at(hexs, n)

fn rgb_to_hex(r: i32, g: i32, b: i32) -> str:
    if r < 0 || r > 255 || g < 0 || g > 255 || b < 0 || b > 255:
        return ""
    out = "#"
    for i in 0..3:
        v = r
        if i == 1:
            v = g
        if i == 2:
            v = b
        out += hex_digit(v / 16) + hex_digit(v % 16)
    return out

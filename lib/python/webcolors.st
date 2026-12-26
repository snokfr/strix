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

// hex_to_int turns a color into a 24-bit number, or -1 when invalid.
fn hex_to_int(s: str) -> i64:
    h = normalize_hex(s)
    if h == "":
        return -1
    v = i64(0)
    for i in 1..7:
        v = v * 16 + i64(hex_digit_value(char_at(h, i)))
    return v

// int_to_hex turns 0..16777215 into "#rrggbb"; other values give "".
fn int_to_hex(v: i64) -> str:
    if v < 0 || v > 16777215:
        return ""
    r = i32(v / 65536)
    g = i32((v / 256) % 256)
    b = i32(v % 256)
    return rgb_to_hex(r, g, b)

// luminance gives perceived brightness from 0.0 to 1.0 (Rec. 601 weights).
fn luminance(s: str) -> f64:
    r = channel(s, 0)
    g = channel(s, 1)
    b = channel(s, 2)
    if r < 0:
        return -1.0
    return (0.299 * f64(r) + 0.587 * f64(g) + 0.114 * f64(b)) / 255.0

// is_dark is true when perceived brightness is below half.
fn is_dark(s: str) -> bool:
    r = channel(s, 0)
    g = channel(s, 1)
    b = channel(s, 2)
    if r < 0:
        return false
    return 299 * r + 587 * g + 114 * b < 127500

// invert_hex swaps each RGB channel with its complement.
fn invert_hex(s: str) -> str:
    h = normalize_hex(s)
    if h == "":
        return ""
    return rgb_to_hex(255 - channel(h, 0), 255 - channel(h, 1), 255 - channel(h, 2))

// mix_hex blends color a toward color b by t_percent (0..100).
fn mix_hex(a: str, b: str, t_percent: i32) -> str:
    ha = normalize_hex(a)
    hb = normalize_hex(b)
    if ha == "" || hb == "":
        return ""
    t = t_percent
    if t < 0:
        t = 0
    if t > 100:
        t = 100
    r = (channel(ha, 0) * (100 - t) + channel(hb, 0) * t + 50) / 100
    g = (channel(ha, 1) * (100 - t) + channel(hb, 1) * t + 50) / 100
    bl = (channel(ha, 2) * (100 - t) + channel(hb, 2) * t + 50) / 100
    return rgb_to_hex(r, g, bl)

// contrast_text gives a dark or light text color for a background color.
fn contrast_text(s: str) -> str:
    if normalize_hex(s) == "":
        return ""
    if is_dark(s):
        return "#ffffff"
    return "#000000"

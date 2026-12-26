// colorhash - deterministic colors from text (like colorhash)
// Ported subset of Python's colorhash library.

fn hash_text(s: str) -> i64:
    h = i64(5381)
    for i in 0..len(s):
        h = (h * i64(33) + i64(ord(char_at(s, i)))) % i64(2147483647)
    return h

fn hue_for_text(s: str) -> i32:
    return i32(hash_text(s) % i64(360))

fn hex_digit(n: i32) -> str:
    if n < 10:
        return str(n)
    if n == 10:
        return "a"
    if n == 11:
        return "b"
    if n == 12:
        return "c"
    if n == 13:
        return "d"
    if n == 14:
        return "e"
    return "f"

fn hex_byte(n: i32) -> str:
    v = n % 256
    if v < 0:
        v = 256 + v
    return hex_digit(v / 16) + hex_digit(v % 16)

fn hex_for_text(s: str) -> str:
    h = hash_text(s)
    r = 64 + i32(h % i64(160))
    g = 64 + i32((h / i64(256)) % i64(160))
    b = 64 + i32((h / i64(65536)) % i64(160))
    return "#" + hex_byte(r) + hex_byte(g) + hex_byte(b)

fn rgb_text_for_text(s: str) -> str:
    h = hash_text(s)
    r = 64 + i32(h % i64(160))
    g = 64 + i32((h / i64(256)) % i64(160))
    b = 64 + i32((h / i64(65536)) % i64(160))
    return str(r) + "," + str(g) + "," + str(b)

fn hex_value(ch: str) -> i32:
    c = lower(ch)
    if c >= "0" && c <= "9":
        return ord(c) - 48
    if c >= "a" && c <= "f":
        return ord(c) - 87
    return -1

fn is_hex_color(s: str) -> bool:
    if len(s) != 7 || char_at(s, 0) != "#":
        return false
    for i in 1..7:
        if hex_value(char_at(s, i)) < 0:
            return false
    return true

fn hex_to_rgb_text(s: str) -> str:
    if !is_hex_color(s):
        return "0,0,0"
    r = hex_value(char_at(s, 1)) * 16 + hex_value(char_at(s, 2))
    g = hex_value(char_at(s, 3)) * 16 + hex_value(char_at(s, 4))
    b = hex_value(char_at(s, 5)) * 16 + hex_value(char_at(s, 6))
    return str(r) + "," + str(g) + "," + str(b)

fn contrast_for_color(s: str) -> str:
    if !is_hex_color(s):
        return "black"
    r = hex_value(char_at(s, 1)) * 16 + hex_value(char_at(s, 2))
    g = hex_value(char_at(s, 3)) * 16 + hex_value(char_at(s, 4))
    b = hex_value(char_at(s, 5)) * 16 + hex_value(char_at(s, 6))
    bright = (r * 299 + g * 587 + b * 114) / 1000
    if bright >= 128:
        return "black"
    return "white"

fn _clamp_byte(n: i32) -> i32:
    if n < 0:
        return 0
    if n > 255:
        return 255
    return n

fn rgb_compose(r: i32, g: i32, b: i32) -> str:
    return "#" + hex_byte(_clamp_byte(r)) + hex_byte(_clamp_byte(g)) + hex_byte(_clamp_byte(b))

fn red_channel(s: str) -> i32:
    if !is_hex_color(s):
        return -1
    return hex_value(char_at(s, 1)) * 16 + hex_value(char_at(s, 2))

fn green_channel(s: str) -> i32:
    if !is_hex_color(s):
        return -1
    return hex_value(char_at(s, 3)) * 16 + hex_value(char_at(s, 4))

fn blue_channel(s: str) -> i32:
    if !is_hex_color(s):
        return -1
    return hex_value(char_at(s, 5)) * 16 + hex_value(char_at(s, 6))

fn luminance(s: str) -> f64:
    if !is_hex_color(s):
        return 0.0
    r = f64(red_channel(s))
    g = f64(green_channel(s))
    b = f64(blue_channel(s))
    return (0.299 * r + 0.587 * g + 0.114 * b) / 255.0

fn is_light_color(s: str) -> bool:
    return luminance(s) >= 0.6

fn mix_hex(a: str, b: str, weight: i32) -> str:
    if !is_hex_color(a) || !is_hex_color(b):
        return "#000000"
    w = weight
    if w < 0:
        w = 0
    if w > 100:
        w = 100
    r = (red_channel(a) * w + red_channel(b) * (100 - w) + 50) / 100
    g = (green_channel(a) * w + green_channel(b) * (100 - w) + 50) / 100
    bl = (blue_channel(a) * w + blue_channel(b) * (100 - w) + 50) / 100
    return rgb_compose(r, g, bl)

fn invert_hex(s: str) -> str:
    if !is_hex_color(s):
        return "#000000"
    return rgb_compose(255 - red_channel(s), 255 - green_channel(s), 255 - blue_channel(s))

fn hsl_to_hex(h: i32, s: i32, l: i32) -> str:
    hh = h % 360
    if hh < 0:
        hh += 360
    ss = s
    if ss < 0:
        ss = 0
    if ss > 100:
        ss = 100
    ll = l
    if ll < 0:
        ll = 0
    if ll > 100:
        ll = 100
    sf = f64(ss) / 100.0
    lf = f64(ll) / 100.0
    c = (1.0 - abs(2.0 * lf - 1.0)) * sf
    sector = hh / 60
    rem = hh % 60
    rise = c * f64(rem) / 60.0
    fall = c * f64(60 - rem) / 60.0
    r1 = 0.0
    g1 = 0.0
    b1 = 0.0
    if sector == 0:
        r1 = c
        g1 = rise
    elif sector == 1:
        r1 = fall
        g1 = c
    elif sector == 2:
        g1 = c
        b1 = rise
    elif sector == 3:
        g1 = fall
        b1 = c
    elif sector == 4:
        r1 = rise
        b1 = c
    else:
        r1 = c
        b1 = fall
    m = lf - c / 2.0
    return rgb_compose(i32((r1 + m) * 255.0 + 0.5), i32((g1 + m) * 255.0 + 0.5), i32((b1 + m) * 255.0 + 0.5))

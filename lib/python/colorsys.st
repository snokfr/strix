// colorsys - color conversions between RGB and HSV
// Ported subset of Python's colorsys library.

fn rgb_to_hue(r: f64, g: f64, b: f64) -> f64:
    mx = max(r, max(g, b))
    mn = min(r, min(g, b))
    d = mx - mn
    if d == 0.0:
        return 0.0
    h = 0.0
    if mx == r:
        h = (g - b) / d
    elif mx == g:
        h = 2.0 + (b - r) / d
    else:
        h = 4.0 + (r - g) / d
    h = h / 6.0
    if h < 0.0:
        h = h + 1.0
    return h

fn rgb_to_luminance(r: f64, g: f64, b: f64) -> f64:
    mx = max(r, max(g, b))
    mn = min(r, min(g, b))
    return (mx + mn) / 2.0

fn rgb_to_saturation(r: f64, g: f64, b: f64) -> f64:
    mx = max(r, max(g, b))
    mn = min(r, min(g, b))
    if mx == 0.0:
        return 0.0
    return (mx - mn) / mx

fn hsv_red(h: f64, s: f64, v: f64) -> f64:
    hh = h - floor(h)
    sector = hh * 6.0
    i = i32(floor(sector)) % 6
    f = sector - floor(sector)
    p = v * (1.0 - s)
    q = v * (1.0 - s * f)
    t = v * (1.0 - s * (1.0 - f))
    if i == 0:
        return v
    if i == 1:
        return q
    if i == 2:
        return p
    if i == 3:
        return p
    if i == 4:
        return t
    return v

fn hsv_green(h: f64, s: f64, v: f64) -> f64:
    hh = h - floor(h)
    sector = hh * 6.0
    i = i32(floor(sector)) % 6
    f = sector - floor(sector)
    p = v * (1.0 - s)
    q = v * (1.0 - s * f)
    t = v * (1.0 - s * (1.0 - f))
    if i == 0:
        return t
    if i == 1:
        return v
    if i == 2:
        return v
    if i == 3:
        return q
    if i == 4:
        return p
    return p

fn hsv_blue(h: f64, s: f64, v: f64) -> f64:
    hh = h - floor(h)
    sector = hh * 6.0
    i = i32(floor(sector)) % 6
    f = sector - floor(sector)
    p = v * (1.0 - s)
    q = v * (1.0 - s * f)
    t = v * (1.0 - s * (1.0 - f))
    if i == 0:
        return p
    if i == 1:
        return p
    if i == 2:
        return t
    if i == 3:
        return v
    if i == 4:
        return v
    return q

fn rgb_to_value(r: f64, g: f64, b: f64) -> f64:
    return max(r, max(g, b))

fn hue_distance(h1: f64, h2: f64) -> f64:
    a = h1 - floor(h1)
    b = h2 - floor(h2)
    d = a - b
    if d < 0.0:
        d = -d
    if d > 0.5:
        d = 1.0 - d
    return d

fn complement_hue(h: f64) -> f64:
    f = h - floor(h)
    r = f + 0.5
    return r - floor(r)

fn _hex_byte(n: i32) -> str:
    digits = "0123456789abcdef"
    v = n
    if v < 0:
        v = 0
    if v > 255:
        v = 255
    return char_at(digits, (v >> 4) & 15) + char_at(digits, v & 15)

fn _hex_nibble(c: str) -> i32:
    o = ord(lower(c))
    if o >= 48 && o <= 57:
        return o - 48
    if o >= 97 && o <= 102:
        return o - 87
    return -1

fn rgb_hex(r: i32, g: i32, b: i32) -> str:
    return "#" + _hex_byte(r) + _hex_byte(g) + _hex_byte(b)

fn hex_to_rgb(hex: str, channel: str) -> i32:
    t = trim(hex)
    if starts_with(t, "#"):
        t = substr(t, 1, len(t) - 1)
    if len(t) != 6:
        return -1
    ch = lower(trim(channel))
    off = -1
    if ch == "r":
        off = 0
    elif ch == "g":
        off = 2
    elif ch == "b":
        off = 4
    if off < 0:
        return -1
    hi = _hex_nibble(char_at(t, off))
    lo = _hex_nibble(char_at(t, off + 1))
    if hi < 0 || lo < 0:
        return -1
    return hi * 16 + lo

fn grey_value(r: f64, g: f64, b: f64) -> f64:
    return 0.299 * r + 0.587 * g + 0.114 * b

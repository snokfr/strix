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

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

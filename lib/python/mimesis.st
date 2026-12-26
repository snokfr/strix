// mimesis - deterministic fake words, names and colors from a seed
// Ported subset of Python's mimesis library.
// The same seed always gives the same result (no clock or random state).

fn syllable(n: i32) -> str:
    k = n % 24
    if k < 0:
        k = -k
    if k == 0:
        return "ka"
    if k == 1:
        return "lo"
    if k == 2:
        return "mi"
    if k == 3:
        return "ra"
    if k == 4:
        return "ten"
    if k == 5:
        return "zor"
    if k == 6:
        return "bel"
    if k == 7:
        return "na"
    if k == 8:
        return "vi"
    if k == 9:
        return "dor"
    if k == 10:
        return "sel"
    if k == 11:
        return "fa"
    if k == 12:
        return "rim"
    if k == 13:
        return "po"
    if k == 14:
        return "lex"
    if k == 15:
        return "qua"
    if k == 16:
        return "ny"
    if k == 17:
        return "tor"
    if k == 18:
        return "gal"
    if k == 19:
        return "ven"
    if k == 20:
        return "sor"
    if k == 21:
        return "il"
    if k == 22:
        return "mar"
    return "en"

fn fake_word(seed: i32) -> str:
    s = abs(seed)
    a = s % 24
    b = (s / 7 + 5) % 24
    c = (s / 13 + 11) % 24
    w = syllable(a) + syllable(b)
    if s % 3 == 0:
        w = w + syllable(c)
    return w

fn fake_name(seed: i32) -> str:
    s = abs(seed)
    first = fake_word(s * 3 + 1)
    last = fake_word(s * 5 + 9)
    return upper(char_at(first, 0)) + substr(first, 1, len(first) - 1) + " " + upper(char_at(last, 0)) + substr(last, 1, len(last) - 1)

fn hex_digit(n: i32) -> str:
    k = n % 16
    if k < 10:
        return str(k)
    return chr(55 + k)

fn fake_color(seed: i32) -> str:
    s = abs(seed)
    r = (s * 37 + 11) % 256
    g = (s * 53 + 29) % 256
    b = (s * 71 + 47) % 256
    return "#" + hex_digit(r / 16) + hex_digit(r % 16) + hex_digit(g / 16) + hex_digit(g % 16) + hex_digit(b / 16) + hex_digit(b % 16)

fn pseudo_int(seed: i32, low: i32, high: i32) -> i32:
    if high <= low:
        return low
    span = high - low + 1
    text = str(seed)
    h = i64(7)
    for i in 0..len(text):
        h = (h * i64(31) + i64(ord(char_at(text, i)))) % i64(2147483647)
    return low + i32(abs(i32(h)) % span)

fn fake_sentence(seed: i32, words: i32) -> str:
    if words <= 0:
        return ""
    out = ""
    for i in 0..words:
        if i > 0:
            out = out + " "
        out = out + fake_word(seed + i * 17)
    return out + "."

fn fake_email(seed: i32) -> str:
    s = abs(seed)
    return lower(fake_word(s + 3)) + "." + lower(fake_word(s + 11)) + "@example.com"

fn fake_words(seed: i32, count: i32) -> str:
    if count <= 0:
        return ""
    out = ""
    for i in 0..count:
        if i > 0:
            out = out + " "
        out = out + fake_word(seed + i * 7)
    return out

fn fake_bool(seed: i32) -> bool:
    return abs(seed) % 2 == 0

fn fake_digit(seed: i32) -> i32:
    return abs(seed) % 10

fn fake_title_word(seed: i32) -> str:
    w = fake_word(seed)
    if w == "":
        return ""
    return upper(char_at(w, 0)) + substr(w, 1, len(w) - 1)

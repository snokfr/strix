// pystruct - byte sizes and item counts for Python's struct format strings
// Ported subset of Python's struct module.

fn char_size(c: str) -> i32:
    if c == "x" || c == "b" || c == "B" || c == "c" || c == "?":
        return 1
    if c == "h" || c == "H":
        return 2
    if c == "i" || c == "I" || c == "l" || c == "L" || c == "f":
        return 4
    if c == "q" || c == "Q" || c == "d":
        return 8
    if c == "s":
        return 1
    return -1

fn is_endian(fmt: str) -> bool:
    if len(fmt) == 0:
        return false
    c = char_at(fmt, 0)
    return c == "<" || c == ">" || c == "=" || c == "!" || c == "@"

fn is_digit_char(c: str) -> bool:
    if len(c) != 1:
        return false
    o = ord(c)
    return o >= 48 && o <= 57

fn calcsize(fmt: str) -> i32:
    total = 0
    count = 0
    have = false
    for i in 0..len(fmt):
        c = char_at(fmt, i)
        if c == " " || c == "\t":
            continue
        if is_endian(c):
            continue
        if is_digit_char(c):
            count = count * 10 + (ord(c) - 48)
            have = true
            continue
        size = char_size(c)
        if size <= 0:
            return -1
        n = 1
        if have:
            n = count
        if c == "s" && !have:
            n = 1
        total += size * n
        count = 0
        have = false
    return total

fn valid_format(fmt: str) -> bool:
    if len(fmt) == 0:
        return false
    return calcsize(fmt) >= 0

fn count_items(fmt: str) -> i32:
    items = 0
    count = 0
    have = false
    for i in 0..len(fmt):
        c = char_at(fmt, i)
        if c == " " || c == "\t":
            continue
        if is_endian(c):
            continue
        if is_digit_char(c):
            count = count * 10 + (ord(c) - 48)
            have = true
            continue
        if char_size(c) <= 0:
            return -1
        if c == "x":
            count = 0
            have = false
            continue
        if c == "s":
            items += 1
        elif have:
            items += count
        else:
            items += 1
        count = 0
        have = false
    return items

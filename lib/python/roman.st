// roman - Roman numeral text conversion
// Ported subset of Python's roman package.

// to_roman turns a number from 1 to 3999 into Roman numerals.
fn to_roman(n: i32) -> str:
    if n < 1 || n > 3999:
        return ""
    v = n
    out = ""
    while v >= 1000:
        out = out + "M"
        v -= 1000
    if v >= 900:
        out = out + "CM"
        v -= 900
    if v >= 500:
        out = out + "D"
        v -= 500
    if v >= 400:
        out = out + "CD"
        v -= 400
    while v >= 100:
        out = out + "C"
        v -= 100
    if v >= 90:
        out = out + "XC"
        v -= 90
    if v >= 50:
        out = out + "L"
        v -= 50
    if v >= 40:
        out = out + "XL"
        v -= 40
    while v >= 10:
        out = out + "X"
        v -= 10
    if v >= 9:
        out = out + "IX"
        v -= 9
    if v >= 5:
        out = out + "V"
        v -= 5
    if v >= 4:
        out = out + "IV"
        v -= 4
    while v >= 1:
        out = out + "I"
        v -= 1
    return out

fn letter_value(c: str) -> i32:
    if c == "I":
        return 1
    if c == "V":
        return 5
    if c == "X":
        return 10
    if c == "L":
        return 50
    if c == "C":
        return 100
    if c == "D":
        return 500
    if c == "M":
        return 1000
    return -1

// from_roman turns Roman numerals into a number, or -1 if the text is not valid.
fn from_roman(s: str) -> i32:
    if s == "":
        return -1
    total = 0
    prev = 0
    for i in 0..len(s):
        v = letter_value(char_at(s, i))
        if v < 0:
            return -1
        if v > prev && prev > 0:
            total += v - 2 * prev
        else:
            total += v
        prev = v
    if total < 1 || total > 3999:
        return -1
    if to_roman(total) != s:
        return -1
    return total

fn is_roman(s: str) -> bool:
    return from_roman(s) > 0

// add_roman adds two Roman numerals and gives the Roman sum text.
fn roman_subtract(a: str, b: str) -> str:
    va = from_roman(a)
    vb = from_roman(b)
    if va < 0 || vb < 0 || va <= vb:
        return ""
    return to_roman(va - vb)

fn roman_multiply(a: str, times: i32) -> str:
    if times <= 0:
        return ""
    v = from_roman(a)
    if v < 0:
        return ""
    prod = i64(v) * i64(times)
    if prod < 1 || prod > 3999:
        return ""
    return to_roman(i32(prod))

fn roman_compare(a: str, b: str) -> i32:
    va = from_roman(a)
    vb = from_roman(b)
    if va < 0 || vb < 0:
        return 0
    if va < vb:
        return -1
    if va > vb:
        return 1
    return 0

fn roman_next(s: str) -> str:
    v = from_roman(s)
    if v < 0 || v >= 3999:
        return ""
    return to_roman(v + 1)

fn roman_prev(s: str) -> str:
    v = from_roman(s)
    if v <= 1:
        return ""
    return to_roman(v - 1)

fn roman_min(a: str, b: str) -> str:
    va = from_roman(a)
    vb = from_roman(b)
    if va < 0 || vb < 0:
        return ""
    if va <= vb:
        return to_roman(va)
    return to_roman(vb)

fn roman_max(a: str, b: str) -> str:
    va = from_roman(a)
    vb = from_roman(b)
    if va < 0 || vb < 0:
        return ""
    if va >= vb:
        return to_roman(va)
    return to_roman(vb)

fn add_roman(a: str, b: str) -> str:
    va = from_roman(a)
    vb = from_roman(b)
    if va < 0 || vb < 0:
        return ""
    return to_roman(va + vb)

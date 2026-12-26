// cpp_algorithm - sorting and searching helpers on numbers and text
// Ported subset of C++ <algorithm>.

fn clamp_val(x: i32, lo: i32, hi: i32) -> i32:
    if x < lo:
        return lo
    if x > hi:
        return hi
    return x

fn median3(a: i32, b: i32, c: i32) -> i32:
    if a > b:
        t = a
        a = b
        b = t
    if b > c:
        t = b
        b = c
        c = t
    if a > b:
        t = a
        a = b
        b = t
    return b

fn lex_cmp(a: str, b: str) -> i32:
    n = len(a)
    if len(b) < n:
        n = len(b)
    for i in 0..n:
        ca = ord(char_at(a, i))
        cb = ord(char_at(b, i))
        if ca < cb:
            return -1
        if ca > cb:
            return 1
    if len(a) < len(b):
        return -1
    if len(a) > len(b):
        return 1
    return 0

fn digit_count(n: i32) -> i32:
    v = n
    if v < 0:
        v = -v
    if v == 0:
        return 1
    count = 0
    while v > 0:
        count += 1
        v = v / 10
    return count

fn is_sorted_digits(s: str) -> bool:
    if len(s) == 0:
        return false
    prev = -1
    for i in 0..len(s):
        c = ord(char_at(s, i))
        if c < 48 || c > 57:
            return false
        if c < prev:
            return false
        prev = c
    return true

fn clamp_decimal(x: f64, lo: f64, hi: f64) -> f64:
    if x < lo:
        return lo
    if x > hi:
        return hi
    return x

fn min3(a: i32, b: i32, c: i32) -> i32:
    m = a
    if b < m:
        m = b
    if c < m:
        m = c
    return m

fn max3(a: i32, b: i32, c: i32) -> i32:
    m = a
    if b > m:
        m = b
    if c > m:
        m = c
    return m

fn swap_case(s: str) -> str:
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if c >= "a" && c <= "z":
            out = out + upper(c)
        elif c >= "A" && c <= "Z":
            out = out + lower(c)
        else:
            out = out + c
    return out

fn lex_compare_ci(a: str, b: str) -> i32:
    return lex_cmp(lower(a), lower(b))

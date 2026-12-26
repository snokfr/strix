// cpp_iterator - index stepping and wrapping helpers
// Ported subset of C++ <iterator>.

fn cyclic_next(i: i32, size: i32) -> i32:
    if size <= 0:
        return 0
    if i < 0 || i >= size:
        return 0
    if i + 1 >= size:
        return 0
    return i + 1

fn cyclic_prev(i: i32, size: i32) -> i32:
    if size <= 0:
        return 0
    if i <= 0:
        return size - 1
    if i >= size:
        return size - 1
    return i - 1

fn clamp_index(i: i32, size: i32) -> i32:
    if size <= 0:
        return 0
    if i < 0:
        return 0
    if i >= size:
        return size - 1
    return i

fn steps_to(start: i32, end: i32, stride: i32) -> i32:
    if stride == 0:
        return 0
    if stride > 0:
        if end <= start:
            return 0
        d = end - start
        return (d + stride - 1) / stride
    if end >= start:
        return 0
    d = start - end
    s = -stride
    return (d + s - 1) / s

fn last_char(s: str) -> str:
    if len(s) == 0:
        return ""
    return char_at(s, len(s) - 1)

fn cyclic_advance(i: i32, size: i32, amount: i32) -> i32:
    if size <= 0:
        return 0
    n = i64(size)
    v = i64(i) % n
    if v < 0:
        v += n
    shift = i64(amount) % n
    if shift < 0:
        shift += n
    return i32((v + shift) % n)

fn cyclic_retreat(i: i32, size: i32, amount: i32) -> i32:
    if size <= 0:
        return 0
    n = i64(size)
    v = i64(i) % n
    if v < 0:
        v += n
    shift = i64(amount) % n
    if shift < 0:
        shift += n
    return i32((v - shift + n) % n)

fn cyclic_distance(from_index: i32, to_index: i32, size: i32) -> i32:
    if size <= 0:
        return 0
    n = i64(size)
    a = i64(from_index) % n
    if a < 0:
        a += n
    b = i64(to_index) % n
    if b < 0:
        b += n
    return i32((b - a + n) % n)

fn is_valid_index(i: i32, size: i32) -> bool:
    return size > 0 && i >= 0 && i < size

fn midpoint_index(lo: i32, hi: i32) -> i32:
    return i32((i64(lo) + i64(hi)) / i64(2))

fn linear_next(i: i32, size: i32) -> i32:
    if size <= 0 || i < 0 || i >= size - 1:
        return -1
    return i + 1

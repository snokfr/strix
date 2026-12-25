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

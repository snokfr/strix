// bitarray - bit helpers for 31-bit whole numbers (bitarray-inspired subset)
// Ported subset of bitarray.

fn mask_for(pos: i32) -> i32:
    if pos < 0 || pos > 30:
        return 0
    return 1 << pos

fn set_bit(value: i32, pos: i32) -> i32:
    m = mask_for(pos)
    if m == 0:
        return value
    return value | m

fn clear_bit(value: i32, pos: i32) -> i32:
    m = mask_for(pos)
    if m == 0:
        return value
    return value & ~m

fn toggle_bit(value: i32, pos: i32) -> i32:
    m = mask_for(pos)
    if m == 0:
        return value
    return value ^ m

fn test_bit(value: i32, pos: i32) -> bool:
    m = mask_for(pos)
    if m == 0:
        return false
    return (value & m) != 0

fn popcount(value: i32) -> i32:
    count = 0
    v = value
    for i in 0..32:
        if (v & 1) != 0:
            count += 1
        v = v >> 1
    return count

fn bit_string(value: i32, width: i32) -> str:
    if width < 0:
        width = 0
    if width > 31:
        width = 31
    out = ""
    for i in 0..width:
        pos = width - 1 - i
        if test_bit(value, pos):
            out = out + "1"
        else:
            out = out + "0"
    return out

fn any_bit(value: i32) -> bool:
    return (value & 2147483647) != 0

fn lowest_set_bit(value: i32) -> i32:
    v = value & 2147483647
    for pos in 0..31:
        if test_bit(v, pos):
            return pos
    return -1

fn highest_set_bit(value: i32) -> i32:
    v = value & 2147483647
    pos = 30
    while pos >= 0:
        if test_bit(v, pos):
            return pos
        pos -= 1
    return -1

fn shift_left(value: i32, n: i32) -> i32:
    if n <= 0:
        return value & 2147483647
    if n >= 31:
        return 0
    x = i64(value & 2147483647)
    return i32((x << i64(n)) & 2147483647)

fn count_zeros(value: i32, width: i32) -> i32:
    if width <= 0:
        return 0
    if width > 31:
        width = 31
    ones = 0
    for pos in 0..width:
        if test_bit(value, pos):
            ones += 1
    return width - ones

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

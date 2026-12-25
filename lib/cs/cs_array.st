// cs_array - index and range helpers
// Ported subset of .NET System.Array helpers.

fn reverse_index(index: i32, length: i32) -> i32:
    if index < 0 || index >= length:
        return -1
    return length - 1 - index

fn rotate_index(index: i32, shift: i32, length: i32) -> i32:
    if length <= 0 || index < 0 || index >= length:
        return -1
    s = ((shift % length) + length) % length
    return (index + s) % length

fn grow_capacity(current: i32) -> i32:
    if current <= 0:
        return 4
    if current > 1073741823:
        return current
    return current * 2

fn sum_range(start: i32, count: i32) -> i64:
    total: i64 = 0
    i = 0
    while i < count:
        total = total + i64(start + i)
        i += 1
    return total

fn count_multiples(limit: i32, upto: i32) -> i32:
    if limit <= 0 || upto < limit:
        return 0
    return upto / limit

fn clamp_index(index: i32, length: i32) -> i32:
    if index < 0:
        return 0
    if index >= length:
        return length - 1
    return index

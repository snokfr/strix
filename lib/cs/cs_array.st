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

fn wrap_index(index: i32, length: i32) -> i32:
    if length <= 0:
        return -1
    r = index % length
    if r < 0:
        r += length
    return r

fn is_valid_index(index: i32, length: i32) -> bool:
    return length > 0 && index >= 0 && index < length

fn range_count(start: i32, stop: i32, stride: i32) -> i32:
    if stride <= 0 || stop <= start:
        return 0
    return (stop - start + stride - 1) / stride

fn last_index(length: i32) -> i32:
    if length <= 0:
        return -1
    return length - 1

fn slice_count(length: i32, start: i32, stop: i32) -> i32:
    if length <= 0:
        return 0
    s = start
    e = stop
    if s < 0:
        s = 0
    if e < 0:
        e = 0
    if s > length:
        s = length
    if e > length:
        e = length
    if e <= s:
        return 0
    return e - s

fn sum_arithmetic(first: i32, count: i32, stride: i32) -> i64:
    if count <= 0:
        return 0
    return i64(count) * i64(first) + i64(stride) * i64(count) * i64(count - 1) / 2

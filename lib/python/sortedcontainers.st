// sortedcontainers - sorted-range helpers (sortedcontainers-inspired subset)
// Ported subset of sortedcontainers.

fn insert_pos(first: i32, inc: i32, count: i32, x: i32) -> i32:
    if count <= 0 || inc <= 0:
        return 0
    if x <= first:
        return 0
    idx = (x - first + inc - 1) / inc
    if idx > count:
        return count
    return idx

fn count_less(first: i32, inc: i32, count: i32, x: i32) -> i32:
    return insert_pos(first, inc, count, x)

fn contains_value(first: i32, inc: i32, count: i32, x: i32) -> bool:
    if count <= 0 || inc <= 0:
        return false
    if x < first:
        return false
    d = x - first
    if d % inc != 0:
        return false
    if d / inc >= count:
        return false
    return true

fn value_at(first: i32, inc: i32, index: i32) -> i32:
    return first + inc * index

fn median_value(first: i32, inc: i32, count: i32) -> f64:
    if count <= 0:
        return 0.0
    if count % 2 == 1:
        return f64(value_at(first, inc, count / 2))
    a = value_at(first, inc, count / 2 - 1)
    b = value_at(first, inc, count / 2)
    return (f64(a) + f64(b)) / 2.0

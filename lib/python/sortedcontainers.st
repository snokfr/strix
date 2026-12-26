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

// last_value gives the final value of the range, or 0 when empty.
fn last_value(first: i32, inc: i32, count: i32) -> i32:
    if count <= 0:
        return 0
    return first + inc * (count - 1)

// range_span gives last - first, or 0 for fewer than two values.
fn range_span(first: i32, inc: i32, count: i32) -> i32:
    if count <= 1:
        return 0
    return inc * (count - 1)

// index_of_value gives the range index of a value, or -1 when missing.
fn index_of_value(first: i32, inc: i32, count: i32, x: i32) -> i32:
    if !contains_value(first, inc, count, x):
        return -1
    return (x - first) / inc

// count_at_most counts values less than or equal to x.
fn count_at_most(first: i32, inc: i32, count: i32, x: i32) -> i32:
    if count <= 0 || inc <= 0 || x < first:
        return 0
    idx = (x - first) / inc + 1
    if idx > count:
        return count
    return idx

// sum_values adds all values in the arithmetic range as a 64-bit integer.
fn sum_values(first: i32, inc: i32, count: i32) -> i64:
    if count <= 0:
        return 0
    c = i64(count)
    f = i64(first)
    d = i64(inc)
    return c * (2 * f + (c - 1) * d) / 2

// value_nearest gives the range value closest to x (ties choose the lower).
fn value_nearest(first: i32, inc: i32, count: i32, x: i32) -> i32:
    if count <= 0 || inc <= 0:
        return 0
    if x <= first:
        return first
    last = first + inc * (count - 1)
    if x >= last:
        return last
    k = (x - first) / inc
    low = first + inc * k
    high = low + inc
    if x - low <= high - x:
        return low
    return high

// contains_range is true when some range value lies in [lo, hi].
fn contains_range(first: i32, inc: i32, count: i32, lo: i32, hi: i32) -> bool:
    if count <= 0 || inc <= 0 || hi < lo:
        return false
    if hi < first:
        return false
    last = first + inc * (count - 1)
    if lo > last:
        return false
    idx = insert_pos(first, inc, count, lo)
    if idx >= count:
        return false
    return value_at(first, inc, idx) <= hi

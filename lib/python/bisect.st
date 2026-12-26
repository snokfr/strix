// bisect - binary search over an arithmetic sequence
// Ported subset of Python's bisect library.

fn bisect_left_ap(start: i32, delta: i32, count: i32, target: i32) -> i32:
    if count <= 0:
        return 0
    if delta <= 0:
        return count
    lo = 0
    hi = count
    while lo < hi:
        mid = lo + (hi - lo) / 2
        if start + mid * delta < target:
            lo = mid + 1
        else:
            hi = mid
    return lo

fn bisect_right_ap(start: i32, delta: i32, count: i32, target: i32) -> i32:
    if count <= 0:
        return 0
    if delta <= 0:
        return count
    lo = 0
    hi = count
    while lo < hi:
        mid = lo + (hi - lo) / 2
        if start + mid * delta <= target:
            lo = mid + 1
        else:
            hi = mid
    return lo

fn contains_ap(start: i32, delta: i32, count: i32, target: i32) -> bool:
    if delta <= 0:
        return false
    idx = bisect_left_ap(start, delta, count, target)
    if idx >= count:
        return false
    return start + idx * delta == target

fn insert_index(start: i32, delta: i32, count: i32, value: i32) -> i32:
    return bisect_left_ap(start, delta, count, value)

fn search_steps(count: i32) -> i32:
    if count <= 1:
        return 0
    steps = 0
    n = count
    while n > 1:
        n = (n + 1) / 2
        steps += 1
    return steps

fn value_at(start: i32, delta: i32, index: i32) -> i32:
    return start + index * delta

fn index_of_ap(start: i32, delta: i32, count: i32, target: i32) -> i32:
    if delta <= 0 || count <= 0:
        return -1
    idx = bisect_left_ap(start, delta, count, target)
    if idx < count && start + idx * delta == target:
        return idx
    return -1

fn closest_index(start: i32, delta: i32, count: i32, target: i32) -> i32:
    if delta <= 0 || count <= 0:
        return -1
    pos = bisect_left_ap(start, delta, count, target)
    if pos <= 0:
        return 0
    if pos >= count:
        return count - 1
    lo = start + (pos - 1) * delta
    hi = start + pos * delta
    if target - lo <= hi - target:
        return pos - 1
    return pos

fn last_value(start: i32, delta: i32, count: i32) -> i32:
    if count <= 0:
        return start
    return start + (count - 1) * delta

fn ap_sum(start: i32, delta: i32, count: i32) -> i64:
    if count <= 0:
        return 0
    last = i64(start) + i64(count - 1) * i64(delta)
    return (i64(count) * (i64(start) + last)) / i64(2)

fn any_in_range(start: i32, delta: i32, count: i32, lo: i32, hi: i32) -> bool:
    if count <= 0 || delta <= 0 || hi < lo:
        return false
    idx = bisect_left_ap(start, delta, count, lo)
    if idx >= count:
        return false
    return start + idx * delta <= hi

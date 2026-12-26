// heapq - index arithmetic for a binary heap
// Ported subset of Python's heapq library.

fn parent(i: i32) -> i32:
    if i <= 0:
        return -1
    return (i - 1) / 2

fn left_child(i: i32) -> i32:
    if i < 0:
        return -1
    return 2 * i + 1

fn right_child(i: i32) -> i32:
    if i < 0:
        return -1
    return 2 * i + 2

fn heap_depth(n: i32) -> i32:
    if n < 1:
        return 0
    d = 0
    x = n
    while x > 1:
        x = x / 2
        d += 1
    return d

fn sift_up_steps(i: i32) -> i32:
    steps = 0
    x = i
    while x > 0:
        x = parent(x)
        steps += 1
    return steps

fn sift_down_steps(i: i32, n: i32) -> i32:
    if i < 0 || i >= n:
        return 0
    steps = 0
    x = i
    while true:
        c = left_child(x)
        if c >= n:
            return steps
        x = c
        steps += 1
    return steps

fn children_count(i: i32, n: i32) -> i32:
    if n <= 0 || i < 0 || i >= n:
        return 0
    li = i64(i) * 2 + 1
    ri = li + 1
    count = 0
    if li < i64(n):
        count += 1
    if ri < i64(n):
        count += 1
    return count

fn is_leaf(i: i32, n: i32) -> bool:
    if n <= 0 || i < 0 || i >= n:
        return false
    return i64(i) * 2 + 1 >= i64(n)

fn last_parent(n: i32) -> i32:
    if n <= 1:
        return -1
    return parent(n - 1)

fn heap_height(n: i32) -> i32:
    return heap_depth(n)

fn subtree_size(i: i32, n: i32) -> i32:
    if n <= 0 || i < 0 || i >= n:
        return 0
    count = 0
    lo = i64(i)
    hi = i64(i)
    limit = i64(n)
    while lo < limit:
        if hi >= limit:
            hi = limit - 1
        count += i32(hi - lo + 1)
        lo = lo * 2 + 1
        hi = hi * 2 + 2
    return count

// heapdict - binary min-heap index and shape helpers
// Ported subset of Python's heapdict library.

fn parent_index(index: i32) -> i32:
    if index <= 0:
        return -1
    return (index - 1) / 2

fn left_child(index: i32) -> i32:
    if index < 0:
        return -1
    return index * 2 + 1

fn right_child(index: i32) -> i32:
    if index < 0:
        return -1
    return index * 2 + 2

fn children_count(index: i32, size: i32) -> i32:
    if index < 0 || index >= size:
        return 0
    count = 0
    if index * 2 + 1 < size:
        count += 1
    if index * 2 + 2 < size:
        count += 1
    return count

fn last_parent(size: i32) -> i32:
    if size < 2:
        return -1
    return size / 2 - 1

fn leaf_count(size: i32) -> i32:
    if size <= 0:
        return 0
    return (size + 1) / 2

fn heap_height(size: i32) -> i32:
    if size <= 0:
        return 0
    h = 0
    n = size
    while n > 0:
        h += 1
        n = n / 2
    return h

fn depth_of(index: i32) -> i32:
    if index <= 0:
        return 0
    d = 0
    n = index
    while n > 0:
        d += 1
        n = (n - 1) / 2
    return d

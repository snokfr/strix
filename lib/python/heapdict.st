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

fn is_valid_parent(index: i32, size: i32) -> bool:
    if index < 0 || size < 2:
        return false
    return index <= last_parent(size)

fn is_leaf(index: i32, size: i32) -> bool:
    if index < 0 || index >= size:
        return false
    return children_count(index, size) == 0

fn subtree_height(index: i32, size: i32) -> i32:
    if index < 0 || index >= size:
        return 0
    left = left_child(index)
    right = right_child(index)
    hl = 0
    hr = 0
    if left < size:
        hl = subtree_height(left, size)
    if right < size:
        hr = subtree_height(right, size)
    if hl > hr:
        return 1 + hl
    return 1 + hr

fn level_start(depth: i32) -> i32:
    if depth < 0 || depth > 30:
        return -1
    n = 1
    for i in 0..depth:
        n = n * 2
    return n - 1

fn level_size(depth: i32) -> i32:
    if depth < 0 || depth > 30:
        return 0
    n = 1
    for i in 0..depth:
        n = n * 2
    return n

fn path_to_root(index: i32) -> str:
    if index < 0:
        return ""
    out = str(index)
    cur = index
    while cur > 0:
        cur = parent_index(cur)
        out = out + "," + str(cur)
    return out

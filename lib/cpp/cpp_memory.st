// cpp_memory - alignment and offset helpers
// Ported subset of C++ <memory>.

fn align_up(value: i64, alignment: i64) -> i64:
    if alignment <= 0:
        return value
    r = value % alignment
    if r == 0:
        return value
    if value >= 0:
        return value + (alignment - r)
    return value - r

fn align_down(value: i64, alignment: i64) -> i64:
    if alignment <= 0:
        return value
    r = value % alignment
    return value - r

fn is_aligned(value: i64, alignment: i64) -> bool:
    if alignment <= 0:
        return false
    return value % alignment == 0

fn page_count(bytes: i64, page_size: i32) -> i64:
    if page_size <= 0 || bytes <= 0:
        return 0
    return (bytes + i64(page_size) - 1) / i64(page_size)

fn offset_of_index(i: i32, item_size: i32) -> i64:
    return i64(i) * i64(item_size)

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

fn bytes_between(a: i64, b: i64) -> i64:
    if b >= a:
        return b - a
    return a - b

fn next_power_of_two(n: i64) -> i64:
    if n <= 1:
        return 1
    p = i64(1)
    while p < n:
        if p > 4611686018427387903:
            return -1
        p = p * 2
    return p

fn is_power_of_two(n: i64) -> bool:
    if n <= 0:
        return false
    return (n & (n - 1)) == 0

fn page_offset(address: i64, page_size: i32) -> i32:
    if page_size <= 0:
        return 0
    ps = i64(page_size)
    r = address % ps
    if r < 0:
        r = r + ps
    return i32(r)

fn page_index(address: i64, page_size: i32) -> i64:
    if page_size <= 0:
        return 0
    ps = i64(page_size)
    q = address / ps
    if address < 0 && address % ps != 0:
        q -= 1
    return q

fn index_of_offset(offset: i64, item_size: i32) -> i32:
    if item_size <= 0 || offset < 0:
        return -1
    return i32(offset / i64(item_size))

fn checked_add(a: i64, b: i64) -> i64:
    max_val: i64 = 9223372036854775807
    min_val: i64 = -9223372036854775807 - i64(1)
    if b > 0 && a > max_val - b:
        return -1
    if b < 0 && a < min_val - b:
        return -1
    return a + b

fn ceil_div(a: i64, b: i64) -> i64:
    if b == 0:
        return 0
    x = a
    y = b
    if y < 0:
        x = -x
        y = -y
    q = x / y
    if x > 0 && x % y != 0:
        q += 1
    return q

fn offset_of_index(i: i32, item_size: i32) -> i64:
    return i64(i) * i64(item_size)

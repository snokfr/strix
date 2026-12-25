// h3 - simplified grid cell index helpers with resolution numbering
// Ported subset of Python's h3 library (simple grid indexing, not true H3 geometry).

fn encode_cell(res: i32, row: i32, col: i32) -> i64:
    if res < 0 || res > 15 || row < 0 || row > 999 || col < 0 || col > 999 {
        return -1
    }
    return i64(res) * i64(1000000) + i64(row) * i64(1000) + i64(col)

fn resolution(index: i64) -> i32:
    if index < 0 {
        return -1
    }
    return i32(index / i64(1000000))

fn row(index: i64) -> i32:
    if index < 0 {
        return -1
    }
    return i32((index / i64(1000)) % i64(1000))

fn col(index: i64) -> i32:
    if index < 0 {
        return -1
    }
    return i32(index % i64(1000))

fn is_valid(index: i64) -> bool:
    if index < 0 {
        return false
    }
    res = resolution(index)
    r = row(index)
    c = col(index)
    if res < 0 || res > 15 {
        return false
    }
    return r >= 0 && r <= 999 && c >= 0 && c <= 999

fn parent(index: i64) -> i64:
    if !is_valid(index) {
        return -1
    }
    res = resolution(index)
    if res == 0 {
        return index
    }
    return index - i64(1000000)

fn ring_size(radius: i32) -> i32:
    if radius < 0 {
        return 0
    }
    return 1 + 3 * radius * (radius + 1)

fn grid_distance(a: i64, b: i64) -> i32:
    if !is_valid(a) || !is_valid(b) {
        return -1
    }
    if resolution(a) != resolution(b) {
        return -1
    }
    return abs(row(a) - row(b)) + abs(col(a) - col(b))

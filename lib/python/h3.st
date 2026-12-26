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

fn _append_cell(out: str, cell: i64) -> str:
    if len(out) == 0 {
        return str(cell)
    }
    return out + "," + str(cell)

fn row_col(index: i64) -> str:
    if !is_valid(index) {
        return ""
    }
    return str(row(index)) + "," + str(col(index))

fn neighbor(index: i64, direction: str) -> i64:
    if !is_valid(index) {
        return -1
    }
    d = lower(trim(direction))
    r = row(index)
    c = col(index)
    res = resolution(index)
    if d == "n" || d == "north" || d == "up" {
        r -= 1
    } elif d == "s" || d == "south" || d == "down" {
        r += 1
    } elif d == "w" || d == "west" || d == "left" {
        c -= 1
    } elif d == "e" || d == "east" || d == "right" {
        c += 1
    } else {
        return -1
    }
    if r < 0 || r > 999 || c < 0 || c > 999 {
        return -1
    }
    return encode_cell(res, r, c)

fn neighbors(index: i64) -> str:
    if !is_valid(index) {
        return ""
    }
    res = resolution(index)
    r = row(index)
    c = col(index)
    out = ""
    if r > 0 {
        out = _append_cell(out, encode_cell(res, r - 1, c))
    }
    if r < 999 {
        out = _append_cell(out, encode_cell(res, r + 1, c))
    }
    if c > 0 {
        out = _append_cell(out, encode_cell(res, r, c - 1))
    }
    if c < 999 {
        out = _append_cell(out, encode_cell(res, r, c + 1))
    }
    return out

fn child(index: i64) -> i64:
    if !is_valid(index) {
        return -1
    }
    res = resolution(index)
    if res >= 15 {
        return -1
    }
    return encode_cell(res + 1, row(index), col(index))

fn same_resolution(a: i64, b: i64) -> bool:
    if !is_valid(a) || !is_valid(b) {
        return false
    }
    return resolution(a) == resolution(b)

fn cell_text(index: i64) -> str:
    if !is_valid(index) {
        return ""
    }
    return str(resolution(index)) + ":" + str(row(index)) + ":" + str(col(index))

fn chebyshev_distance(a: i64, b: i64) -> i32:
    if !is_valid(a) || !is_valid(b) {
        return -1
    }
    if resolution(a) != resolution(b) {
        return -1
    }
    dr = abs(row(a) - row(b))
    dc = abs(col(a) - col(b))
    if dr > dc {
        return dr
    }
    return dc

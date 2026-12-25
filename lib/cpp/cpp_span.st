// cpp_span - index range checks and text slices
// Ported subset of C++ <span>.

fn index_in_span(i: i32, start: i32, count: i32) -> bool:
    if count <= 0:
        return false
    return i >= start && i < start + count

fn span_overlap(start1: i32, count1: i32, start2: i32, count2: i32) -> bool:
    if count1 <= 0 || count2 <= 0:
        return false
    return start1 < start2 + count2 && start2 < start1 + count1

fn span_contains(start: i32, count: i32, pos: i32) -> bool:
    return index_in_span(pos, start, count)

fn span_len_from_ends(first: i32, last_exclusive: i32) -> i32:
    if last_exclusive <= first:
        return 0
    return last_exclusive - first

fn span_middle(start: i32, count: i32) -> i32:
    if count <= 0:
        return start
    return start + count / 2

fn slice_text(s: str, start: i32, count: i32) -> str:
    return substr(s, start, count)

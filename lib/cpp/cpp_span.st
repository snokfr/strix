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

fn span_clamp_index(i: i32, start: i32, count: i32) -> i32:
    if count <= 0:
        return start
    if i < start:
        return start
    last = start + count - 1
    if i > last:
        return last
    return i

fn span_take(start: i32, count: i32, total: i32) -> i32:
    if count <= 0 || total <= 0 || start >= total:
        return 0
    if start < 0:
        start = 0
    avail = total - start
    if count > avail:
        return avail
    return count

fn span_from_offset(start: i32, count: i32, offset: i32) -> i32:
    if count <= 0 || offset <= 0:
        return start
    if offset >= count:
        return start + count
    return start + offset

fn span_intersection_start(start1: i32, count1: i32, start2: i32, count2: i32) -> i32:
    if count1 <= 0 || count2 <= 0:
        return -1
    start = start1
    if start2 > start:
        start = start2
    end1 = start1 + count1
    end2 = start2 + count2
    end = end1
    if end2 < end:
        end = end2
    if start >= end:
        return -1
    return start

fn span_intersection_len(start1: i32, count1: i32, start2: i32, count2: i32) -> i32:
    start = span_intersection_start(start1, count1, start2, count2)
    if start < 0:
        return 0
    end1 = start1 + count1
    end2 = start2 + count2
    end = end1
    if end2 < end:
        end = end2
    return end - start

fn span_union_len(start1: i32, count1: i32, start2: i32, count2: i32) -> i32:
    if count1 <= 0 && count2 <= 0:
        return 0
    if count1 <= 0:
        return count2
    if count2 <= 0:
        return count1
    start = start1
    if start2 < start:
        start = start2
    end1 = start1 + count1
    end2 = start2 + count2
    end = end1
    if end2 > end:
        end = end2
    return end - start

fn span_last_index(start: i32, count: i32) -> i32:
    if count <= 0:
        return start - 1
    return start + count - 1

fn slice_text(s: str, start: i32, count: i32) -> str:
    return substr(s, start, count)

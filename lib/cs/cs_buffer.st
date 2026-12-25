// cs_buffer - block and alignment helpers
// Ported subset of .NET System.Buffer alignment helpers.

fn round_up(value: i32, block: i32) -> i32:
    if block <= 0 || value < 0:
        return value
    rem = value % block
    if rem == 0:
        return value
    return value + (block - rem)

fn align_down(value: i32, block: i32) -> i32:
    if block <= 0 || value < 0:
        return value
    return value - (value % block)

fn bytes_remaining(total: i32, offset: i32) -> i32:
    if offset < 0:
        return total
    if offset >= total:
        return 0
    return total - offset

fn block_index(index: i32, block: i32) -> i32:
    if block <= 0 || index < 0:
        return 0
    return index / block

fn offset_in_block(index: i32, block: i32) -> i32:
    if block <= 0 || index < 0:
        return 0
    return index % block

fn clamp_length(length: i32, capacity: i32) -> i32:
    if length < 0:
        return 0
    if length > capacity:
        return capacity
    return length

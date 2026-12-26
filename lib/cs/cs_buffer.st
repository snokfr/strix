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

// is_aligned is true when value is a non-negative multiple of block.
fn is_aligned(value: i32, block: i32) -> bool:
    return block > 0 && value >= 0 && value % block == 0

// block_count gives the number of blocks needed for total units.
fn block_count(total: i32, block: i32) -> i32:
    if total <= 0 || block <= 0:
        return 0
    return i32((i64(total) + i64(block) - 1) / i64(block))

// padding_needed gives extra units needed to reach the next block boundary.
fn padding_needed(total: i32, block: i32) -> i32:
    if total < 0 || block <= 0:
        return 0
    rem = total % block
    if rem == 0:
        return 0
    return block - rem

// last_block_offset gives the offset of the final unit inside its block.
fn last_block_offset(total: i32, block: i32) -> i32:
    if total <= 0 || block <= 0:
        return 0
    return (total - 1) % block

// align_up_long rounds a non-negative i64 up to a block multiple.
fn align_up_long(value: i64, block: i32) -> i64:
    if value < 0 || block <= 0:
        return value
    b = i64(block)
    rem = value % b
    if rem == 0:
        return value
    return value + (b - rem)

// align_down_long rounds a non-negative i64 down to a block multiple.
fn align_down_long(value: i64, block: i32) -> i64:
    if value < 0 || block <= 0:
        return value
    return value - value % i64(block)

// block_span counts blocks touched by a range starting at start.
fn block_span(start: i32, length: i32, block: i32) -> i32:
    if length <= 0 || block <= 0:
        return 0
    s = start
    if s < 0:
        s = 0
    off = s % block
    total = i64(off) + i64(length)
    blocks = (total + i64(block) - 1) / i64(block)
    if blocks > 2147483647:
        return 2147483647
    return i32(blocks)

// clamp_block_size keeps a positive block size no larger than max_block.
fn clamp_block_size(block: i32, max_block: i32) -> i32:
    if block <= 0:
        return 1
    if max_block > 0 && block > max_block:
        return max_block
    return block

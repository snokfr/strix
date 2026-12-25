// cs_progress - progress bar text helpers
// Ported subset of .NET progress reporting helpers.

fn percent_done(done: i32, total: i32) -> i32:
    if total <= 0:
        return 0
    p = done * 100 / total
    if p < 0:
        return 0
    if p > 100:
        return 100
    return p

fn filled_blocks(done: i32, total: i32, width: i32) -> i32:
    if total <= 0 || width <= 0:
        return 0
    f = done * width / total
    if f < 0:
        return 0
    if f > width:
        return width
    return f

fn progress_bar(done: i32, total: i32, width: i32) -> str:
    filled = filled_blocks(done, total, width)
    bar = ""
    i = 0
    while i < width:
        if i < filled:
            bar = bar + "#"
        else:
            bar = bar + "-"
        i += 1
    return "[" + bar + "] " + str(percent_done(done, total)) + "%"

fn spinner_frame(tick: i32) -> str:
    frames = "|/-\\"
    idx = ((tick % 4) + 4) % 4
    return char_at(frames, idx)

fn eta_seconds(total: i32, done: i32, elapsed: i32) -> i32:
    remaining = total - done
    if remaining <= 0 || done <= 0 || elapsed <= 0:
        return 0
    return i32(i64(remaining) * i64(elapsed) / i64(done))

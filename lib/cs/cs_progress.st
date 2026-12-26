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

fn percent_text(done: i32, total: i32) -> str:
    return str(percent_done(done, total)) + "%"

fn _csp_duration(seconds: i32) -> str:
    if seconds < 0:
        return "-" + _csp_duration(-seconds)
    if seconds == 0:
        return "0s"
    left = seconds
    out = ""
    days = left / 86400
    if days > 0:
        out = str(days) + "d"
        left = left % 86400
    hours = left / 3600
    if hours > 0:
        if out != "":
            out = out + " "
        out = out + str(hours) + "h"
        left = left % 3600
    mins = left / 60
    if mins > 0:
        if out != "":
            out = out + " "
        out = out + str(mins) + "m"
        left = left % 60
    if left > 0:
        if out != "":
            out = out + " "
        out = out + str(left) + "s"
    return out

fn elapsed_text(seconds: i32) -> str:
    return _csp_duration(seconds)

fn eta_text(total: i32, done: i32, elapsed: i32) -> str:
    return _csp_duration(eta_seconds(total, done, elapsed))

fn is_complete(done: i32, total: i32) -> bool:
    return total > 0 && done >= total

fn unfilled_blocks(done: i32, total: i32, width: i32) -> i32:
    if width <= 0:
        return 0
    f = filled_blocks(done, total, width)
    u = width - f
    if u < 0:
        return 0
    if u > width:
        return width
    return u

fn advance_done(done: i32, total: i32, delta: i32) -> i32:
    v = done + delta
    if v < 0:
        return 0
    if total > 0 && v > total:
        return total
    return v

fn bar_styled(done: i32, total: i32, width: i32, fill: str, empty: str) -> str:
    w = width
    if w < 0:
        w = 0
    fc = "#"
    ec = "-"
    if len(fill) > 0:
        fc = char_at(fill, 0)
    if len(empty) > 0:
        ec = char_at(empty, 0)
    filled = filled_blocks(done, total, w)
    bar = ""
    for i in 0..w:
        if i < filled:
            bar = bar + fc
        else:
            bar = bar + ec
    return "[" + bar + "] " + str(percent_done(done, total)) + "%"

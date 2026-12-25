// tqdm - progress bar text (tqdm-inspired subset, no printing)
// Ported subset of tqdm.

fn bar(progress: i32, total: i32, width: i32) -> str:
    if width < 1:
        width = 1
    if total <= 0:
        total = 1
    if progress < 0:
        progress = 0
    if progress > total:
        progress = total
    filled = progress * width / total
    return "[" + repeat("#", filled) + repeat("-", width - filled) + "]"

fn percent_text(progress: i32, total: i32) -> str:
    if total <= 0:
        return "0%"
    p = progress * 100 / total
    if p < 0:
        p = 0
    if p > 100:
        p = 100
    return "{p}%"

fn clock(seconds: i32) -> str:
    if seconds < 0:
        seconds = 0
    m = seconds / 60
    s = seconds % 60
    if s < 10:
        return "{m}:0{s}"
    return "{m}:{s}"

fn rate_text(done: i32, seconds: i32) -> str:
    if seconds <= 0:
        seconds = 1
    r = done / seconds
    return "{r} it/s"

fn progress_line(progress: i32, total: i32, width: i32) -> str:
    return bar(progress, total, width) + " " + percent_text(progress, total)

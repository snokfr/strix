// tqdm - progress bar text (tqdm-inspired subset, no printing)
// Ported subset of tqdm. All calls return text; print it yourself.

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

// elapsed_text formats milliseconds as M:SS (or H:MM:SS after an hour).
fn elapsed_text(elapsed_ms: i32) -> str:
    if elapsed_ms < 0:
        elapsed_ms = 0
    total = elapsed_ms / 1000
    h = total / 3600
    m = (total % 3600) / 60
    s = total % 60
    if h > 0:
        return "{h}:" + pad_start(str(m), 2, "0") + ":" + pad_start(str(s), 2, "0")
    return "{m}:" + pad_start(str(s), 2, "0")

// eta_text estimates the remaining time from the progress and elapsed ms.
fn eta_text(progress: i32, total: i32, elapsed_ms: i32) -> str:
    if progress <= 0 || total <= 0 || elapsed_ms <= 0:
        return "?"
    if progress >= total:
        return "0:00"
    remaining_ms = i64(total - progress) * i64(elapsed_ms) / i64(progress)
    return elapsed_text(i32(remaining_ms))

// rate_text_ms gives whole items per second from a millisecond duration.
fn rate_text_ms(done: i32, elapsed_ms: i32) -> str:
    if elapsed_ms <= 0:
        elapsed_ms = 1
    per = i64(done) * 1000 / i64(elapsed_ms)
    return "{per} it/s"

// format_progress is a full one-line status: bar, percent, count, rate, ETA.
fn format_progress(progress: i32, total: i32, width: i32, elapsed_ms: i32) -> str:
    return bar(progress, total, width) + " " + percent_text(progress, total) + " " + str(progress) + "/" + str(total) + " " + rate_text_ms(progress, elapsed_ms) + " eta " + eta_text(progress, total, elapsed_ms)

fn format_progress_label(progress: i32, total: i32, width: i32, elapsed_ms: i32, label: str) -> str:
    if label == "":
        return format_progress(progress, total, width, elapsed_ms)
    return label + ": " + format_progress(progress, total, width, elapsed_ms)

fn remaining_count(progress: i32, total: i32) -> i32:
    if total <= 0:
        return 0
    if progress <= 0:
        return total
    if progress >= total:
        return 0
    return total - progress

fn progress_ratio(progress: i32, total: i32) -> f64:
    if total <= 0:
        return 0.0
    if progress <= 0:
        return 0.0
    if progress >= total:
        return 1.0
    return f64(progress) / f64(total)

// eta_seconds gives the remaining seconds, or -1 when it cannot estimate.
fn eta_seconds(progress: i32, total: i32, elapsed_ms: i32) -> i32:
    if progress <= 0 || total <= 0 || elapsed_ms <= 0:
        return -1
    if progress >= total:
        return 0
    rem = i64(total - progress) * i64(elapsed_ms) / i64(progress) / i64(1000)
    return i32(rem)

fn rate_value(done: i32, elapsed_ms: i32) -> f64:
    if elapsed_ms <= 0:
        elapsed_ms = 1
    return f64(done) * 1000.0 / f64(elapsed_ms)

fn clock_hms(seconds: i32) -> str:
    if seconds < 0:
        seconds = 0
    h = seconds / 3600
    m = (seconds % 3600) / 60
    s = seconds % 60
    return pad_start(str(h), 2, "0") + ":" + pad_start(str(m), 2, "0") + ":" + pad_start(str(s), 2, "0")

fn format_count(progress: i32, total: i32) -> str:
    return str(progress) + "/" + str(total)

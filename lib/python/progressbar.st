// progressbar - text progress bars, timers, and spinner frames
// Ported subset of Python's progressbar library.

fn clamp_percent(percent: i32) -> i32:
    p = percent
    if p < 0:
        p = 0
    if p > 100:
        p = 100
    return p

fn bar(percent: i32, width: i32) -> str:
    p = clamp_percent(percent)
    w = width
    if w < 1:
        w = 1
    filled = (p * w + 50) / 100
    body = ""
    for i in 0..w:
        if i < filled:
            body = body + "#"
        else:
            body = body + "-"
    return "[" + body + "] " + str(p) + "%"

fn bar_dots(percent: i32, width: i32) -> str:
    p = clamp_percent(percent)
    w = width
    if w < 1:
        w = 1
    filled = (p * w) / 100
    body = ""
    for i in 0..w:
        if i < filled:
            body = body + "@"
        else:
            body = body + "."
    return body

fn percent_of(part: i32, total: i32) -> i32:
    if total <= 0:
        return 0
    num = i64(part) * i64(100) + i64(total) / i64(2)
    p = i32(num / i64(total))
    return clamp_percent(p)

fn elapsed_text(seconds: i32) -> str:
    s = seconds
    if s < 0:
        s = 0
    h = s / 3600
    m = (s % 3600) / 60
    sec = s % 60
    out = ""
    if h > 0:
        out = str(h) + "h "
    if h > 0 || m > 0:
        out = out + str(m) + "m "
    return out + str(sec) + "s"

fn eta_text(done: i32, total: i32, total_seconds: i32) -> str:
    if total <= 0 || done >= total:
        return "0s"
    left = total - done
    if left < 0:
        left = 0
    secs = i32((i64(total_seconds) * i64(left) + i64(total) / i64(2)) / i64(total))
    return elapsed_text(secs)

fn spinner_frame(tick: i32) -> str:
    frames = "|/-" + chr(92)
    idx = tick % 4
    if idx < 0:
        idx += 4
    return char_at(frames, idx)

fn counter_text(done: i32, total: i32) -> str:
    return str(done) + "/" + str(total)

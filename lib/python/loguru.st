// loguru - log level helpers and one-line log records
// Ported subset of Python's loguru library.

fn level_number(level: str) -> i32:
    n = lower(trim(level))
    if n == "trace":
        return 5
    if n == "debug":
        return 10
    if n == "info":
        return 20
    if n == "success":
        return 25
    if n == "warning" || n == "warn":
        return 30
    if n == "error":
        return 40
    if n == "critical" || n == "fatal":
        return 50
    return 0

fn level_name(number: i32) -> str:
    if number == 5:
        return "TRACE"
    if number == 10:
        return "DEBUG"
    if number == 20:
        return "INFO"
    if number == 25:
        return "SUCCESS"
    if number == 30:
        return "WARNING"
    if number == 40:
        return "ERROR"
    if number == 50:
        return "CRITICAL"
    return "UNKNOWN"

fn is_error(level: str) -> bool:
    return level_number(level) >= 40

fn should_log(level: str, min_level: str) -> bool:
    a = level_number(level)
    b = level_number(min_level)
    return a > 0 && b > 0 && a >= b

fn log_line(level: str, message: str) -> str:
    name = upper(trim(level))
    return name + " | " + message

fn log_record(level: str, module: str, message: str) -> str:
    return log_line(level, module + " - " + message)

fn stack_line(fn_name: str, line: i32, message: str) -> str:
    return "in " + fn_name + ":" + str(line) + " - " + message

fn level_color(level: str) -> str:
    n = level_number(level)
    if n == 5:
        return "gray"
    if n == 10:
        return "blue"
    if n == 20:
        return "green"
    if n == 25:
        return "cyan"
    if n == 30:
        return "yellow"
    if n == 40:
        return "red"
    if n == 50:
        return "magenta"
    return "white"

fn is_warning(level: str) -> bool:
    return level_number(level) == 30

fn is_fatal(level: str) -> bool:
    return level_number(level) >= 50

fn level_between(level: str, low: str, high: str) -> bool:
    n = level_number(level)
    a = level_number(low)
    b = level_number(high)
    if n <= 0 || a <= 0 || b <= 0:
        return false
    if a > b:
        t = a
        a = b
        b = t
    return n >= a && n <= b

fn _elapsed_text(ms: i32) -> str:
    msec = ms
    if msec < 0:
        msec = 0
    total = msec / 1000
    h = total / 3600
    m = (total % 3600) / 60
    s = total % 60
    return pad_start(str(h), 2, "0") + ":" + pad_start(str(m), 2, "0") + ":" + pad_start(str(s), 2, "0") + "." + pad_start(str(msec % 1000), 3, "0")

fn log_timed(level: str, module: str, message: str, elapsed_ms: i32) -> str:
    return _elapsed_text(elapsed_ms) + " | " + log_record(level, module, message)

fn filter_line(line: str, min_level: str) -> bool:
    bar = index_of(line, "|")
    if bar < 0:
        return false
    tag = trim(substr(line, 0, bar))
    return should_log(tag, min_level)

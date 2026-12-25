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

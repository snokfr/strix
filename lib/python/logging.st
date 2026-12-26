// logging - full stateless log levels, record formats, filters, stream, file, and rotating handlers
// Ported subset of Python's logging library (stateless core; no global logger registry).

// Levels (same numbers as Python's logging module).
fn notset_level() -> i32:
    return 0

fn debug_level() -> i32:
    return 10

fn info_level() -> i32:
    return 20

fn warning_level() -> i32:
    return 30

fn error_level() -> i32:
    return 40

fn critical_level() -> i32:
    return 50

// level_number reads a level name, ignoring case and outer spaces. "WARN" and
// "FATAL" are aliases. Unknown names give -1.
fn level_number(name: str) -> i32:
    n = lower(trim(name))
    if n == "notset":
        return 0
    if n == "debug":
        return 10
    if n == "info":
        return 20
    if n == "warning" || n == "warn":
        return 30
    if n == "error":
        return 40
    if n == "critical" || n == "fatal":
        return 50
    return -1

fn level_number_or(name: str, fallback: i32) -> i32:
    n = level_number(name)
    if n < 0:
        return fallback
    return n

// level_name turns a level number into text. Unknown numbers give "Level N".
fn level_name(level: i32) -> str:
    if level == 0:
        return "NOTSET"
    if level == 10:
        return "DEBUG"
    if level == 20:
        return "INFO"
    if level == 30:
        return "WARNING"
    if level == 40:
        return "ERROR"
    if level == 50:
        return "CRITICAL"
    return "Level " + str(level)

fn is_valid_level(name: str) -> bool:
    return level_number(name) >= 0

// level_values lists the built-in levels as "NAME=number" pairs.
fn level_values() -> str:
    return "NOTSET=0,DEBUG=10,INFO=20,WARNING=30,ERROR=40,CRITICAL=50"

// is_enabled tells whether a record at `level` passes a threshold. Negative
// levels are not enabled.
fn is_enabled(level: i32, threshold: i32) -> bool:
    if level < 0 || threshold < 0:
        return false
    return level >= threshold

fn is_enabled_name(level: str, threshold: str) -> bool:
    lv = level_number(level)
    th = level_number(threshold)
    if lv < 0 || th < 0:
        return false
    return lv >= th

// ---- Time (UTC) ----

fn _floor_div(a: i64, b: i64) -> i64:
    q = a / b
    neg_a = a < 0
    neg_b = b < 0
    if a % b != 0 && neg_a != neg_b:
        q -= 1
    return q

fn _pad2(n: i32) -> str:
    return pad_start(str(n), 2, "0")

fn _pad3(n: i32) -> str:
    return pad_start(str(n), 3, "0")

fn _pad4(n: i32) -> str:
    return pad_start(str(n), 4, "0")

fn _civil_from_days(z: i64) -> str:
    z += 719468
    era = _floor_div(z, 146097)
    doe = z - era * 146097
    yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
    y = yoe + era * 400
    doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
    mp = (5 * doy + 2) / 153
    d = doy - (153 * mp + 2) / 5 + 1
    m = mp - 9
    if mp < 10:
        m = mp + 3
    if m <= 2:
        y += 1
    return _pad4(i32(y)) + "-" + _pad2(i32(m)) + "-" + _pad2(i32(d))

// format_time turns Unix seconds into "YYYY-MM-DD HH:MM:SS" in UTC.
fn format_time(epoch_seconds: i64) -> str:
    days = _floor_div(epoch_seconds, 86400)
    tod = epoch_seconds - days * 86400
    hh = i32(tod / 3600)
    mm = i32((tod - i64(hh) * 3600) / 60)
    ss = i32(tod - i64(hh) * 3600 - i64(mm) * 60)
    return _civil_from_days(days) + " " + _pad2(hh) + ":" + _pad2(mm) + ":" + _pad2(ss)

fn _millis(epoch_ms: i64) -> i32:
    sec = _floor_div(epoch_ms, 1000)
    return i32(epoch_ms - sec * 1000)

// format_asctime turns Unix milliseconds into Python's asctime form:
// "YYYY-MM-DD HH:MM:SS,mmm" in UTC.
fn format_asctime(epoch_ms: i64) -> str:
    sec = _floor_div(epoch_ms, 1000)
    return format_time(sec) + "," + _pad3(_millis(epoch_ms))

fn _format_created(epoch_ms: i64) -> str:
    sec = _floor_div(epoch_ms, 1000)
    ms = _millis(epoch_ms)
    if epoch_ms < 0 && ms > 0:
        return "-" + str(0 - (sec + 1)) + "." + _pad3(1000 - ms)
    return str(sec) + "." + _pad3(ms)

// now_text gives the current UTC time in asctime form.
fn now_text() -> str:
    return format_asctime(time_ms())

// now_seconds_text gives the current UTC time in "YYYY-MM-DD HH:MM:SS" form.
fn now_seconds_text() -> str:
    return format_time(time_now())

// ---- Formatting ----

// basic_format is Python's short default record template.
fn basic_format() -> str:
    return "%(levelname)s:%(name)s:%(message)s"

// default_format adds the UTC time to the short template.
fn default_format() -> str:
    return "%(asctime)s %(levelname)s:%(name)s:%(message)s"

fn format_basic(level: i32, logger: str, message: str) -> str:
    return level_name(level) + ":" + logger + ":" + message

fn _is_format_code(code: str) -> bool:
    return code == "s" || code == "r" || code == "d" || code == "i" || code == "f"

fn _hex2(n: i32) -> str:
    digits = "0123456789abcdef"
    return char_at(digits, n / 16) + char_at(digits, n % 16)

fn _repr_text(s: str) -> str:
    bs = chr(92)
    sq = "'"
    out = sq
    for i in 0..len(s):
        c = char_at(s, i)
        if c == bs:
            out += bs + bs
        elif c == sq:
            out += bs + sq
        elif c == "\n":
            out += bs + "n"
        elif c == "\r":
            out += bs + "r"
        elif c == "\t":
            out += bs + "t"
        elif ord(c) < 32 || ord(c) == 127:
            out += bs + "x" + _hex2(ord(c))
        else:
            out += c
    return out + sq

fn _apply_format(code: str, value: str) -> str:
    if code == "r":
        return _repr_text(value)
    if code == "d" || code == "i":
        return str(parse_int(value))
    if code == "f":
        return str(parse_float(value))
    return value

// format_message fills the first %s, %r, %d, %i, or %f in a template with one
// value. Write %% for a literal percent sign. Extra placeholders stay as they
// are. %d and %i read whole-number text; %f reads decimal text. Width and
// precision flags are not supported.
fn format_message(template: str, value: str) -> str:
    out = ""
    used = false
    i = 0
    n = len(template)
    while i < n:
        c = char_at(template, i)
        if c == "%" && i + 1 < n:
            code = char_at(template, i + 1)
            if code == "%":
                out += "%"
                i += 2
                continue
            if _is_format_code(code):
                if !used:
                    out += _apply_format(code, value)
                    used = true
                else:
                    out += "%" + code
                i += 2
                continue
        out += c
        i += 1
    return out

// format_values is Python-style % formatting with several values. Pass the
// values joined by "|", in order, like format_values("%s:%d", "port|8080").
// %s, %r, %d, %i, and %f are supported; %% is a literal percent sign. A value
// cannot contain "|"; missing values become empty text and extra values are
// ignored. Width and precision flags are not supported.
fn format_values(template: str, values: str) -> str:
    out = ""
    vi = 0
    i = 0
    n = len(template)
    while i < n:
        c = char_at(template, i)
        if c == "%" && i + 1 < n:
            code = char_at(template, i + 1)
            if code == "%":
                out += "%"
                i += 2
                continue
            if _is_format_code(code):
                v = split_get(values, "|", vi)
                vi += 1
                out += _apply_format(code, v)
                i += 2
                continue
            out += "%" + code
            i += 2
            continue
        out += c
        i += 1
    return out

fn _is_template_field(field: str) -> bool:
    if field == "asctime" || field == "created" || field == "msecs":
        return true
    if field == "levelname" || field == "levelno" || field == "name":
        return true
    if field == "message" || field == "funcName" || field == "lineno":
        return true
    return false

fn _template_field(field: str, level: i32, logger: str, message: str, epoch_ms: i64, func: str, line: i32) -> str:
    if field == "asctime":
        return format_asctime(epoch_ms)
    if field == "created":
        return _format_created(epoch_ms)
    if field == "msecs":
        return str(_millis(epoch_ms))
    if field == "levelname":
        return level_name(level)
    if field == "levelno":
        return str(level)
    if field == "name":
        return logger
    if field == "message":
        return message
    if field == "funcName":
        return func
    if field == "lineno":
        return str(line)
    return ""

// format_record fills a Python-style template such as default_format().
// Supported fields: asctime, created, msecs, levelname, levelno, name,
// message, funcName, and lineno. Conversions s, d, and r are accepted.
// Unknown fields stay as written. %% gives a literal percent sign.
fn format_record(template: str, level: i32, logger: str, message: str, epoch_ms: i64, func: str, line: i32) -> str:
    out = ""
    i = 0
    n = len(template)
    while i < n:
        c = char_at(template, i)
        if c == "%" && i + 1 < n && char_at(template, i + 1) == "%":
            out += "%"
            i += 2
            continue
        if c == "%" && i + 1 < n && char_at(template, i + 1) == "(":
            rest = substr(template, i + 2, n - i - 2)
            close = index_of(rest, ")")
            if close >= 0:
                field = substr(rest, 0, close)
                conv_at = i + 2 + close + 1
                if conv_at < n && _is_template_field(field):
                    conv = char_at(template, conv_at)
                    if conv == "s" || conv == "d" || conv == "r":
                        val = _template_field(field, level, logger, message, epoch_ms, func, line)
                        if conv == "r":
                            out += _repr_text(val)
                        else:
                            out += val
                        i = conv_at + 1
                        continue
        out += c
        i += 1
    return out

// format_record_named takes level names; an unknown name uses NOTSET (0).
fn format_record_named(template: str, level: str, logger: str, message: str, epoch_ms: i64, func: str, line: i32) -> str:
    lv = level_number_or(level, 0)
    return format_record(template, lv, logger, message, epoch_ms, func, line)

fn _json_escape(s: str) -> str:
    bs = chr(92)
    dq = chr(34)
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        o = ord(c)
        if c == dq:
            out += bs + dq
        elif c == bs:
            out += bs + bs
        elif c == "\n":
            out += bs + "n"
        elif c == "\r":
            out += bs + "r"
        elif c == "\t":
            out += bs + "t"
        elif o < 32:
            out += bs + "u00" + _hex2(o)
        else:
            out += c
    return out

// format_json gives one compact JSON log line. Text is escaped for JSON;
// control bytes below 32 become \u00XX escapes.
fn format_json(level: i32, logger: str, message: str, epoch_ms: i64, func: str, line: i32) -> str:
    dq = chr(34)
    opened = "\{"
    closed = "\}"
    out = opened + dq + "asctime" + dq + ":" + dq + _json_escape(format_asctime(epoch_ms)) + dq
    out += "," + dq + "levelname" + dq + ":" + dq + _json_escape(level_name(level)) + dq
    out += "," + dq + "levelno" + dq + ":" + str(level)
    out += "," + dq + "name" + dq + ":" + dq + _json_escape(logger) + dq
    out += "," + dq + "message" + dq + ":" + dq + _json_escape(message) + dq
    out += "," + dq + "funcName" + dq + ":" + dq + _json_escape(func) + dq
    out += "," + dq + "lineno" + dq + ":" + str(line) + closed
    return out

fn log_line(level: i32, logger: str, message: str) -> str:
    return format_basic(level, logger, message)

// ---- Logger convenience calls ----

fn debug(logger: str, message: str) -> str:
    return format_basic(10, logger, message)

fn info(logger: str, message: str) -> str:
    return format_basic(20, logger, message)

fn warning(logger: str, message: str) -> str:
    return format_basic(30, logger, message)

fn warn(logger: str, message: str) -> str:
    return format_basic(30, logger, message)

fn error(logger: str, message: str) -> str:
    return format_basic(40, logger, message)

fn critical(logger: str, message: str) -> str:
    return format_basic(50, logger, message)

fn fatal(logger: str, message: str) -> str:
    return format_basic(50, logger, message)

// ---- Filters ----

// emit_if returns a basic log line when the record passes the threshold, or ""
// when it is filtered out.
fn emit_if(threshold: i32, level: i32, logger: str, message: str) -> str:
    if !is_enabled(level, threshold):
        return ""
    return format_basic(level, logger, message)

fn emit_named_if(threshold: str, level: str, logger: str, message: str) -> str:
    if !is_enabled_name(level, threshold):
        return ""
    return format_basic(level_number(level), logger, message)

// filter_record returns text when the record passes, or "" when it is filtered.
fn filter_record(threshold: i32, level: i32, text: str) -> str:
    if !is_enabled(level, threshold):
        return ""
    return text

// ---- Stream handlers (return the text; the caller prints it) ----

fn stream_simple(threshold: i32, level: i32, logger: str, message: str) -> str:
    line = emit_if(threshold, level, logger, message)
    if line == "":
        return ""
    return line + "\n"

fn stream_named(threshold: str, level: str, logger: str, message: str) -> str:
    line = emit_named_if(threshold, level, logger, message)
    if line == "":
        return ""
    return line + "\n"

fn stream_record(threshold: i32, level: i32, template: str, logger: str, message: str, epoch_ms: i64, func: str, line: i32) -> str:
    if !is_enabled(level, threshold):
        return ""
    return format_record(template, level, logger, message, epoch_ms, func, line) + "\n"

fn stream_json(threshold: i32, level: i32, logger: str, message: str, epoch_ms: i64, func: str, line: i32) -> str:
    if !is_enabled(level, threshold):
        return ""
    return format_json(level, logger, message, epoch_ms, func, line) + "\n"

// ---- File handlers ----

// append_line adds one line to a file, always with a newline at the end.
fn append_line(path: str, line: str) -> bool:
    return append_file(path, line + "\n")

// log_file writes one formatted record to a file when it passes the threshold.
// It gives true when the record was written or filtered out, and false when
// the file could not be written.
fn log_file(path: str, threshold: i32, level: i32, template: str, logger: str, message: str, epoch_ms: i64, func: str, line: i32) -> bool:
    if !is_enabled(level, threshold):
        return true
    return append_file(path, format_record(template, level, logger, message, epoch_ms, func, line) + "\n")

// log_file_named is the simple file handler with names for levels:
// log_file_named(path, "info", "warning", "app", "disk almost full").
// Unknown level names give false. A filtered record gives true and writes nothing.
fn log_file_named(path: str, threshold: str, level: str, logger: str, message: str) -> bool:
    th = level_number(threshold)
    lv = level_number(level)
    if th < 0 || lv < 0:
        return false
    if lv < th:
        return true
    return append_file(path, format_basic(lv, logger, message) + "\n")

// log_now writes a record with the current UTC time and default_format().
fn log_now(path: str, threshold: i32, level: i32, logger: str, message: str) -> bool:
    return log_file(path, threshold, level, default_format(), logger, message, time_ms(), "log_now", 0)

// log_at writes a record with a time you pass in (Unix milliseconds).
fn log_at(path: str, threshold: i32, level: i32, logger: str, message: str, epoch_ms: i64) -> bool:
    return log_file(path, threshold, level, default_format(), logger, message, epoch_ms, "log_at", 0)

// ---- Rotating file handlers ----

// rotate_file shifts path to path.1, path.1 to path.2, and so on, keeping
// `backups` old files. It gives true when rotation ran or there was no file,
// and false for backups < 1 or a failed write/remove.
fn rotate_file(path: str, backups: i32) -> bool:
    if backups <= 0:
        return false
    if !file_exists(path):
        return true
    i = backups - 1
    while i >= 1:
        src = path + "." + str(i)
        if file_exists(src):
            if !write_file(path + "." + str(i + 1), read_file(src)):
                return false
            if !remove_file(src):
                return false
        i -= 1
    if !write_file(path + ".1", read_file(path)):
        return false
    return remove_file(path)

// log_rotating writes a formatted record and rotates the file when the new
// line would make it larger than max_bytes. backups is the number of old files
// to keep. max_bytes <= 0 or backups <= 0 turns rotation off (plain append).
// A filtered record gives true and writes nothing.
fn log_rotating(path: str, max_bytes: i64, backups: i32, threshold: i32, level: i32, template: str, logger: str, message: str, epoch_ms: i64, func: str, line: i32) -> bool:
    if !is_enabled(level, threshold):
        return true
    text = format_record(template, level, logger, message, epoch_ms, func, line) + "\n"
    if max_bytes <= 0 || backups <= 0:
        return append_file(path, text)
    size = file_size(path)
    if size >= 0 && size + i64(len(text)) > max_bytes:
        if !rotate_file(path, backups):
            return false
    return append_file(path, text)

// log_rotating_simple is log_rotating with default_format() and the current
// UTC time.
fn log_rotating_simple(path: str, max_bytes: i64, backups: i32, threshold: i32, level: i32, logger: str, message: str) -> bool:
    return log_rotating(path, max_bytes, backups, threshold, level, default_format(), logger, message, time_ms(), "log_rotating_simple", 0)

// ---- Record inspection and formatting helpers ----

fn _all_digits(s: str) -> bool:
    if s == "":
        return false
    for i in 0..len(s):
        c = char_at(s, i)
        if c < "0" || c > "9":
            return false
    return true

// parse_level accepts a level name or a non-negative whole number as text.
// Unknown names and negative or malformed numbers give -1.
fn parse_level(value: str) -> i32:
    t = trim(value)
    if t == "":
        return -1
    if _all_digits(t):
        return parse_int(t)
    return level_number(t)

// level_bucket maps any level number to its nearest standard bucket name.
fn level_bucket(level: i32) -> str:
    if level < 0:
        return ""
    if level == 0:
        return "notset"
    if level < 20:
        return "debug"
    if level < 30:
        return "info"
    if level < 40:
        return "warning"
    if level < 50:
        return "error"
    return "critical"

fn _kv_needs_quote(s: str) -> bool:
    if s == "":
        return true
    for i in 0..len(s):
        c = char_at(s, i)
        if c == " " || c == "=" || c == "\"" || c == "\\" || c == "\t" || c == "\n":
            return true
    return false

fn _kv_escape(s: str) -> str:
    bs = chr(92)
    dq = chr(34)
    out = ""
    for i in 0..len(s):
        c = char_at(s, i)
        if c == bs || c == dq:
            out += bs + c
        elif c == "\n":
            out += bs + "n"
        elif c == "\t":
            out += bs + "t"
        else:
            out += c
    return out

// format_kv renders a key=value pair for log fields. Values with spaces,
// quotes, backslashes, or control blanks are quoted and escaped.
fn format_kv(key: str, value: str) -> str:
    if _kv_needs_quote(value):
        return key + "=" + chr(34) + _kv_escape(value) + chr(34)
    return key + "=" + value

// record_fields lists the template fields format_record understands.
fn record_fields() -> str:
    return "asctime,created,msecs,levelname,levelno,name,message,funcName,lineno"

// template_fields lists supported fields used by a template, once each, in
// order of first use, joined by commas.
fn template_fields(template: str) -> str:
    out = ""
    seen = ""
    i = 0
    n = len(template)
    while i + 2 < n:
        if char_at(template, i) == "%" && char_at(template, i + 1) == "(":
            rest = substr(template, i + 2, n - i - 2)
            close = index_of(rest, ")")
            if close > 0:
                field = substr(rest, 0, close)
                key = "," + field + ","
                if _is_template_field(field) && index_of(seen, key) < 0:
                    seen += key
                    if out != "":
                        out += ","
                    out += field
                i = i + 2 + close + 1
                continue
        i += 1
    return out

// strip_timestamp removes a leading "YYYY-MM-DD HH:MM:SS " from a line.
fn strip_timestamp(line: str) -> str:
    if len(line) >= 20 && char_at(line, 4) == "-" && char_at(line, 7) == "-" && char_at(line, 10) == " " && char_at(line, 13) == ":" && char_at(line, 16) == ":":
        return substr(line, 20, len(line) - 20)
    return line

// count_records counts non-empty lines in multi-line log text.
fn count_records(text: str) -> i32:
    if text == "":
        return 0
    count = 0
    start = 0
    for i in 0..=len(text):
        if i == len(text) || char_at(text, i) == "\n":
            if trim(substr(text, start, i - start)) != "":
                count += 1
            start = i + 1
    return count

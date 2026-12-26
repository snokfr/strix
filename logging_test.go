package main

import (
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"testing"
)

// TestCLILoggingLibrary builds and runs a program that uses every public
// function of the full logging library. It checks levels, formatters,
// %-formatting, templates, JSON lines, filters, stream handlers, file
// handlers, and rotating files.
func TestCLILoggingLibrary(t *testing.T) {
	if _, err := exec.LookPath("gcc"); err != nil {
		t.Skip("gcc not found")
	}
	dir := t.TempDir()
	dataDir := t.TempDir()
	src := writeFile(t, dir, "logging_use.st", `use logging
d = env("STRIX_LOG_DIR")
print(logging.notset_level(), logging.debug_level(), logging.info_level(), logging.warning_level(), logging.error_level(), logging.critical_level())
print(logging.level_number(" WARN "), logging.level_number("Fatal"), logging.level_number("debug"), logging.level_number("NOTSET"), logging.level_number("nope"))
print(logging.level_number_or("nope", 42), logging.level_number_or("info", 42))
print(logging.level_name(0), logging.level_name(10), logging.level_name(20), logging.level_name(30), logging.level_name(40), logging.level_name(50), logging.level_name(15))
print(logging.level_values())
print(logging.is_valid_level("DEBUG"), logging.is_valid_level("nope"), logging.is_enabled(30, 30), logging.is_enabled(29, 30))
print(logging.is_enabled(30, 0), logging.is_enabled(-1, -1), logging.is_enabled_name("WARN", "info"), logging.is_enabled_name("info", "warning"), logging.is_enabled_name("nope", "info"))
print(logging.format_time(0), "|", logging.format_time(1700000000), "|", logging.format_time(-1))
print(logging.format_asctime(1700000000123), logging.format_asctime(-1))
print(logging.now_text() != "", logging.now_seconds_text() != "", logging.now_text() != logging.format_asctime(0))
print(logging.basic_format())
print(logging.default_format())
print(logging.format_basic(20, "app", "hello"))
print(logging.format_message("a=%s b=%r c=%d d=%i e=%f %% f=%s", "x"))
print(logging.format_message("%s %s", "one"))
print(logging.format_message("no marks", "x"), "|", logging.format_message("100%% %q", "x"))
print(logging.format_values("%s/%d/%r/%f/%%/%q", "a|7|z|2.5"))
print(logging.format_record(logging.default_format(), 30, "app", "disk low", 1700000000123, "main", 42))
print(logging.format_record("%(asctime)s|%(created)s|%(msecs)d|%(levelname)s|%(levelno)d|%(name)s|%(message)s|%(funcName)s|%(lineno)d|%%|%(nope)s", 40, "app", "boom", 0, "run", 7))
print(logging.format_record("%(message)r", 20, "app", "hi", 0, "f", 1))
print(logging.format_record_named(logging.basic_format(), "warn", "app", "named", 0, "f", 1))
print(logging.format_record("%(created)s", 20, "app", "m", -1, "f", 1), logging.format_record("%(created)s", 20, "app", "m", -1500, "f", 1), logging.format_record("%(created)s", 20, "app", "m", -1000, "f", 1))
print(logging.format_record("%(message)r", 20, "app", "a" + chr(1) + "b", 0, "f", 1))
print(logging.format_record_named(logging.basic_format(), "nope", "app", "m", 0, "f", 1))
print(logging.format_values("%s-%d-%s", "a|b"), "|", logging.format_values("%s-%s", "x"), "|", logging.format_values("%s", "x|y"))
jm = "q" + chr(34) + "b" + chr(92) + "s" + chr(10) + "n" + chr(9) + "t" + chr(1) + "c"
print(logging.format_json(40, "app", jm, 0, "run", 7))
print(logging.log_line(20, "app", "line"))
print(logging.debug("a", "d"))
print(logging.info("a", "i"))
print(logging.warning("a", "w"))
print(logging.warn("a", "w2"))
print(logging.error("a", "e"))
print(logging.critical("a", "c"))
print(logging.fatal("a", "f"))
print(logging.emit_if(30, 20, "a", "no") == "", logging.emit_if(20, 20, "a", "yes"))
print(logging.emit_named_if("warn", "info", "a", "no") == "", logging.emit_named_if("info", "warn", "a", "yes"))
print(logging.filter_record(30, 30, "keep"), logging.filter_record(30, 20, "drop") == "")
print(logging.stream_simple(20, 20, "a", "ok") == "INFO:a:ok" + chr(10), logging.stream_simple(30, 20, "a", "x") == "")
print(logging.stream_named("info", "error", "a", "e") == "ERROR:a:e" + chr(10), logging.stream_named("error", "info", "a", "x") == "")
print(logging.stream_record(20, 20, logging.basic_format(), "a", "r", 0, "f", 1) == "INFO:a:r" + chr(10), logging.stream_record(30, 20, logging.basic_format(), "a", "r", 0, "f", 1) == "")
print(logging.stream_json(20, 20, "a", "j", 0, "f", 1) == logging.format_json(20, "a", "j", 0, "f", 1) + chr(10), logging.stream_json(30, 20, "a", "j", 0, "f", 1) == "")
p = path_join(d, "app.log")
print(logging.append_line(p, "first"))
print(logging.append_line(path_join(d, "no_dir/nope.log"), "x") == false)
lf = logging.log_file(p, 20, 10, logging.basic_format(), "app", "filtered", 0, "f", 1)
print(lf, read_file(p) == "first" + chr(10))
print(logging.log_file(p, 20, 20, logging.basic_format(), "app", "second", 0, "f", 2))
ln1 = logging.log_file_named(p, "warning", "info", "app", "skip")
ln2 = logging.log_file_named(p, "warning", "error", "app", "err")
print(ln1, ln2)
print(logging.log_file_named(p, "bad", "error", "app", "x"), logging.log_file_named(p, "info", "bad", "app", "x"))
print(logging.log_at(p, 0, 30, "app", "at", 1700000000000))
ln3 = logging.log_now(path_join(d, "missing/nope.log"), 0, 20, "app", "x")
ln4 = logging.log_now(p, 50, 10, "app", "skip")
print(ln3 == false, ln4 == true)
want_log = "first" + chr(10) + "INFO:app:second" + chr(10) + "ERROR:app:err" + chr(10) + "2023-11-14 22:13:20,000 WARNING:app:at" + chr(10)
print(read_file(p) == want_log)
rp = path_join(d, "r.log")
rot0 = logging.rotate_file(rp, 2)
rot1 = logging.rotate_file(rp, 0)
print(rot0, rot1)
frot = logging.log_rotating(rp, 30, 2, 20, 10, logging.basic_format(), "app", "skip", 0, "f", 1)
print(frot, file_size(rp) == -1)
print(logging.log_rotating(rp, 30, 2, 20, 20, logging.basic_format(), "app", "line one", 0, "f", 1))
print(logging.log_rotating(rp, 30, 2, 20, 20, logging.basic_format(), "app", "line two", 0, "f", 2))
print(read_file(rp) == "INFO:app:line two" + chr(10), read_file(rp + ".1") == "INFO:app:line one" + chr(10))
print(logging.log_rotating(rp, 30, 2, 20, 20, logging.basic_format(), "app", "line three", 0, "f", 3))
print(read_file(rp) == "INFO:app:line three" + chr(10), read_file(rp + ".1") == "INFO:app:line two" + chr(10), read_file(rp + ".2") == "INFO:app:line one" + chr(10))
print(logging.log_rotating(rp, 0, 2, 20, 20, logging.basic_format(), "app", "x", 0, "f", 4))
print(read_file(rp) == "INFO:app:line three" + chr(10) + "INFO:app:x" + chr(10))
rs = logging.log_rotating_simple(rp, 10, 1, 0, 50, "app", "now") == true
print(rs, read_file(rp + ".1") == "INFO:app:line three" + chr(10) + "INFO:app:x" + chr(10))
print(file_size(rp) > 0)
np = path_join(d, "nr.log")
nr1 = logging.log_rotating(np, 5, 0, 20, 20, logging.basic_format(), "app", "aaaaaaaa", 0, "f", 1)
nr2 = logging.log_rotating(np, 5, 0, 20, 20, logging.basic_format(), "app", "bbbbbbbb", 0, "f", 2)
print(nr1, nr2, read_file(np) == "INFO:app:aaaaaaaa" + chr(10) + "INFO:app:bbbbbbbb" + chr(10), file_size(np + ".1") == -1)
rz = logging.rotate_file(rp, 2)
print(rz, read_file(rp) == "", read_file(rp + ".2") == "INFO:app:line three" + chr(10) + "INFO:app:x" + chr(10))
print(logging.rotate_file(rp, 2))
`)
	exe := filepath.Join(dir, "logging_use.exe")
	if runtime.GOOS != "windows" {
		exe = filepath.Join(dir, "logging_use")
	}
	code, _, errOut := runCLI(t, src, "-o", exe)
	if code != 0 || errOut != "" {
		t.Fatalf("build: code=%d stderr=%q", code, errOut)
	}
	cmd := exec.Command(exe)
	cmd.Env = append(os.Environ(), "STRIX_LOG_DIR="+filepath.ToSlash(dataDir))
	out, err := cmd.CombinedOutput()
	if err != nil {
		t.Fatalf("run: %v\n%s", err, out)
	}
	got := strings.ReplaceAll(string(out), "\r\n", "\n")
	want := strings.Join([]string{
		"0 10 20 30 40 50",
		"30 50 10 0 -1",
		"42 20",
		"NOTSET DEBUG INFO WARNING ERROR CRITICAL Level 15",
		"NOTSET=0,DEBUG=10,INFO=20,WARNING=30,ERROR=40,CRITICAL=50",
		"true false true false",
		"true false true false false",
		"1970-01-01 00:00:00 | 2023-11-14 22:13:20 | 1969-12-31 23:59:59",
		"2023-11-14 22:13:20,123 1969-12-31 23:59:59,999",
		"true true true",
		"%(levelname)s:%(name)s:%(message)s",
		"%(asctime)s %(levelname)s:%(name)s:%(message)s",
		"INFO:app:hello",
		"a=x b=%r c=%d d=%i e=%f % f=%s",
		"one %s",
		"no marks | 100% %q",
		"a/7/'z'/2.5/%/%q",
		"2023-11-14 22:13:20,123 WARNING:app:disk low",
		"1970-01-01 00:00:00,000|0.000|0|ERROR|40|app|boom|run|7|%|%(nope)s",
		"'hi'",
		"WARNING:app:named",
		"-0.001 -1.500 -1.000",
		`'a\x01b'`,
		"NOTSET:app:m",
		"a-0- | x- | x",
		`{"asctime":"1970-01-01 00:00:00,000","levelname":"ERROR","levelno":40,"name":"app","message":"q\"b\\s\nn\tt\u0001c","funcName":"run","lineno":7}`,
		"INFO:app:line",
		"DEBUG:a:d",
		"INFO:a:i",
		"WARNING:a:w",
		"WARNING:a:w2",
		"ERROR:a:e",
		"CRITICAL:a:c",
		"CRITICAL:a:f",
		"true INFO:a:yes",
		"true WARNING:a:yes",
		"keep true",
		"true true",
		"true true",
		"true true",
		"true true",
		"true",
		"true",
		"true true",
		"true",
		"true true",
		"false false",
		"true",
		"true true",
		"true",
		"true false",
		"true true",
		"true",
		"true",
		"true true",
		"true",
		"true true true",
		"true",
		"true",
		"true true",
		"true",
		"true true true true",
		"true true true",
		"true",
	}, "\n") + "\n"
	if got != want {
		t.Errorf("output differs\n--- got ---\n%s--- want ---\n%s", got, want)
	}
}

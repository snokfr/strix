// Fidelity fixture: checks real outputs from old and new libraries.
// Exits 1 on the first wrong result, or prints FIDELITY OK.
use math
use base64
use roman
use json
use validators
use pystruct
use cpp_algorithm
use cpp_numeric
use cpp_bitset
use cs_linq
use stringcase
use semver
use webcolors
use mimetypes
use pathvalidate
use textdistance
use soundex
use anytree
use networkx
use base58
use zlib
use geopy
use mibian
use convertdate
use babel
use periodictable
use jellyfish
use humanfriendly
use croniter
use inflection
use isodate
use xmltodict
use quopri
use filetype
use base62
use shortuuid
use bitmath
use iso4217
use pycountry
use pytimeparse
use aniso8601
use fuzzywuzzy
use rapidfuzz
use logging
use pytrie
use bidict
use frozendict

fn check(ok: bool, label: str):
    if !ok:
        print("FAIL", label)
        exit(1)

check(math.gcd(48, 18) == 6, "math.gcd")
check(math.isqrt(50) == 7, "math.isqrt")
check(base64.encode("strix") == "c3RyaXg=", "base64.encode")
check(base64.decode("c3RyaXg=") == "strix", "base64.decode")
check(roman.to_roman(1994) == "MCMXCIV", "roman.to_roman")
check(roman.from_roman("MCMXCIV") == 1994, "roman.from_roman")
check(json.is_valid("[1, 2, 3]"), "json.is_valid true")
check(!json.is_valid("[1,"), "json.is_valid false")
check(validators.is_email("ada@example.com"), "validators.is_email")
check(validators.is_url("https://example.com"), "validators.is_url")
check(pystruct.calcsize("3i") == 12, "pystruct.calcsize")
check(cpp_algorithm.clamp_val(120, 0, 100) == 100, "cpp_algorithm.clamp_val")
check(cpp_numeric.sum_range(1, 100) == 5050, "cpp_numeric.sum_range")
check(cpp_bitset.bit_count(i64(255)) == 8, "cpp_bitset.bit_count")
check(cs_linq.sum_to(100) == 5050, "cs_linq.sum_to")
check(stringcase.to_snake("HelloWorld test") == "hello_world_test", "stringcase.to_snake")
check(stringcase.to_pascal("hello-world") == "HelloWorld", "stringcase.to_pascal")
check(semver.compare("1.2.3", "1.2.4") == -1, "semver.compare patch")
check(semver.compare("2.0.0-alpha", "2.0.0") == -1, "semver.compare prerelease")
check(webcolors.rgb_to_hex(255, 128, 0) == "#ff8000", "webcolors.rgb_to_hex")
check(webcolors.hex_to_rgb_text("#ff8000") == "255,128,0", "webcolors.hex_to_rgb_text")
check(mimetypes.guess_type("a/b/photo.JPG") == "image/jpeg", "mimetypes.guess_type path")
check(mimetypes.guess_type("photo.JPG") == "image/jpeg", "mimetypes.guess_type bare")
check(mimetypes.strip_extension("a/b.tar.gz") == "a/b.tar", "mimetypes.strip_extension path")
check(mimetypes.strip_extension("notes.txt") == "notes", "mimetypes.strip_extension bare")
check(mimetypes.extension_of("archive.tar.gz") == "gz", "mimetypes.extension_of bare")
check(mimetypes.extension_of("dir.d/file") == "", "mimetypes.extension_of folder dot")
check(pathvalidate.ensure_extension("notes", "md") == "notes.md", "pathvalidate.ensure_extension")
check(!pathvalidate.is_safe_relative_path("../x"), "pathvalidate.is_safe_relative_path")
check(textdistance.levenshtein("kitten", "sitting") == 3, "textdistance.levenshtein")
check(soundex.soundex_code("Robert") == "R163", "soundex Robert")
check(soundex.soundex_code("Tymczak") == "T522", "soundex Tymczak")
check(anytree.depth("a/b/c") == 2, "anytree.depth")
check(anytree.join_path("a/b", "c") == "a/b/c", "anytree.join_path")
check(networkx.complete_edges(i64(5)) == 10, "networkx.complete_edges")
check(networkx.is_tree(i64(5), i64(4)), "networkx.is_tree")
check(base58.encode(i64(1234)) == "NH", "base58.encode")
check(base58.decode("NH") == 1234, "base58.decode")
check(zlib.crc32("123456789") == 3421780262, "zlib.crc32")
check(zlib.crc32_hex("123456789") == "cbf43926", "zlib.crc32_hex")
check(zlib.adler32_hex("Wikipedia") == "11e60398", "zlib.adler32_hex")
check(abs(geopy.haversine_km(40.7128, -74.0060, 34.0522, -118.2437) - 3935.75) < 1.0, "geopy.haversine_km")
check(abs(mibian.call_price(100.0, 100.0, 0.05, 0.2, 1.0) - 10.4506) < 0.01, "mibian.call_price")
check(convertdate.gregorian_to_jd(2000, 1, 1) == 2451545, "convertdate.gregorian_to_jd")
check(babel.group_int(i64(1234567)) == "1,234,567", "babel.group_int")
check(periodictable.symbol(79) == "Au", "periodictable.symbol")
check(periodictable.atomic_number("Au") == 79, "periodictable.atomic_number")
check(jellyfish.levenshtein_distance("kitten", "sitting") == 3, "jellyfish.levenshtein_distance")
check(humanfriendly.parse_size("1 KiB") == 1024, "humanfriendly.parse_size")
check(croniter.cron_matches(30, 4, 15, 1, 1, "30 4 15 1 *"), "croniter.cron_matches")

check(inflection.pluralize("child") == "children", "inflection.pluralize child")
check(inflection.pluralize("city") == "cities", "inflection.pluralize city")
check(inflection.camelize("hello_world", false) == "helloWorld", "inflection.camelize")
check(inflection.ordinalize(21) == "21st", "inflection.ordinalize 21")
check(inflection.ordinalize(12) == "12th", "inflection.ordinalize 12")
check(isodate.days_in_month(2024, 2) == 29, "isodate.days_in_month leap")
check(isodate.days_in_month(2023, 2) == 28, "isodate.days_in_month common")
check(isodate.is_valid_date("2024-02-29"), "isodate.is_valid_date true")
check(!isodate.is_valid_date("2023-02-29"), "isodate.is_valid_date false")
check(isodate.parse_duration("PT1H30M") == i64(5400), "isodate.parse_duration")
check(xmltodict.get_text("<note><body>hello</body></note>", "body") == "hello", "xmltodict.get_text")
check(xmltodict.has_tag("<note><body>hello</body></note>", "body"), "xmltodict.has_tag")
check(xmltodict.count_tag("<a><a></a></a>", "a") == 2, "xmltodict.count_tag")
check(xmltodict.wrap("a", "<b>x</b>") == "<a><b>x</b></a>", "xmltodict.wrap")
check(quopri.encode("a=b") == "a=3Db", "quopri.encode")
check(quopri.decode("a=3Db") == "a=b", "quopri.decode")
check(quopri.is_encoded("a=3Db"), "quopri.is_encoded true")
check(!quopri.is_encoded("a=b"), "quopri.is_encoded false")
check(filetype.kind("%PDF-1.4") == "pdf", "filetype.kind pdf")
check(filetype.extension("%PDF-1.4") == ".pdf", "filetype.extension pdf")
check(filetype.kind("GIF89a") == "gif", "filetype.kind gif")
check(base62.encode(i64(1234)) == "Ju", "base62.encode")
check(base62.decode("Ju") == i64(1234), "base62.decode")
check(base62.encode_fixed(i64(1234), 5) == "000Ju", "base62.encode_fixed")
check(shortuuid.uuid_like("0123456789abcdef0123456789abcdef") == "01234567-89ab-cdef-0123-456789abcdef", "shortuuid.uuid_like")
check(shortuuid.compact("01234567-89ab-cdef-0123-456789abcdef") == "0123456789abcdef0123456789abcdef", "shortuuid.compact")
check(bitmath.unit_factor("KiB") == i64(1024), "bitmath.unit_factor")
check(iso4217.currency_name("USD") == "US Dollar", "iso4217.currency_name")
check(iso4217.symbol("USD") == "$", "iso4217.symbol")
check(iso4217.minor_units("JPY") == 0, "iso4217.minor_units")
check(iso4217.is_currency("EUR") && !iso4217.is_currency("ZZZ"), "iso4217.is_currency")
check(pycountry.country_name("US") == "United States", "pycountry.country_name")
check(!pycountry.is_country("ZZ"), "pycountry.is_country false")
check(pytimeparse.parse_time_seconds("1h 30m") == 5400, "pytimeparse.parse_time_seconds")
check(pytimeparse.parse_time_seconds("01:02:03") == 3723, "pytimeparse.parse_time_seconds colon")
check(pytimeparse.format_hms(5400) == "01:30:00", "pytimeparse.format_hms")
check(pytimeparse.format_iso_duration(5400) == "PT1H30M", "pytimeparse.format_iso_duration")
check(aniso8601.iso_year("2024-02-29") == 2024, "aniso8601.iso_year")
check(aniso8601.valid_iso_date("2024-02-29") && !aniso8601.valid_iso_date("2023-02-29"), "aniso8601.valid_iso_date")
check(aniso8601.parse_duration("PT1H30M") == i64(5400), "aniso8601.parse_duration")
check(aniso8601.date_to_iso(2024, 2, 29) == "2024-02-29", "aniso8601.date_to_iso")
check(fuzzywuzzy.ratio_score("kitten", "sitting") == 57, "fuzzywuzzy.ratio_score")
check(fuzzywuzzy.best_match("apple", "banana|apple|pear") == "apple", "fuzzywuzzy.best_match")
check(fuzzywuzzy.partial_score("abc", "xxabcxx") == 100, "fuzzywuzzy.partial_score")
check(rapidfuzz.distance("kitten", "sitting") == 3, "rapidfuzz.distance")
check(abs(rapidfuzz.ratio("kitten", "sitting") - 0.571428) < 0.001, "rapidfuzz.ratio")
check(rapidfuzz.hamming("karolin", "kathrin") == 3, "rapidfuzz.hamming")
check(pytrie.is_prefix("ab", "abc") && !pytrie.is_prefix("bc", "abc"), "pytrie.is_prefix")
check(pytrie.longest_common_prefix("flower", "flow") == "flow", "pytrie.longest_common_prefix")
check(pytrie.split_prefix("foobar", "foo") == "bar", "pytrie.split_prefix")
check(bidict.get("a=1,b=2", "b") == "2", "bidict.get")
check(bidict.inverse("a=1,b=2") == "1=a,2=b", "bidict.inverse")
check(bidict.values("a=1,b=2") == "1,2" && bidict.size("a=1,b=2") == 2, "bidict.values/size")
check(frozendict.get("a=1,b=2", "b") == "2", "frozendict.get")
check(frozendict.put_new("a=1", "b", "2") == "a=1,b=2", "frozendict.put_new")
check(frozendict.remove_key("a=1,b=2", "a") == "b=2", "frozendict.remove_key")

// v8.0 built-ins: arguments, files, environment, HTTP, and safe GUI fallbacks.
check(arg_count() == 0, "arg_count empty")
check(arg_at(0) == "", "arg_at empty")
check(env("STRIX_FIDELITY_NOPE") == "", "env missing")
dir = env("STRIX_FIDELITY_DIR")
check(dir != "", "env present")
path = dir + "/fidelity_note.txt"
check(make_dir(dir + "/sub"), "make_dir")
check(write_file(dir + "/sub/inside.txt", "x"), "write in subdir")
check(read_file(dir + "/sub/inside.txt") == "x", "read in subdir")
ok = write_file(path, "hello")
check(ok, "write_file")
check(read_file(path) == "hello", "read_file")
check(file_exists(path), "file_exists")
ok = append_file(path, " world")
check(ok, "append_file")
check(read_file(path) == "hello world", "read_file after append")
ok = remove_file(path)
check(ok, "remove_file")
check(!file_exists(path), "file_exists after remove")
check(read_file(path) == "", "read_file missing")

url = env("STRIX_TEST_URL")
if url != "":
    body = http_get(url)
    check(body == "hello from server", "http_get")
    check(http_status() == 200, "http_status 200")
    check(http_error() == "", "http_error clean")
    posted = http_post(url + "/echo", "a=1", "application/x-test")
    check(posted == "ct=application/x-test|body=a=1", "http_post echo")
    check(http_status() == 200, "http_post status")
    missing = http_get(url + "/missing")
    check(missing == "missing page", "http_get 404 body")
    check(http_status() == 404, "http_status 404")
    bad = http_get("http://127.0.0.1:1/")
    check(bad == "", "http_get failure empty")
    check(http_status() == 0, "http_status failure")
    check(http_error() != "", "http_error failure")

check(gui_text(-1) == "", "gui_text no window")
check(gui_set_text(-1, "x") == false, "gui_set_text no window")
check(gui_wait() == -1, "gui_wait no window")
gui_close()

// v9.0 built-ins: text, arrays, URLs, folders, time, and random numbers.
check(replace("a-b-a", "a", "X") == "X-b-X", "replace")
check(count("a-b-a", "a") == 2 && count("aaaa", "aa") == 2, "count")
check(split_count("red,green,blue", ",") == 3, "split_count")
check(split_get("red,green,blue", ",", 1) == "green" && split_get("red,green,blue", ",", 9) == "", "split_get")
check(split_count("abc", "") == 1 && split_get("abc", "", 0) == "abc" && split_get("abc", "", 1) == "", "split empty")
check(pad_start("7", 3, "0") == "007" && pad_end("hi", 5, ".") == "hi...", "pad")
check(pad_start("long", 2, "0") == "long" && pad_start("7", 3, "") == "7", "pad no-op")
check(join_text(["a", "b", "c"], "-") == "a-b-c" && join_text(["one"], ",") == "one", "join")
nums = [5, 2, 9, 1]
sort(nums)
check(nums[0] == 1 && nums[1] == 2 && nums[2] == 5 && nums[3] == 9, "sort i32")
check(sum(nums) == 17, "sum i32")
words = ["pear", "apple", "fig"]
sort(words)
check(join_text(words, "|") == "apple|fig|pear", "sort str")
bs = [3000000000, 1, 2]
sort(bs)
bt = sum(bs)
check(bs[0] == 1 && bs[1] == 2 && bs[2] == 3000000000 && bt == 3000000003, "sort/sum i64")
ds = [2.5, 1.0]
sort(ds)
check(sum(ds) == 3.5, "sort/sum decimal")
check(url_escape("a b+c/d") == "a%20b%2Bc%2Fd", "url_escape")
check(url_unescape("a%20b+c%2Fd") == "a b c/d", "url_unescape")
check(path_join("a", "b") == "a/b" && path_join("a/", "b") == "a/b" && path_join("a/", "/b") == "a/b" && path_join("a", "//b") == "a/b", "path_join")
check(path_join("", "b") == "b" && path_join("a", "") == "a", "path_join empty")
root = path_join(dir, "tree")
make_dir(root)
make_dir(path_join(root, "sub"))
write_file(path_join(root, "b.txt"), "hi")
write_file(path_join(root, "sub/a.txt"), "x")
check(file_size(path_join(root, "b.txt")) == 2, "file_size")
check(file_size(root) == -1 && file_size(path_join(root, "none.txt")) == -1, "file_size missing/dir")
check(path_join(dir, "tree") != "" && root != "", "paths not empty")
check(read_dir(root) == "b.txt\nsub", "read_dir sorted")
check(read_dir(path_join(root, "none")) == "", "read_dir missing")
check(current_dir() != "", "current_dir")
remove_file(path_join(root, "b.txt"))
remove_file(path_join(root, "sub/a.txt"))
check(remove_dir(root) == false, "remove_dir non-empty")
check(remove_dir(path_join(root, "sub")) && remove_dir(root), "remove_dir")
random_seed(123)
v1 = random()
v2 = random()
random_seed(123)
r1 = random()
r2 = random()
check(v1 == r1 && v2 == r2 && v1 >= 0, "random seed repeat")
okr = true
for k in 0..20:
    rv = random_int(10, 20)
    if rv < 10 || rv > 20:
        okr = false
check(okr && random_int(5, 5) == 5, "random_int range")
t1 = time_now()
tm = time_ms()
check(t1 > 1700000000, "time_now")
check(tm > t1 * 1000 - 5000, "time_ms")
sleep_ms(2)
check(true, "sleep_ms")

// v10.0 logging library: levels, formats, filters, stream, file, and rotation.
check(logging.level_number(" WARN ") == 30 && logging.level_number("nope") == -1, "logging level_number")
check(logging.level_name(50) == "CRITICAL" && logging.level_name(15) == "Level 15", "logging level_name")
check(logging.is_enabled(30, 30) && !logging.is_enabled(20, 30) && logging.is_enabled_name("warn", "info"), "logging thresholds")
check(logging.format_time(0) == "1970-01-01 00:00:00" && logging.format_time(-1) == "1969-12-31 23:59:59", "logging format_time")
check(logging.format_asctime(1700000000123) == "2023-11-14 22:13:20,123", "logging asctime")
check(logging.format_basic(20, "app", "hi") == "INFO:app:hi", "logging basic")
check(logging.debug("a", "m") == "DEBUG:a:m" && logging.fatal("a", "m") == "CRITICAL:a:m", "logging convenience")
check(logging.format_values("%s:%d:%%", "port|8080") == "port:8080:%", "logging percent")
check(logging.format_record(logging.default_format(), 30, "app", "low", 0, "main", 5) == "1970-01-01 00:00:00,000 WARNING:app:low", "logging record")
check(logging.format_record("%(created)s", 20, "app", "m", -1, "f", 1) == "-0.001" && logging.format_record("%(created)s", 20, "app", "m", -1500, "f", 1) == "-1.500" && logging.format_record("%(created)s", 20, "app", "m", -1000, "f", 1) == "-1.000", "logging negative created")
check(logging.format_record("%(message)r", 20, "app", "a" + chr(1) + "b", 0, "f", 1) == "'a" + chr(92) + "x01b'", "logging repr control")
expected_json = "\{\"asctime\":\"1970-01-01 00:00:00,000\",\"levelname\":\"ERROR\",\"levelno\":40,\"name\":\"app\",\"message\":\"boom\",\"funcName\":\"run\",\"lineno\":2\}"
check(logging.format_json(40, "app", "boom", 0, "run", 2) == expected_json, "logging json")
ctrl_json = "\{\"asctime\":\"1970-01-01 00:00:00,000\",\"levelname\":\"ERROR\",\"levelno\":40,\"name\":\"app\",\"message\":\"a" + chr(92) + "u0001b\",\"funcName\":\"run\",\"lineno\":2\}"
check(logging.format_json(40, "app", "a" + chr(1) + "b", 0, "run", 2) == ctrl_json, "logging json control")
check(logging.stream_simple(20, 20, "app", "ok") == "INFO:app:ok\n" && logging.stream_simple(30, 20, "app", "x") == "", "logging stream")
logdir = path_join(dir, "logs")
make_dir(logdir)
logpath = path_join(logdir, "app.log")
check(logging.log_file_named(logpath, "warning", "error", "app", "err") && logging.log_file_named(logpath, "warning", "info", "app", "skip"), "logging file named")
check(logging.log_at(logpath, 0, 30, "app", "at", 1000), "logging log_at")
check(read_file(logpath) == "ERROR:app:err\n1970-01-01 00:00:01,000 WARNING:app:at\n", "logging file output")
check(logging.log_rotating(logpath, 25, 1, 0, 20, logging.basic_format(), "app", "rot1", 0, "f", 1), "logging rotate 1")
check(logging.log_rotating(logpath, 25, 1, 0, 20, logging.basic_format(), "app", "rot2", 0, "f", 2), "logging rotate 2")
check(read_file(logpath) == "INFO:app:rot2\n" && read_file(logpath + ".1") == "INFO:app:rot1\n", "logging rotated files")

print("FIDELITY OK")

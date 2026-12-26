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
use hashlib
use hmac
use cs_crypto
use cmath
use statistics
use random
use pathlib
use pyfiglet
use rich
use tabulate
use tqdm
use prettytable
use terminaltables
use re
use cs_char
use cs_uri
use csv
use collections
use cpp_compare
use cpp_string
use cs_string
use string
use calendar
use datetime
use ipaddress
use fractions
use cs_decimal
use cs_timespan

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

// v11.0 compiler built-ins and library architecture checks.
check(abs(atan(1.0) - 0.785398) < 0.0001 && abs(atan2(1.0, 1.0) - 0.785398) < 0.0001, "v11 atan atan2")
check(asin(0.0) == 0.0 && acos(1.0) == 0.0 && abs(degrees(3.141592653589793) - 180.0) < 0.0001 && abs(radians(180.0) - 3.141592653589793) < 0.0001, "v11 asin acos degrees radians")
check(sinh(0.0) == 0.0 && cosh(0.0) == 1.0 && tanh(0.0) == 0.0, "v11 hyperbolic")
check(trim_start("  hi  ") == "hi  " && trim_end("  hi  ") == "  hi" && trim_start("   ") == "" && trim_end("   ") == "", "v11 trim ends")
check(hashlib.sha256_hex("") == "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855", "v11 sha256 empty")
check(hashlib.sha256_hex("abc") == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad", "v11 sha256 abc")
check(hashlib.sha256_hex(repeat("a", 100)) == "2816597888e4a0d3a36b82b83316ab32680eb8f00f8cd3b904d681246d285a0e", "v11 sha256 multi-block")
check(hashlib.sha256_hex(chr(255) + "abc") == "47212fceb7977a877254b285e2a10338d62b5299b1b0da60ac2c4557886dcb87", "v11 sha256 high byte")
check(hashlib.sha1_hex("abc") == "a9993e364706816aba3e25717850c26c9cd0d89d" && hashlib.sha1_hex(repeat("a", 100)) == "7f9000257a4918d7072655ea468540cdcbd42e0c", "v11 sha1")
check(hashlib.sha1_hex(chr(255) + "abc") == "c736f5bc5eb09d04778f936dc9db1c39989db2b8", "v11 sha1 high byte")
check(hashlib.md5_hex("abc") == "900150983cd24fb0d6963f7d28e17f72" && hashlib.md5_hex(repeat("a", 100)) == "36a92cc94a9e0fa21f625f8bfb007adf", "v11 md5")
check(hashlib.md5_hex(chr(255) + "abc") == "7382756cf12a708a91d9fe42c0b11e9d", "v11 md5 high byte")
check(hashlib.crc32_hex("abc") == "352441c2" && hashlib.adler32_hex("abc") == "024d0127", "v11 legacy checksums")
hm1 = hmac.hmac_sha256_hex("key", "The quick brown fox jumps over the lazy dog")
check(hm1 == "f7bc83f430538424b13298e6aa6fb143ef4d59a14946175997479dbc2d1a3cd8", "v11 hmac sha256")
check(hmac.hmac_sha256_hex("", "") == "b613679a0814d9ec772f95d778c35fc5ff1697c493715653c6c712144292c5ad", "v11 hmac empty")
check(hmac.hmac_sha256_hex("key", chr(255) + "abc") == "471d4f173663243295e347bd5c070c9993e64837c7046a8a9713ff0ac8dc5035", "v11 hmac high byte")
check(hmac.verify_sha256("key", "The quick brown fox jumps over the lazy dog", hm1) && hmac.verify_sha256("key", "The quick brown fox jumps over the lazy dog", upper(hm1)) && hmac.verify_sha256("key", "The quick brown fox jumps over the lazy dog", substr(hm1, 0, 8) + " " + substr(hm1, 8, 56)) && !hmac.verify_sha256("key", "other", hm1), "v11 hmac verify")
tk = hmac.hmac_sha256_hex("key", "abc")
check(tk == "9c196e32dc0175f86f4b1cb89289d6619de6bee699e4c378e68309ed97a1a6ab" && cs_crypto.sha256_hex("abc") == hashlib.sha256_hex("abc") && cs_crypto.sha1_hex("abc") == hashlib.sha1_hex("abc") && cs_crypto.md5_hex("abc") == hashlib.md5_hex("abc") && cs_crypto.hmac_sha256_hex("key", "abc") == tk, "v11 cs_crypto digests")
check(cmath.modulus(3.0, 4.0) == 5.0 && abs(cmath.arg(0.0, 1.0) - 1.5707963) < 0.0001 && cmath.mul_real(1.0, 2.0, 3.0, 4.0) == -5.0 && cmath.mul_imag(1.0, 2.0, 3.0, 4.0) == 10.0, "v11 cmath arithmetic")
check(cmath.add_real(1.0, 2.0, 3.0, 4.0) == 4.0 && cmath.add_imag(1.0, 2.0, 3.0, 4.0) == 6.0 && cmath.sub_real(1.0, 2.0, 3.0, 4.0) == -2.0 && cmath.sub_imag(1.0, 2.0, 3.0, 4.0) == -2.0, "v11 cmath add sub")
check(abs(cmath.div_real(1.0, 2.0, 3.0, 4.0) - 0.44) < 0.0001 && abs(cmath.div_imag(1.0, 2.0, 3.0, 4.0) - 0.08) < 0.0001 && cmath.div_real(1.0, 2.0, 0.0, 0.0) == 0.0, "v11 cmath div")
check(cmath.conjugate_real(2.0, 3.0) == 2.0 && cmath.conjugate_imag(2.0, 3.0) == -3.0 && cmath.sqrt_real(-4.0, 0.0) == 0.0 && cmath.sqrt_imag(-4.0, 0.0) == 2.0, "v11 cmath conjugate sqrt")
check(cmath.log_real(1.0, 0.0) == 0.0 && abs(cmath.log_imag(0.0, 1.0) - 1.5707963) < 0.0001 && abs(cmath.exp_real(0.0, 3.141592653589793) + 1.0) < 0.0001 && abs(cmath.exp_imag(0.0, 0.0)) < 0.0001, "v11 cmath log exp")
check(abs(cmath.pow_real(0.0, 1.0, 2.0, 0.0) + 1.0) < 0.0001 && abs(cmath.pow_imag(0.0, 1.0, 2.0, 0.0)) < 0.0001 && cmath.pow_real(0.0, 0.0, 0.0, 0.0) == 1.0 && cmath.pow_imag(0.0, 0.0, 0.0, 0.0) == 0.0 && abs(cmath.polar_real(2.0, 0.0) - 2.0) < 0.0001 && abs(cmath.polar_imag(2.0, 0.0)) < 0.0001, "v11 cmath polar pow")
check(statistics.value_count("1, 2, ,3") == 3 && statistics.mean("1,2,3,4") == 2.5 && statistics.fmean("1,2,3,4") == 2.5 && statistics.median("1,2,3,4") == 2.5 && statistics.mode("1,2,2,3") == 2.0, "v11 statistics center")
check(statistics.geometric_mean("1,4") == 2.0 && statistics.harmonic_mean("1,4") == 1.6 && statistics.range_span("1,2,3,4") == 3.0 && statistics.quantile("1,2,3,4", 0.5) == 2.5 && statistics.mean("") == 0.0, "v11 statistics measures")
check(abs(statistics.variance("1,2,3,4") - 1.6666667) < 0.0001 && abs(statistics.pvariance("1,2,3,4") - 1.25) < 0.0001 && abs(statistics.stdev("1,2,3,4") - 1.2909944) < 0.0001 && abs(statistics.pstdev("1,2,3,4") - 1.1180340) < 0.0001, "v11 statistics spread")
check(statistics.mean3(1.0, 2.0, 6.0) == 3.0 && statistics.median3(3.0, 1.0, 2.0) == 2.0 && statistics.range3(3.0, 1.0, 2.0) == 2.0, "v11 statistics triples")
check(random.next_unit(123) == random.next_unit(123) && random.randint(7, 5, 5) == 5 && random.randrange(7, 0, 10, 2) >= 0 && random.randrange(7, 0, 10, 2) <= 8 && random.choice(7, "a, b, c") == "b", "v11 random basic")
check(random.coin_flip(7) && random.shuffle_order(7, 5) == "3,1,0,4,2" && random.weighted_index(7, "1,2,3") == 0 && random.randfloat(7, 2.0, 2.0) == 2.0 && random.gauss(7, 0.0, 1.0) == random.gauss(7, 0.0, 1.0), "v11 random advanced")
check(random.randrange(7, 10, 0, 2) == 10 && random.randrange(7, 10, 10, -1) == 10 && random.randrange(7, 10, 0, 0) == 10 && random.randrange(7, 10, 0, -1) >= 1 && random.randrange(7, 10, 0, -1) <= 10 && random.randrange(11, -2147483647, 2147483647, 1) > -2147483647 && random.randrange(11, -2147483647, 2147483647, 1) < 2147483647 && random.randrange(12, -2147483647, 2147483647, 1) != random.randrange(11, -2147483647, 2147483647, 1), "v11 random randrange edge")
jd = chr(123) + chr(34) + "k" + chr(34) + ":" + chr(34) + "a" + chr(92) + chr(34) + "b" + chr(34) + "," + chr(34) + "n" + chr(34) + ":2.5," + chr(34) + "ok" + chr(34) + ":true," + chr(34) + "arr" + chr(34) + ":[1,2,3]" + chr(125)
check(json.extract_string(jd, "k") == "a" + chr(34) + "b" && json.extract_float(jd, "n", 0.0) == 2.5 && json.extract_bool(jd, "ok", false) && json.extract_value(jd, "arr") == "[1,2,3]", "v11 json extractors")
check(json.array_length("[1,2,3]") == 3 && json.array_length("[]") == 0 && json.array_length("nope") == -1 && json.array_item("[1,2,3]", 1) == "2" && json.array_item("[1,2,3]", 9) == "" && json.array_item("[1,2", 0) == "" && json.extract_int(jd, "zz", 9) == 9, "v11 json arrays")
esc = json.escape_string("a" + chr(1) + "b" + chr(10))
check(esc == "a" + chr(92) + "u0001b" + chr(92) + "n" && json.unescape_string(esc) == "a" + chr(1) + "b" + chr(10) && json.unescape_string("x" + chr(92) + "u00e9") == "x" + chr(195) + chr(169), "v11 json escape unescape")
check(pathlib.with_suffix("a/b.txt", "md") == "a/b.md" && pathlib.with_suffix("a/b.txt", "") == "a/b" && pathlib.as_posix("a" + chr(92) + "b") == "a/b" && pathlib.is_hidden("a/.env") && !pathlib.is_hidden("a/b"), "v11 pathlib suffixes")
check(pathlib.part_count("a/b/c") == 3 && pathlib.change_folder("a/b.txt", "z") == "z/b.txt" && pathlib.with_suffix("a/b", ".md") == "a/b.md", "v11 pathlib parts")
check(pyfiglet.banner("A") == " ##" + chr(10) + "#  #" + chr(10) + "####" + chr(10) + "#  #" + chr(10) + "#  #" && pyfiglet.banner_with("A", 0) == pyfiglet.banner("A"), "v11 pyfiglet banner")
check(rich.rule("Hi", 8) == "-- Hi --" && rich.bullet_list("one" + chr(10) + "two") == "- one" + chr(10) + "- two" && contains(rich.render_table("Name,Age" + chr(10) + "Ada,30", "4,3"), "| Ada  | 30  |"), "v11 rich")
check(rich.render_tree("0:root" + chr(10) + "1:child") == "root" + chr(10) + "  |-- child" && contains(rich.render_panel("Hi", "one", 12), "+-Hi-------+") && rich.render_panel("", "one" + chr(10), 12) == rich.render_panel("", "one", 12), "v11 rich panel tree")
check(prettytable.align_cell("x", 3, "r") == "  x" && prettytable.align_cell("x", 3, "c") == " x " && prettytable.align_cell("abcd", 3, "l") == "abc" && contains(prettytable.render("Name,Age" + chr(10) + "Ada,30", "4,3", "l,r", true), "| NAME | AGE |"), "v11 prettytable")
check(contains(terminaltables.render("Name,Age" + chr(10) + "Ada,30", "4,3", "double"), "+======+=====+") && contains(terminaltables.render("Name,Age" + chr(10) + "Ada,30", "4,3", "hash"), "#------#-----#") && contains(terminaltables.markdown_table("Name,Age" + chr(10) + "Ada,30", "4,3"), "| ---- | --- |"), "v11 terminaltables")
check(contains(tabulate.format_table("Name,Age" + chr(10) + "Ada,30", "4,3", "l,r", "grid"), "| Ada  |  30 |") && contains(tabulate.format_table("Name,Age" + chr(10) + "Ada,30", "4,3", "l,r", "pipe"), "| ---- | --- |") && tabulate.align_text("x", 3, "r") == "  x", "v11 tabulate")
check(tqdm.format_progress(5, 10, 10, 2500) == "[#####-----] 50% 5/10 2 it/s eta 0:02" && tqdm.elapsed_text(3725000) == "1:02:05" && tqdm.eta_text(5, 10, 2500) == "0:02" && tqdm.rate_text_ms(5, 2500) == "2 it/s" && tqdm.format_progress_label(1, 2, 4, 1000, "job") == "job: [##--] 50% 1/2 1 it/s eta 0:01", "v11 tqdm")
check(tqdm.clock(65) == "1:05" && tqdm.rate_text(5, 2) == "2 it/s" && tqdm.percent_text(1, 3) == "33%", "v11 tqdm legacy")

check(re.digits_only("a1b22c") == "122" && re.normalize_spaces("  a   b  ") == "a b", "v12 re helpers")
check(webcolors.invert_hex("#000000") == "#ffffff" && webcolors.is_dark("#000000"), "v12 webcolors helpers")
check(cs_char.hex_value("f") == 15 && cs_char.char_is_hex("a") && !cs_char.char_is_hex("g"), "v12 cs_char helpers")
check(cs_uri.query_param("https://x.test/a?k=v&z=1", "k") == "v", "v12 cs_uri helpers")
check(csv.field_index("id,name,city", "city") == 2 && csv.row_sum_numeric("1,2.5,3") == 6.5, "v12 csv helpers")
check(textdistance.lcs_length("abcde", "ace") == 3, "v12 textdistance helpers")
check(collections.most_common_word("b a a c") == "a" && collections.is_unique_chars("abc"), "v12 collections helpers")
check(cpp_compare.median3_i32(3, 1, 2) == 2, "v12 cpp_compare helpers")
check(validators.is_ipv4("192.168.1.1") && !validators.is_ipv4("999.1.1.1"), "v12 validators helpers")
check(cpp_algorithm.clamp_decimal(5.0, 1.0, 3.0) == 3.0 && cpp_algorithm.min3(3, 1, 2) == 1, "v12 cpp_algorithm helpers")
check(cs_string.extract_digits("a1b23") == "123", "v12 cs_string helpers")
check(base64.pad_base64("YQ") == "YQ==" && base64.encoded_length(3) == 4, "v12 base64 helpers")
check(string.swap_case("aBc") == "AbC", "v12 string helpers")
check(semver.is_stable("1.2.3") && !semver.is_stable("1.2.3-beta"), "v12 semver helpers")
check(cpp_string.is_palindrome("Racecar") && cpp_string.strip_prefix("foobar", "foo") == "bar", "v12 cpp_string helpers")
check(cs_linq.sum_multiples(10, 3) == 18 && cs_linq.product_to(5) == 120, "v12 cs_linq helpers")
check(calendar.quarter(5) == 2 && calendar.month_short(12) == "Dec", "v12 calendar helpers")
check(datetime.month_name(12) == "December" && datetime.add_months("2024-01-31", 1) == "2024-02-29", "v12 datetime helpers")
check(ipaddress.address_count(24) == 256 && ipaddress.address_class("10.0.0.1") == "A", "v12 ipaddress helpers")
jd2 = chr(123) + " " + chr(34) + "a" + chr(34) + " : [ 1, 2 ] " + chr(125)
check(json.minify(jd2) == chr(123) + chr(34) + "a" + chr(34) + ":[1,2]" + chr(125), "v12 json helpers")
check(math.factorial(5) == 120 && math.comb(5, 2) == 10 && math.is_prime(7), "v12 math helpers")
check(fractions.to_decimal(1, 4) == 0.25 && roman.roman_multiply("X", 3) == "XXX", "v12 fractions roman helpers")
check(cs_decimal.format_money(1234) == "$12.34", "v12 cs_decimal helpers")
check(cs_timespan.hours_component(3661) == 1 && cs_timespan.seconds_component(3661) == 1, "v12 cs_timespan helpers")
check(prettytable.table_width("4,3") == 14 && prettytable.row_count("a,b" + chr(10) + "c,d") == 2, "v12 prettytable helpers")
check(cpp_bitset.bit_to_text(5, 4) == "0101", "v12 cpp_bitset helpers")
/* v13 language checks: block comments, digit separators, bases, built-ins */
check(trunc(-2.7) == -2.0 && cbrt(27.0) == 3.0 && log1p(0.0) == 0.0 && expm1(0.0) == 0.0, "v13 math helpers one")
check(fmod(7.0, 3.0) == 1.0 && fmin(2.0, 5.0) == 2.0 && fmax(2.0, 5.0) == 5.0 && copysign(2.0, -1.0) == -2.0, "v13 math helpers two")
check(last_index_of("aXbXc", "X") == 3 && last_index_of("abc", "z") == -1 && last_index_of("abc", "") == 3, "v13 last_index_of")
check(path_name("a/b/c.txt") == "c.txt" && path_folder("a/b/c.txt") == "a/b" && path_extension("a/b/c.txt") == ".txt", "v13 path helpers")
check(path_name("/") == "" && path_folder("/a") == "/" && path_extension(".bashrc") == "" && path_extension("a.tar.gz") == ".gz", "v13 path edge cases")
check(dir_exists(env("STRIX_FIDELITY_DIR")) && !dir_exists(path_join(env("STRIX_FIDELITY_DIR"), "missing")), "v13 dir_exists")
random_seed(12345)
rf = random_float(2.5, 3.5)
check(rf >= 2.5 && rf < 3.5, "v13 random_float")
fv = path_join(env("STRIX_FIDELITY_DIR"), "v13_copy.txt")
fm = path_join(env("STRIX_FIDELITY_DIR"), "v13_moved.txt")
w1 = write_file(fv, "v13 data")
c1 = copy_path(fv, fm)
e1 = file_exists(fv) && file_exists(fm)
mv = move_path(fm, fv)
e2 = file_exists(fm)
rd = read_file(fv)
rm1 = remove_file(fv)
check(w1 && c1 && mv && e1 && !e2 && rd == "v13 data" && rm1, "v13 copy move path")
check(1_000_000 + 0b1010 + 0o17 + 0xFF_FF == 1065560 && 1_234.5_6 > 1234.5 && 1_234.5_6 < 1234.6, "v13 number literals")
check(trunc(2.9) == 2.0, "v13 block comment")
/* v14 language checks: not in, ++/--, switch ranges, and built-ins */
check(1 not in [2, 3] && !(2 not in [2, 3]) && "z" not in "abc", "v14 not in")
inc = 5
inc++
check(inc == 6, "v14 inc postfix")
++inc
check(inc == 7, "v14 inc prefix")
inc--
check(inc == 6, "v14 dec postfix")
--inc
check(inc == 5, "v14 dec prefix")
rng = 0
switch 4:
    case 1..4:
        rng = 1
    case 4..=6:
        rng = 2
    else:
        rng = 3
check(rng == 2, "v14 switch range exclusive")
rng2 = 0
switch 5:
    case 1..4:
        rng2 = 1
    case 4..=6:
        rng2 = 2
    else:
        rng2 = 3
check(rng2 == 2, "v14 switch range inclusive")
check(asinh(0.0) == 0.0 && acosh(1.0) == 0.0 && atanh(0.0) == 0.0 && dist(3.0, 4.0) == 5.0, "v14 math helpers")
check(logn(8.0, 2.0) == 3.0 && parse_long("5000000000") == 5000000000, "v14 logn parse_long")
check(replace_once("a-b-c", "-", "+") == "a+b-c" && cap_first("hELLO") == "Hello", "v14 text helpers")
/* v15 language checks: text indexing, slices, and conditional values */
check("strix"[0] == "s" && "strix"[4] == "x" && "strix"[9] == "" && "strix"[-1] == "", "v15 text index")
v15word = "strix"
check(v15word[1:4] == "tri" && v15word[:3] == "str" && v15word[2:] == "rix" && v15word[:] == "strix", "v15 text slice basics")
check(v15word[3:1] == "" && v15word[1:1] == "" && v15word[2:99] == "rix" && v15word[-2:2] == "st", "v15 text slice edges")
v15i = 1
v15j = 4
check(v15word[v15i:v15j] == "tri" && v15word[v15i if v15j > 2 else 0:v15j] == "tri", "v15 text slice expressions")
check("ab"[1] + v15word[0] == "bs", "v15 text index and slice join")
v15q = 5
check((v15q if v15q > 3 else 0) == 5 && (0 if v15q > 3 else 1) == 0, "v15 cond basic")
check((1 if false else 2 if false else 3) == 3, "v15 cond chain")
v15mn: i32 = -2147483647
v15mn = v15mn - 1
check(v15word[:v15mn] == "" && v15word[v15mn:] == v15word && v15word[v15mn:1] == "s", "v15 text slice min position")
v15b: i64 = 5000000000
v15cv = 2 if true else v15b
check(v15cv + 1 == 3, "v15 cond i64 literal")
check(("pos" if v15q > 0 else "neg") == "pos" && ("neg" if v15q < 0 else "zero") == "zero", "v15 cond text")

print("FIDELITY OK")
